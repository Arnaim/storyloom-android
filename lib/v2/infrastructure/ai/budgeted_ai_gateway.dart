import 'dart:async';

import '../../application/ai_gateway.dart';
import '../../application/ai_usage.dart';

/// One shared instance owns the production session's local quota ledger.
/// Reservations are serialized and persisted before entering the delegate.
/// Failed/unknown work never refunds its conservative reserved estimate.
final class BudgetedAiGateway
    implements AiGateway, AiUsageMonitor, AiUsageRecovery {
  BudgetedAiGateway({
    required this.delegate,
    required this.store,
    required this.policy,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AiGateway delegate;
  final AiUsageStore store;
  final AiBudgetPolicy Function() policy;
  final DateTime Function() _now;
  Future<void> _tail = Future.value();
  AiUsageState? _state;
  final Set<int> _live = {};
  bool _storageFailed = false;

  Future<T> _serial<T>(Future<T> Function() action) {
    final previous = _tail;
    final done = Completer<void>();
    final result = Completer<T>();
    _tail = done.future;
    unawaited(() async {
      await previous;
      try {
        result.complete(await action());
      } catch (failure, stack) {
        result.completeError(failure, stack);
      } finally {
        done.complete();
      }
    }());
    return result.future;
  }

  Future<AiUsageState> _load() async {
    if (_storageFailed) throw const AiFailure(AiFailureKind.usageStore);
    try {
      return _state ??= await store.load();
    } catch (_) {
      _storageFailed = true;
      throw const AiFailure(AiFailureKind.usageStore);
    }
  }

  Future<void> _save(AiUsageState next) async {
    try {
      await store.save(next);
      _state = next;
    } catch (_) {
      // A failed write can be ambiguous. Do not risk overwriting a possibly
      // newer durable reservation with stale cached state on the next call.
      _storageFailed = true;
      throw const AiFailure(AiFailureKind.usageStore);
    }
  }

  static String _scope(AiProfile profile) =>
      '${profile.provider.name}|${profile.base}';

  static int _add(int old, int increment) {
    if (increment < 0 || old > aiUsageMaxCounter - increment) {
      throw const AiFailure(AiFailureKind.usageStore);
    }
    return old + increment;
  }

  static int? _reported(int? old, int? increment) =>
      increment == null ? old : _add(old ?? 0, increment);

  @override
  Future<AiUsageSnapshot> snapshot({AiProfile? profile}) => _serial(() async {
    final state = await _load();
    final now = _now().toUtc();
    final dayKey = aiUsageDay(now);
    final day = state.days[dayKey] ?? AiUsageDay(day: dayKey);
    var active = 0, unknown = day.unknownUsageCalls, failed = day.failedCalls;
    for (final pending in state.pending.where((value) => value.day == dayKey)) {
      if (_live.contains(pending.id)) {
        active = _add(active, pending.calls);
      } else {
        // Reading after a restart reports unfinished work conservatively but
        // does not rewrite the ledger or resubmit it.
        failed = _add(failed, pending.calls);
        if (pending.tokens > 0) unknown = _add(unknown, pending.calls);
      }
    }
    final cooldown = profile == null ? null : state.cooldowns[_scope(profile)];
    return AiUsageSnapshot(
      dayUtc: DateTime.utc(now.year, now.month, now.day),
      reservedCalls: day.reservedCalls,
      reservedTokens: day.reservedTokens,
      completedCalls: day.completedCalls,
      failedCalls: failed,
      activeCalls: active,
      unknownUsageCalls: unknown,
      reportedUsage: day.reportedUsage,
      reportedUsageCalls: day.reportedUsageCalls,
      cooldownUntilUtc: cooldown != null && cooldown.isAfter(now)
          ? cooldown
          : null,
    );
  });

  Future<AiUsageReservation> _reserve(
    AiProfile profile,
    int calls,
    int tokens,
    AiCancellation cancellation,
  ) => _serial(() async {
    cancellation.check();
    final state = await _load();
    final now = _now().toUtc();
    final cooldown = state.cooldowns[_scope(profile)];
    if (cooldown != null && cooldown.isAfter(now)) {
      throw AiFailure(
        AiFailureKind.rateLimited,
        retryAfter: cooldown.difference(now),
        retryable: false,
      );
    }
    final dayKey = aiUsageDay(now);
    final days = Map<String, AiUsageDay>.of(state.days);
    final pending = <AiUsageReservation>[];
    for (final reservation in state.pending) {
      if (_live.contains(reservation.id)) {
        pending.add(reservation);
      } else {
        final old = days[reservation.day];
        if (old != null) {
          days[reservation.day] = old.copyWith(
            failedCalls: _add(old.failedCalls, reservation.calls),
            unknownUsageCalls: reservation.tokens == 0
                ? old.unknownUsageCalls
                : _add(old.unknownUsageCalls, reservation.calls),
          );
        }
      }
    }
    final day = days[dayKey] ?? AiUsageDay(day: dayKey);
    final limits = policy();
    if (_live.length >= AiUsageState.maxPending ||
        limits.dailyCallLimit != 0 &&
            calls > limits.dailyCallLimit - day.reservedCalls ||
        limits.dailyTokenLimit != 0 &&
            tokens > limits.dailyTokenLimit - day.reservedTokens) {
      throw const AiFailure(AiFailureKind.quota);
    }
    final reservation = AiUsageReservation(
      id: state.nextReservationId,
      day: dayKey,
      calls: calls,
      tokens: tokens,
    );
    pending.add(reservation);
    days[dayKey] = day.copyWith(
      reservedCalls: _add(day.reservedCalls, calls),
      reservedTokens: _add(day.reservedTokens, tokens),
    );
    final otherDays = days.values.where((value) => value.day != dayKey).toList()
      ..sort((a, b) => b.day.compareTo(a.day));
    final next = state.copyWith(
      days: [days[dayKey]!, ...otherDays.take(AiUsageState.maxDays - 1)],
      pending: pending,
      cooldowns: {
        for (final entry in state.cooldowns.entries)
          if (entry.value.isAfter(now)) entry.key: entry.value,
      },
      nextReservationId: _add(state.nextReservationId, 1),
    );
    cancellation.check();
    await _save(next);
    _live.add(reservation.id);
    // Always return after a successful reservation. The caller will settle
    // cancellation that arrived during persistence, without entering network.
    return reservation;
  });

  static void _validateCompletion(AiCompleted completed, AiRequest request) {
    if (completed.text.trim().isEmpty ||
        completed.text.length > AiLimits.maxOutputChars ||
        completed.attempts < 1 ||
        completed.attempts > request.maxAttempts) {
      throw const AiFailure(AiFailureKind.protocol);
    }
    aiUtf8Length(completed.text);
    for (final value in [
      completed.usage.inputTokens,
      completed.usage.outputTokens,
      completed.usage.totalTokens,
    ]) {
      if (value != null && (value < 0 || value > AiLimits.maxReportedTokens)) {
        throw const AiFailure(AiFailureKind.protocol);
      }
    }
  }

  Future<void> _settle(
    AiUsageReservation reservation,
    AiProfile profile, {
    AiCompleted? completed,
    AiFailure? failure,
    bool discovery = false,
  }) => _serial(() async {
    try {
      final state = await _load();
      if (!state.pending.any((value) => value.id == reservation.id)) {
        throw const AiFailure(AiFailureKind.usageStore);
      }
      final days = Map<String, AiUsageDay>.of(state.days);
      final day = days[reservation.day];
      if (day != null) {
        if (failure != null) {
          days[day.day] = day.copyWith(
            failedCalls: _add(day.failedCalls, reservation.calls),
            unknownUsageCalls: reservation.tokens == 0
                ? day.unknownUsageCalls
                : _add(day.unknownUsageCalls, reservation.calls),
          );
        } else if (completed != null) {
          final usage = completed.usage;
          final any =
              usage.inputTokens != null ||
              usage.outputTokens != null ||
              usage.totalTokens != null;
          final totalKnown =
              usage.totalTokens != null ||
              usage.inputTokens != null && usage.outputTokens != null;
          final failedAttempts = completed.attempts - 1;
          days[day.day] = day.copyWith(
            completedCalls: _add(day.completedCalls, 1),
            failedCalls: _add(day.failedCalls, failedAttempts),
            unknownUsageCalls: _add(
              day.unknownUsageCalls,
              failedAttempts + (totalKnown ? 0 : 1),
            ),
            reportedUsageCalls: _add(day.reportedUsageCalls, any ? 1 : 0),
            reportedUsage: AiUsage(
              inputTokens: _reported(
                day.reportedUsage.inputTokens,
                usage.inputTokens,
              ),
              outputTokens: _reported(
                day.reportedUsage.outputTokens,
                usage.outputTokens,
              ),
              totalTokens: _reported(
                day.reportedUsage.totalTokens,
                usage.totalTokens,
              ),
            ),
          );
        } else if (discovery) {
          days[day.day] = day.copyWith(
            completedCalls: _add(day.completedCalls, 1),
          );
        }
      }
      final now = _now().toUtc();
      final cooldowns = <String, DateTime>{
        for (final entry in state.cooldowns.entries)
          if (entry.value.isAfter(now)) entry.key: entry.value,
      };
      if (failure != null &&
          (failure.kind == AiFailureKind.rateLimited ||
              failure.kind == AiFailureKind.unavailable &&
                  failure.retryAfter != null)) {
        var delay = failure.retryAfter ?? const Duration(minutes: 1);
        if (delay.isNegative) delay = Duration.zero;
        final maximum = DateTime.utc(
          9999,
          12,
          31,
          23,
          59,
          59,
          999,
        ).difference(now);
        if (delay > maximum) delay = maximum;
        if (delay > Duration.zero) {
          final scope = _scope(profile);
          final until = now.add(delay);
          if (!cooldowns.containsKey(scope) ||
              until.isAfter(cooldowns[scope]!)) {
            cooldowns[scope] = until;
          }
        }
      }
      await _save(
        state.copyWith(
          days: days.values,
          pending: state.pending.where((value) => value.id != reservation.id),
          cooldowns: cooldowns,
        ),
      );
    } catch (_) {
      _storageFailed = true;
      throw const AiFailure(AiFailureKind.usageStore);
    } finally {
      _live.remove(reservation.id);
    }
  });

  static AiFailure _failure(Object error, AiCancellation token) {
    if (error is AiFailure && error.kind == AiFailureKind.usageStore) {
      return error;
    }
    if (token.isCancelled) return const AiFailure(AiFailureKind.cancelled);
    if (error is AiFailure) return error;
    if (error is FormatException ||
        error is ArgumentError ||
        error is TypeError) {
      return const AiFailure(AiFailureKind.protocol);
    }
    return const AiFailure(AiFailureKind.network);
  }

  @override
  Stream<AiStreamEvent> generate(
    AiRequest request,
    AiCancellation cancellation,
  ) async* {
    AiUsageReservation? reservation;
    AiCompleted? completed;
    try {
      cancellation.check();
      if (request.estimatedInputTokens > request.inputTokenBudget) {
        throw const AiFailure(AiFailureKind.budget);
      }
      reservation = await _reserve(
        request.profile,
        request.maxAttempts,
        (request.estimatedInputTokens + request.maxOutputTokens) *
            request.maxAttempts,
        cancellation,
      );
      cancellation.check();
      var characters = 0;
      await for (final event in delegate.generate(request, cancellation)) {
        cancellation.check();
        if (completed != null) throw const AiFailure(AiFailureKind.protocol);
        switch (event) {
          case AiDelta(:final text):
            characters += text.length;
            if (characters > AiLimits.maxOutputChars) {
              throw const AiFailure(AiFailureKind.protocol);
            }
            aiUtf8Length(text);
            yield event;
          case AiCompleted():
            _validateCompletion(event, request);
            completed = event;
        }
      }
      cancellation.check();
      if (completed == null) throw const AiFailure(AiFailureKind.protocol);
      await _settle(reservation, request.profile, completed: completed);
      reservation = null;
      cancellation.check();
      // Success is exposed only after usage persistence finishes. Story
      // commits still belong exclusively to TurnOrchestrator/TurnJournal.
      yield completed;
    } catch (error) {
      final failure = _failure(error, cancellation);
      if (reservation != null && _live.contains(reservation.id)) {
        await _settle(reservation, request.profile, failure: failure);
        reservation = null;
      }
      throw failure;
    } finally {
      if (reservation != null && _live.contains(reservation.id)) {
        await _settle(
          reservation,
          request.profile,
          failure: const AiFailure(AiFailureKind.cancelled),
        );
      }
    }
  }

  @override
  Future<List<AiModel>> discover(
    AiProfile profile,
    AiCancellation cancellation,
  ) async {
    AiUsageReservation? reservation;
    try {
      cancellation.check();
      reservation = await _reserve(
        profile,
        AiLimits.maxDiscoveryPages,
        0,
        cancellation,
      );
      cancellation.check();
      final result = await delegate.discover(profile, cancellation);
      cancellation.check();
      if (result.length > AiLimits.maxModels) {
        throw const AiFailure(AiFailureKind.protocol);
      }
      await _settle(reservation, profile, discovery: true);
      reservation = null;
      return result;
    } catch (error) {
      final failure = _failure(error, cancellation);
      if (reservation != null && _live.contains(reservation.id)) {
        await _settle(reservation, profile, failure: failure);
      }
      throw failure;
    }
  }

  @override
  Future<void> resetLedger() => _serial(() async {
    if (_live.isNotEmpty) {
      throw StateError('Cannot reset AI usage while a call is active');
    }
    final empty = AiUsageState();
    await _save(empty);
    _storageFailed = false;
  });
}
