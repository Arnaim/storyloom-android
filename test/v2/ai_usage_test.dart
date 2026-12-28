import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/ai_usage.dart';
import 'package:storyloom/v2/infrastructure/ai/budgeted_ai_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/shared_ai_usage_store.dart';

final class _Store implements AiUsageStore {
  AiUsageState value = AiUsageState();
  int loads = 0, saves = 0;
  bool failLoad = false;
  int? failSave;
  Future<void> Function(AiUsageState)? beforeSave;
  @override
  Future<AiUsageState> load() async {
    loads++;
    if (failLoad) throw StateError('PRIVATE_STORAGE_DETAIL');
    return value;
  }

  @override
  Future<void> save(AiUsageState state) async {
    saves++;
    await beforeSave?.call(state);
    if (failSave == saves) throw StateError('PRIVATE_STORAGE_DETAIL');
    value = AiUsageState.fromJson(jsonDecode(jsonEncode(state.toJson())));
  }
}

final class _Gateway implements AiGateway {
  int calls = 0, discoveries = 0;
  Stream<AiStreamEvent> Function(AiRequest, AiCancellation)? onGenerate;
  Future<List<AiModel>> Function(AiProfile, AiCancellation)? onDiscover;

  @override
  Stream<AiStreamEvent> generate(
    AiRequest request,
    AiCancellation token,
  ) async* {
    calls++;
    if (onGenerate != null) {
      yield* onGenerate!(request, token);
      return;
    }
    yield const AiDelta('Accepted scene.');
    yield _completed();
  }

  @override
  Future<List<AiModel>> discover(
    AiProfile profile,
    AiCancellation token,
  ) async {
    discoveries++;
    if (onDiscover != null) return onDiscover!(profile, token);
    return const [AiModel(id: 'example/model')];
  }
}

AiCompleted _completed({
  AiUsage usage = const AiUsage(
    inputTokens: 10,
    outputTokens: 5,
    totalTokens: 15,
  ),
  int attempts = 1,
}) => AiCompleted(
  text: 'Accepted scene.',
  usage: usage,
  attempts: attempts,
  estimatedInputTokens: 12,
);

AiProfile _profile({String id = 'primary', String model = 'openrouter/free'}) =>
    AiProfile(id: id, provider: AiProvider.openRouter, model: model);

AiRequest _request({int attempts = 1, int budget = 8000, AiProfile? profile}) =>
    AiRequest(
      id: 'opaque-request',
      profile: profile ?? _profile(),
      task: AiTask.narration,
      messages: [AiMessage(AiRole.user, 'PRIVATE_PROMPT_BODY')],
      maxOutputTokens: 64,
      inputTokenBudget: budget,
      maxAttempts: attempts,
    );

TypeMatcher<AiFailure> _failure(AiFailureKind kind) =>
    isA<AiFailure>().having((failure) => failure.kind, 'kind', kind);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Store store;
  late _Gateway delegate;
  late DateTime now;
  late AiBudgetPolicy policy;
  late BudgetedAiGateway gateway;

  setUp(() {
    store = _Store();
    delegate = _Gateway();
    now = DateTime.utc(2026, 12, 28, 12);
    policy = AiBudgetPolicy();
    gateway = BudgetedAiGateway(
      delegate: delegate,
      store: store,
      policy: () => policy,
      now: () => now,
    );
  });

  test('reservations persist before I/O and reports remain separate from estimates', () async {
    final request = _request(attempts: 3);
    delegate.onGenerate = (_, _) async* {
      expect(store.value.pending, hasLength(1));
      expect(store.value.days.values.single.reservedCalls, 3);
      yield _completed();
    };
    final events = await gateway.generate(request, AiCancellation()).toList();
    expect(events.whereType<AiCompleted>(), hasLength(1));
    final snapshot = await gateway.snapshot();
    expect(snapshot.reservedCalls, 3);
    expect(
      snapshot.reservedTokens,
      (request.estimatedInputTokens + request.maxOutputTokens) * 3,
    );
    expect(snapshot.completedCalls, 1);
    expect(snapshot.reportedUsage.totalTokens, 15);
    expect(snapshot.unknownUsageCalls, 0);
    expect(store.value.pending, isEmpty);
    final encoded = jsonEncode(store.value.toJson());
    expect(encoded, isNot(contains('PRIVATE_PROMPT_BODY')));
    expect(encoded, isNot(contains('opaque-request')));
    expect(encoded, isNot(contains('openrouter/free')));
  });

  test('concurrent calls cannot pass the same final quota slot', () async {
    policy = AiBudgetPolicy(dailyCallLimit: 1);
    final entered = Completer<void>(), release = Completer<void>();
    delegate.onGenerate = (_, _) async* {
      entered.complete();
      await release.future;
      yield _completed();
    };
    final first = gateway.generate(_request(), AiCancellation()).toList();
    await entered.future;
    await expectLater(
      gateway.generate(_request(), AiCancellation()).toList(),
      throwsA(_failure(AiFailureKind.quota)),
    );
    expect(delegate.calls, 1);
    expect((await gateway.snapshot()).activeCalls, 1);
    release.complete();
    await first;
    expect((await gateway.snapshot()).activeCalls, 0);
  });

  test(
    'daily token cap and request context cap reject before delegate entry',
    () async {
      final request = _request();
      policy = AiBudgetPolicy(
        dailyTokenLimit:
            request.estimatedInputTokens + request.maxOutputTokens - 1,
      );
      await expectLater(
        gateway.generate(request, AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.quota)),
      );
      await expectLater(
        gateway.generate(_request(budget: 1), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.budget)),
      );
      expect(delegate.calls, 0);
      expect(store.saves, 0);
      expect((await gateway.snapshot()).reservedCalls, 0);
    },
  );

  test(
    'cancelled work keeps reserved estimates and missing usage stays unknown',
    () async {
      final entered = Completer<void>(), release = Completer<void>();
      delegate.onGenerate = (_, token) async* {
        final unlink = token.onCancel(() {
          if (!release.isCompleted) release.complete();
        });
        try {
          entered.complete();
          yield const AiDelta('Draft only');
          await release.future;
          token.check();
        } finally {
          unlink();
        }
      };
      final token = AiCancellation();
      final result = gateway.generate(_request(), token).toList();
      await entered.future;
      await expectLater(gateway.resetLedger(), throwsStateError);
      token.cancel();
      await expectLater(result, throwsA(_failure(AiFailureKind.cancelled)));
      final snapshot = await gateway.snapshot();
      expect(snapshot.reservedCalls, 1);
      expect(snapshot.reservedTokens, greaterThan(0));
      expect(snapshot.failedCalls, 1);
      expect(snapshot.unknownUsageCalls, 1);
      expect(snapshot.reportedUsage.inputTokens, isNull);
      expect(snapshot.reportedUsage.outputTokens, isNull);
      expect(snapshot.reportedUsage.totalTokens, isNull);
      expect(snapshot.activeCalls, 0);
    },
  );

  test('cancellation during reservation never enters the provider', () async {
    final token = AiCancellation();
    store.beforeSave = (state) async {
      if (state.pending.isNotEmpty) token.cancel();
    };
    await expectLater(
      gateway.generate(_request(), token).toList(),
      throwsA(_failure(AiFailureKind.cancelled)),
    );
    expect(store.saves, 2);
    expect(delegate.calls, 0);
    final snapshot = await gateway.snapshot();
    expect(snapshot.reservedCalls, 1);
    expect(snapshot.unknownUsageCalls, 1);
    expect(snapshot.activeCalls, 0);
  });

  test(
    'cancelling the stream subscription settles its unknown reservation',
    () async {
      final source = StreamController<AiStreamEvent>();
      final entered = Completer<void>(), received = Completer<void>();
      delegate.onGenerate = (_, _) {
        entered.complete();
        return source.stream;
      };
      final subscription = gateway
          .generate(_request(), AiCancellation())
          .listen((event) {
            if (event is AiDelta && !received.isCompleted) received.complete();
          });
      await entered.future;
      source.add(const AiDelta('Draft only'));
      await received.future;
      await subscription.cancel();
      await source.close();
      final snapshot = await gateway.snapshot();
      expect(snapshot.activeCalls, 0);
      expect(snapshot.unknownUsageCalls, 1);
      expect(snapshot.reportedUsage.totalTokens, isNull);
    },
  );

  test(
    'missing and partial usage are never turned into measured zeroes',
    () async {
      delegate.onGenerate = (_, _) async* {
        yield _completed(usage: const AiUsage(inputTokens: 10));
      };
      await gateway.generate(_request(), AiCancellation()).toList();
      delegate.onGenerate = (_, _) async* {
        yield _completed(usage: const AiUsage());
      };
      await gateway.generate(_request(), AiCancellation()).toList();
      final snapshot = await gateway.snapshot();
      expect(snapshot.reportedUsage.inputTokens, 10);
      expect(snapshot.reportedUsage.outputTokens, isNull);
      expect(snapshot.reportedUsage.totalTokens, isNull);
      expect(snapshot.reportedUsageCalls, 1);
      expect(snapshot.unknownUsageCalls, 2);
    },
  );

  test(
    'known final usage does not pretend earlier retry attempts were free',
    () async {
      delegate.onGenerate = (_, _) async* {
        yield _completed(attempts: 3);
      };
      await gateway.generate(_request(attempts: 3), AiCancellation()).toList();
      final snapshot = await gateway.snapshot();
      expect(snapshot.reservedCalls, 3);
      expect(snapshot.completedCalls, 1);
      expect(snapshot.failedCalls, 2);
      expect(snapshot.unknownUsageCalls, 2);
      expect(snapshot.reportedUsage.totalTokens, 15);
    },
  );

  test(
    'restart reports unfinished reservations read-only and preserves their cap',
    () async {
      final day = aiUsageDay(now);
      store.value = AiUsageState(
        days: [AiUsageDay(day: day, reservedCalls: 2, reservedTokens: 1000)],
        pending: [AiUsageReservation(id: 0, day: day, calls: 2, tokens: 1000)],
        nextReservationId: 1,
      );
      policy = AiBudgetPolicy(dailyCallLimit: 2);
      for (var i = 0; i < 2; i++) {
        final snapshot = await gateway.snapshot();
        expect(snapshot.failedCalls, 2);
        expect(snapshot.unknownUsageCalls, 2);
        expect(snapshot.activeCalls, 0);
        expect(snapshot.reportedUsage.totalTokens, isNull);
      }
      expect(store.saves, 0);
      await expectLater(
        gateway.generate(_request(), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.quota)),
      );
      expect(delegate.calls, 0);
    },
  );

  test(
    'UTC rollover resets current caps without erasing recent consumed days',
    () async {
      policy = AiBudgetPolicy(dailyCallLimit: 1);
      now = DateTime.utc(2026, 12, 28, 23, 59, 59);
      await gateway.generate(_request(), AiCancellation()).toList();
      now = now.add(const Duration(seconds: 1));
      final next = await gateway.snapshot();
      expect(next.dayUtc, DateTime.utc(2026, 12, 29));
      expect(next.reservedCalls, 0);
      expect(next.reportedUsage.totalTokens, isNull);
      await gateway.generate(_request(), AiCancellation()).toList();
      now = DateTime.utc(2026, 12, 28, 23);
      await expectLater(
        gateway.generate(_request(), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.quota)),
      );
      expect(store.value.days, hasLength(2));
    },
  );

  test(
    'long provider cooldown survives UTC reset and process restart',
    () async {
      delegate.onGenerate = (_, _) async* {
        throw const AiFailure(
          AiFailureKind.rateLimited,
          retryAfter: Duration(days: 3),
        );
      };
      final until = now.add(const Duration(days: 3));
      await expectLater(
        gateway.generate(_request(), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.rateLimited)),
      );
      now = now.add(const Duration(days: 1));
      gateway = BudgetedAiGateway(
        delegate: delegate,
        store: store,
        policy: () => policy,
        now: () => now,
      );
      final snapshot = await gateway.snapshot(profile: _profile());
      expect(snapshot.reservedCalls, 0);
      expect(snapshot.cooldownUntilUtc, until);
      await expectLater(
        gateway.generate(_request(), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.rateLimited)),
      );
      await expectLater(
        gateway.discover(_profile(), AiCancellation()),
        throwsA(_failure(AiFailureKind.rateLimited)),
      );
      expect(delegate.calls, 1);
      expect(delegate.discoveries, 0);
      now = until;
      delegate.onGenerate = null;
      await gateway.generate(_request(), AiCancellation()).toList();
      expect(delegate.calls, 2);
    },
  );

  test('Retry-After survives restart and covers discovery, model and profile changes', () async {
    delegate.onGenerate = (_, _) async* {
      throw const AiFailure(
        AiFailureKind.rateLimited,
        status: 429,
        retryAfter: Duration(minutes: 2),
      );
    };
    await expectLater(
      gateway.generate(_request(), AiCancellation()).toList(),
      throwsA(_failure(AiFailureKind.rateLimited)),
    );
    gateway = BudgetedAiGateway(
      delegate: delegate,
      store: store,
      policy: () => policy,
      now: () => now,
    );
    final changed = _profile(id: 'different-profile', model: 'different/model');
    final snapshot = await gateway.snapshot(profile: changed);
    expect(snapshot.cooldownUntilUtc, now.add(const Duration(minutes: 2)));
    await expectLater(
      gateway.generate(_request(profile: changed), AiCancellation()).toList(),
      throwsA(_failure(AiFailureKind.rateLimited)),
    );
    await expectLater(
      gateway.discover(changed, AiCancellation()),
      throwsA(_failure(AiFailureKind.rateLimited)),
    );
    expect(delegate.calls, 1);
    expect(delegate.discoveries, 0);
    now = now.add(const Duration(minutes: 2));
    delegate.onGenerate = null;
    await gateway.generate(_request(), AiCancellation()).toList();
    expect((await gateway.snapshot(profile: changed)).cooldownUntilUtc, isNull);
  });

  test(
    'rate limits without Retry-After receive a bounded default cooldown',
    () async {
      delegate.onDiscover = (_, _) async =>
          throw const AiFailure(AiFailureKind.rateLimited);
      await expectLater(
        gateway.discover(_profile(), AiCancellation()),
        throwsA(_failure(AiFailureKind.rateLimited)),
      );
      expect(
        (await gateway.snapshot(profile: _profile())).cooldownUntilUtc,
        now.add(const Duration(minutes: 1)),
      );
      await expectLater(
        gateway.generate(_request(), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.rateLimited)),
      );
      expect(delegate.calls, 0);
    },
  );

  test('discovery reserves its bounded page ceiling without fabricating token usage', () async {
    policy = AiBudgetPolicy(dailyCallLimit: 9);
    await expectLater(
      gateway.discover(_profile(), AiCancellation()),
      throwsA(_failure(AiFailureKind.quota)),
    );
    expect(delegate.discoveries, 0);
    policy = AiBudgetPolicy(dailyCallLimit: 10);
    await gateway.discover(_profile(), AiCancellation());
    final snapshot = await gateway.snapshot();
    expect(snapshot.reservedCalls, 10);
    expect(snapshot.reservedTokens, 0);
    expect(snapshot.completedCalls, 1);
    expect(snapshot.reportedUsage.totalTokens, isNull);
    expect(snapshot.unknownUsageCalls, 0);
  });

  test('storage failure fails closed before network and explicit reset repairs only ledger', () async {
    store.failLoad = true;
    await expectLater(
      gateway.snapshot(),
      throwsA(_failure(AiFailureKind.usageStore)),
    );
    await expectLater(
      gateway.generate(_request(), AiCancellation()).toList(),
      throwsA(_failure(AiFailureKind.usageStore)),
    );
    expect(delegate.calls, 0);
    expect(store.saves, 0);
    store.failLoad = false;
    await gateway.resetLedger();
    expect((await gateway.snapshot()).reservedCalls, 0);
    await gateway.generate(_request(), AiCancellation()).toList();
    expect(delegate.calls, 1);
  });

  test('a failed settlement withholds completion and keeps a durable unknown reservation', () async {
    store.failSave = 2;
    final events = <AiStreamEvent>[];
    Future<void> consume() async {
      await for (final event in gateway.generate(
        _request(),
        AiCancellation(),
      )) {
        events.add(event);
      }
    }

    await expectLater(consume(), throwsA(_failure(AiFailureKind.usageStore)));
    expect(events.whereType<AiCompleted>(), isEmpty);
    expect(store.value.pending, hasLength(1));
    expect(store.value.days.values.single.reservedCalls, 1);
    await expectLater(
      gateway.generate(_request(), AiCancellation()).toList(),
      throwsA(_failure(AiFailureKind.usageStore)),
    );
    expect(delegate.calls, 1);
    final reopened = BudgetedAiGateway(
      delegate: delegate,
      store: store,
      policy: () => policy,
      now: () => now,
    );
    expect((await reopened.snapshot()).unknownUsageCalls, 1);
  });

  test(
    'malformed provider usage cannot corrupt counters or claim completion',
    () async {
      delegate.onGenerate = (_, _) async* {
        yield _completed(usage: const AiUsage(totalTokens: -1));
      };
      await expectLater(
        gateway.generate(_request(), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.protocol)),
      );
      final snapshot = await gateway.snapshot();
      expect(snapshot.reportedUsage.totalTokens, isNull);
      expect(snapshot.failedCalls, 1);
      expect(snapshot.unknownUsageCalls, 1);
    },
  );

  test('daily summaries stay bounded with limits off', () async {
    for (var i = 0; i < 10; i++) {
      now = DateTime.utc(2026, 12, 1 + i);
      await gateway.generate(_request(), AiCancellation()).toList();
    }
    expect(store.value.days, hasLength(AiUsageState.maxDays));
    expect((await gateway.snapshot()).reservedCalls, 1);
  });

  test('SharedPreferences ledger persists metadata and rejects corruption without reset', () async {
    SharedPreferences.setMockInitialValues({'unrelated': 'KEEP'});
    final preferences = await SharedPreferences.getInstance();
    final disk = SharedAiUsageStore(preferences);
    expect((await disk.load()).days, isEmpty);
    await disk.save(
      AiUsageState(
        days: [
          AiUsageDay(day: '2026-12-28', reservedCalls: 1, reservedTokens: 100),
        ],
      ),
    );
    expect((await disk.load()).days.values.single.reservedTokens, 100);
    await preferences.setString(
      SharedAiUsageStore.key,
      '{"schema":1,"days":[],"pending":[],"cooldowns":{},"nextReservationId":-1}',
    );
    final raw = preferences.getString(SharedAiUsageStore.key);
    await expectLater(disk.load(), throwsA(_failure(AiFailureKind.usageStore)));
    expect(preferences.getString(SharedAiUsageStore.key), raw);
    final repaired = BudgetedAiGateway(
      delegate: delegate,
      store: disk,
      policy: () => policy,
      now: () => now,
    );
    await expectLater(
      repaired.snapshot(),
      throwsA(_failure(AiFailureKind.usageStore)),
    );
    await repaired.resetLedger();
    expect((await repaired.snapshot()).reservedCalls, 0);
    expect(preferences.getString('unrelated'), 'KEEP');
  });

  test('oversized and deeply nested ledger data fail safely', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final disk = SharedAiUsageStore(preferences);
    for (final raw in [
      ' ' * (SharedAiUsageStore.maxBytes + 1),
      '${'[' * 10000}0${']' * 10000}',
      '{"schema":1,"unexpected":"PRIVATE_LEDGER_CONTENT"}',
    ]) {
      await preferences.setString(SharedAiUsageStore.key, raw);
      await expectLater(
        disk.load(),
        throwsA(
          _failure(AiFailureKind.usageStore).having(
            (failure) => failure.toString(),
            'safe message',
            isNot(contains('PRIVATE_LEDGER_CONTENT')),
          ),
        ),
      );
    }
  });
}
