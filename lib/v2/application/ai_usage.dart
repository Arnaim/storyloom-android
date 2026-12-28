import 'ai_gateway.dart';

/// Optional app limits, separate from provider quotas and billing. Zero leaves
/// the corresponding app limit off. Days always reset at midnight UTC.
final class AiBudgetPolicy {
  AiBudgetPolicy({this.dailyCallLimit = 0, this.dailyTokenLimit = 0}) {
    if (dailyCallLimit < 0 ||
        dailyCallLimit > 100000 ||
        dailyTokenLimit < 0 ||
        dailyTokenLimit > 1000000000) {
      throw const FormatException('Invalid local AI limits');
    }
  }

  final int dailyCallLimit;
  final int dailyTokenLimit;
}

/// Metadata-only durable ledger. Missing storage returns empty state; corrupt
/// storage must throw. Implementations must never silently discard counters.
abstract interface class AiUsageStore {
  Future<AiUsageState> load();
  Future<void> save(AiUsageState state);
}

abstract interface class AiUsageMonitor {
  /// Reads current usage without reserving work, repairing storage or making
  /// a provider request. The selected profile scopes only the cooldown view.
  Future<AiUsageSnapshot> snapshot({AiProfile? profile});
}

abstract interface class AiUsageRecovery {
  /// Explicit local-ledger repair only. Refused while a provider call is live;
  /// never changes preferences, API keys, scenarios or adventures.
  Future<void> resetLedger();
}

final class AiUsageSnapshot {
  const AiUsageSnapshot({
    required this.dayUtc,
    required this.reservedCalls,
    required this.reservedTokens,
    required this.completedCalls,
    required this.failedCalls,
    required this.activeCalls,
    required this.unknownUsageCalls,
    required this.reportedUsage,
    required this.reportedUsageCalls,
    this.cooldownUntilUtc,
  });

  final DateTime dayUtc;

  /// Maximum attempts reserved, including up to ten pages per discovery.
  final int reservedCalls;

  /// Input estimate plus output cap, reserved for every possible attempt.
  /// This is not a measured token count, a charge or a currency estimate.
  final int reservedTokens;
  final int completedCalls;
  final int failedCalls;
  final int activeCalls;
  final int unknownUsageCalls;

  /// Each field remains null until the provider has reported that field.
  final AiUsage reportedUsage;
  final int reportedUsageCalls;
  final DateTime? cooldownUntilUtc;
}

String aiUsageDay(DateTime instant) {
  final utc = instant.toUtc();
  return '${utc.year.toString().padLeft(4, '0')}-'
      '${utc.month.toString().padLeft(2, '0')}-'
      '${utc.day.toString().padLeft(2, '0')}';
}

DateTime _day(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    throw const FormatException('Invalid AI usage day');
  }
  final parsed = DateTime.tryParse('${value}T00:00:00Z');
  if (parsed == null || aiUsageDay(parsed) != value) {
    throw const FormatException('Invalid AI usage day');
  }
  return parsed;
}

const aiUsageMaxCounter = 9007199254740991;

int _count(Object? value, {int max = aiUsageMaxCounter}) {
  if (value is! int || value < 0 || value > max) {
    throw const FormatException('Invalid AI usage count');
  }
  return value;
}

int? _optionalCount(Object? value) => value == null ? null : _count(value);

Map<String, Object?> _object(Object? value, Set<String> keys) {
  if (value is! Map ||
      value.length != keys.length ||
      value.keys.any((key) => key is! String || !keys.contains(key))) {
    throw const FormatException('Invalid AI usage metadata');
  }
  return Map<String, Object?>.from(value);
}

/// One bounded UTC-day summary. It contains no request text or credentials.
final class AiUsageDay {
  AiUsageDay({
    required this.day,
    this.reservedCalls = 0,
    this.reservedTokens = 0,
    this.completedCalls = 0,
    this.failedCalls = 0,
    this.unknownUsageCalls = 0,
    this.reportedUsageCalls = 0,
    this.reportedUsage = const AiUsage(),
  }) {
    _day(day);
    for (final count in [
      reservedCalls,
      reservedTokens,
      completedCalls,
      failedCalls,
      unknownUsageCalls,
      reportedUsageCalls,
    ]) {
      _count(count);
    }
    if (completedCalls > reservedCalls ||
        failedCalls > reservedCalls - completedCalls ||
        reportedUsageCalls > completedCalls ||
        unknownUsageCalls > completedCalls + failedCalls) {
      throw const FormatException('Inconsistent AI usage counts');
    }
    _optionalCount(reportedUsage.inputTokens);
    _optionalCount(reportedUsage.outputTokens);
    _optionalCount(reportedUsage.totalTokens);
    if (reportedUsageCalls == 0 &&
        (reportedUsage.inputTokens != null ||
            reportedUsage.outputTokens != null ||
            reportedUsage.totalTokens != null)) {
      throw const FormatException('Inconsistent reported AI usage');
    }
  }

  final String day;
  final int reservedCalls, reservedTokens, completedCalls, failedCalls;
  final int unknownUsageCalls, reportedUsageCalls;
  final AiUsage reportedUsage;

  AiUsageDay copyWith({
    int? reservedCalls,
    int? reservedTokens,
    int? completedCalls,
    int? failedCalls,
    int? unknownUsageCalls,
    int? reportedUsageCalls,
    AiUsage? reportedUsage,
  }) => AiUsageDay(
    day: day,
    reservedCalls: reservedCalls ?? this.reservedCalls,
    reservedTokens: reservedTokens ?? this.reservedTokens,
    completedCalls: completedCalls ?? this.completedCalls,
    failedCalls: failedCalls ?? this.failedCalls,
    unknownUsageCalls: unknownUsageCalls ?? this.unknownUsageCalls,
    reportedUsageCalls: reportedUsageCalls ?? this.reportedUsageCalls,
    reportedUsage: reportedUsage ?? this.reportedUsage,
  );

  Map<String, Object?> toJson() => {
    'day': day,
    'reservedCalls': reservedCalls,
    'reservedTokens': reservedTokens,
    'completedCalls': completedCalls,
    'failedCalls': failedCalls,
    'unknownUsageCalls': unknownUsageCalls,
    'reportedUsageCalls': reportedUsageCalls,
    'inputTokens': reportedUsage.inputTokens,
    'outputTokens': reportedUsage.outputTokens,
    'totalTokens': reportedUsage.totalTokens,
  };

  factory AiUsageDay.fromJson(Object? value) {
    final data = _object(value, const {
      'day',
      'reservedCalls',
      'reservedTokens',
      'completedCalls',
      'failedCalls',
      'unknownUsageCalls',
      'reportedUsageCalls',
      'inputTokens',
      'outputTokens',
      'totalTokens',
    });
    if (data['day'] is! String) {
      throw const FormatException('Invalid AI usage day');
    }
    return AiUsageDay(
      day: data['day'] as String,
      reservedCalls: _count(data['reservedCalls']),
      reservedTokens: _count(data['reservedTokens']),
      completedCalls: _count(data['completedCalls']),
      failedCalls: _count(data['failedCalls']),
      unknownUsageCalls: _count(data['unknownUsageCalls']),
      reportedUsageCalls: _count(data['reportedUsageCalls']),
      reportedUsage: AiUsage(
        inputTokens: _optionalCount(data['inputTokens']),
        outputTokens: _optionalCount(data['outputTokens']),
        totalTokens: _optionalCount(data['totalTokens']),
      ),
    );
  }
}

/// An unfinished reservation survives process interruption. Only its local
/// numeric identity, UTC day and conservative bounds are stored.
final class AiUsageReservation {
  AiUsageReservation({
    required this.id,
    required this.day,
    required this.calls,
    required this.tokens,
  }) {
    _count(id);
    _day(day);
    if (calls < 1 || calls > 10) {
      throw const FormatException('Invalid AI usage reservation');
    }
    _count(tokens);
  }
  final int id;
  final String day;
  final int calls, tokens;
  Map<String, Object?> toJson() => {
    'id': id,
    'day': day,
    'calls': calls,
    'tokens': tokens,
  };
  factory AiUsageReservation.fromJson(Object? value) {
    final data = _object(value, const {'id', 'day', 'calls', 'tokens'});
    if (data['day'] is! String) {
      throw const FormatException('Invalid AI usage day');
    }
    return AiUsageReservation(
      id: _count(data['id']),
      day: data['day'] as String,
      calls: _count(data['calls'], max: 10),
      tokens: _count(data['tokens']),
    );
  }
}

/// Deliberately small state: seven UTC days, eight unfinished reservations and
/// 32 endpoint cooldowns. Serialization never includes profiles or requests.
final class AiUsageState {
  AiUsageState({
    Iterable<AiUsageDay> days = const [],
    Iterable<AiUsageReservation> pending = const [],
    Map<String, DateTime> cooldowns = const {},
    this.nextReservationId = 0,
  }) : days = Map.unmodifiable({for (final day in days) day.day: day}),
       pending = List.unmodifiable(pending),
       cooldowns = Map.unmodifiable({
         for (final entry in cooldowns.entries) entry.key: entry.value.toUtc(),
       }) {
    if (this.days.length > maxDays ||
        this.days.length != days.length ||
        this.pending.length > maxPending ||
        this.pending.map((value) => value.id).toSet().length !=
            this.pending.length ||
        this.cooldowns.length > maxCooldowns) {
      throw const FormatException('AI usage metadata exceeds its limit');
    }
    _count(nextReservationId);
    if (this.pending.any((value) => value.id >= nextReservationId)) {
      throw const FormatException('Invalid AI usage reservation identity');
    }
    for (final day in this.days.values) {
      final reservations = this.pending.where((value) => value.day == day.day);
      final calls = reservations.fold<int>(
        0,
        (sum, value) => sum + value.calls,
      );
      final tokens = reservations.fold<int>(
        0,
        (sum, value) => sum + value.tokens,
      );
      if (calls > day.reservedCalls - day.completedCalls - day.failedCalls ||
          tokens > day.reservedTokens) {
        throw const FormatException('Inconsistent AI usage reservations');
      }
    }
    for (final entry in this.cooldowns.entries) {
      if (entry.key.isEmpty ||
          entry.key.length > 2080 ||
          entry.key.contains(RegExp(r'[\x00-\x1f\x7f]')) ||
          entry.value.year < 1970 ||
          entry.value.year > 9999) {
        throw const FormatException('Invalid AI cooldown metadata');
      }
    }
  }

  static const maxDays = 7, maxPending = 8, maxCooldowns = 32;
  final Map<String, AiUsageDay> days;
  final List<AiUsageReservation> pending;
  final Map<String, DateTime> cooldowns;
  final int nextReservationId;

  AiUsageState copyWith({
    Iterable<AiUsageDay>? days,
    Iterable<AiUsageReservation>? pending,
    Map<String, DateTime>? cooldowns,
    int? nextReservationId,
  }) => AiUsageState(
    days: days ?? this.days.values,
    pending: pending ?? this.pending,
    cooldowns: cooldowns ?? this.cooldowns,
    nextReservationId: nextReservationId ?? this.nextReservationId,
  );

  Map<String, Object?> toJson() => {
    'schema': 1,
    'days': days.values.map((day) => day.toJson()).toList(),
    'pending': pending.map((value) => value.toJson()).toList(),
    'cooldowns': {
      for (final entry in cooldowns.entries)
        entry.key: entry.value.millisecondsSinceEpoch,
    },
    'nextReservationId': nextReservationId,
  };

  factory AiUsageState.fromJson(Object? value) {
    final data = _object(value, const {
      'schema',
      'days',
      'pending',
      'cooldowns',
      'nextReservationId',
    });
    final days = data['days'],
        pending = data['pending'],
        cooldowns = data['cooldowns'];
    if (data['schema'] != 1 ||
        days is! List ||
        days.length > maxDays ||
        pending is! List ||
        pending.length > maxPending ||
        cooldowns is! Map ||
        cooldowns.length > maxCooldowns) {
      throw const FormatException('Invalid AI usage metadata');
    }
    final decodedCooldowns = <String, DateTime>{};
    for (final entry in cooldowns.entries) {
      if (entry.key is! String ||
          entry.value is! int ||
          (entry.value as int) < 0 ||
          (entry.value as int) > 253402300799999) {
        throw const FormatException('Invalid AI cooldown metadata');
      }
      decodedCooldowns[entry.key as String] =
          DateTime.fromMillisecondsSinceEpoch(entry.value as int, isUtc: true);
    }
    return AiUsageState(
      days: days.map(AiUsageDay.fromJson),
      pending: pending.map(AiUsageReservation.fromJson),
      cooldowns: decodedCooldowns,
      nextReservationId: _count(data['nextReservationId']),
    );
  }
}
