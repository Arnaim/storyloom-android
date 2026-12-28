import '../domain/json_value.dart';
import 'ai_gateway.dart';

/// Presentation and generation preferences only. Credentials have a separate
/// endpoint-bound secret store and are never serialized here.
final class SessionPreferences {
  SessionPreferences({
    this.profile,
    this.darkMode = true,
    this.extractObservations = false,
    this.inputTokenBudget = 8000,
    this.maxOutputTokens = 1024,
    this.temperature = 0.8,
    this.dailyCallLimit = 0,
    this.dailyTokenLimit = 0,
  }) {
    if (inputTokenBudget < 512 ||
        inputTokenBudget > 1000000 ||
        maxOutputTokens < 64 ||
        maxOutputTokens > 32768 ||
        !temperature.isFinite ||
        temperature < 0 ||
        temperature > 2 ||
        dailyCallLimit < 0 ||
        dailyCallLimit > 100000 ||
        dailyTokenLimit < 0 ||
        dailyTokenLimit > 1000000000) {
      throw const FormatException('Invalid reading or generation preferences');
    }
  }

  final AiProfile? profile;
  final bool darkMode;
  final bool extractObservations;
  final int inputTokenBudget;
  final int maxOutputTokens;
  final double temperature;

  /// Optional local caps; zero leaves that cap disabled. Provider quotas are
  /// independent and may be lower. Usage days are measured in UTC.
  final int dailyCallLimit;
  final int dailyTokenLimit;

  SessionPreferences copyWith({
    AiProfile? profile,
    bool clearProfile = false,
    bool? darkMode,
    bool? extractObservations,
    int? inputTokenBudget,
    int? maxOutputTokens,
    double? temperature,
    int? dailyCallLimit,
    int? dailyTokenLimit,
  }) => SessionPreferences(
    profile: clearProfile ? null : profile ?? this.profile,
    darkMode: darkMode ?? this.darkMode,
    extractObservations: extractObservations ?? this.extractObservations,
    inputTokenBudget: inputTokenBudget ?? this.inputTokenBudget,
    maxOutputTokens: maxOutputTokens ?? this.maxOutputTokens,
    temperature: temperature ?? this.temperature,
    dailyCallLimit: dailyCallLimit ?? this.dailyCallLimit,
    dailyTokenLimit: dailyTokenLimit ?? this.dailyTokenLimit,
  );

  Map<String, Object?> toJson() => {
    'schema': 1,
    if (profile != null) 'profile': profile!.toJson(),
    'darkMode': darkMode,
    'extractObservations': extractObservations,
    'inputTokenBudget': inputTokenBudget,
    'maxOutputTokens': maxOutputTokens,
    'temperature': temperature,
    'dailyCallLimit': dailyCallLimit,
    'dailyTokenLimit': dailyTokenLimit,
  };

  factory SessionPreferences.fromJson(Object? value) {
    final data = jsonObject(value);
    const keys = {
      'schema',
      'profile',
      'darkMode',
      'extractObservations',
      'inputTokenBudget',
      'maxOutputTokens',
      'temperature',
      'dailyCallLimit',
      'dailyTokenLimit',
    };
    if (data.keys.any((key) => !keys.contains(key)) ||
        data['schema'] != 1 ||
        data['darkMode'] is! bool ||
        data['extractObservations'] is! bool ||
        data['temperature'] is! num) {
      throw const FormatException('Invalid saved preferences');
    }
    return SessionPreferences(
      profile: data['profile'] == null
          ? null
          : AiProfile.fromJson(data['profile']),
      darkMode: data['darkMode'] as bool,
      extractObservations: data['extractObservations'] as bool,
      inputTokenBudget: requireInt(data['inputTokenBudget'], 'input budget'),
      maxOutputTokens: requireInt(data['maxOutputTokens'], 'output limit'),
      temperature: (data['temperature'] as num).toDouble(),
      dailyCallLimit: requireInt(
        data['dailyCallLimit'] ?? 0,
        'daily call limit',
      ),
      dailyTokenLimit: requireInt(
        data['dailyTokenLimit'] ?? 0,
        'daily token limit',
      ),
    );
  }
}

abstract interface class SessionPreferencesStore {
  Future<SessionPreferences> load();
  Future<void> save(SessionPreferences preferences);
}
