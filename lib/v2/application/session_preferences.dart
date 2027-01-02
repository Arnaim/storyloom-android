import '../domain/json_value.dart';
import 'ai_gateway.dart';

/// Presentation and generation preferences only. Credentials have a separate
/// endpoint-bound secret store and are never serialized here.
final class SessionPreferences {
  SessionPreferences({
    this.profile,
    this.darkMode = true,
    this.readerFontSize = 18,
    this.readerLineSpacing = 1.65,
    this.readerBubbleOpacity = 1.0,
    this.showSceneArt = true,
    this.focusReading = false,
    this.extractObservations = false,
    this.inputTokenBudget = 8000,
    this.maxOutputTokens = 1024,
    this.temperature = 0.8,
    this.dailyCallLimit = 0,
    this.dailyTokenLimit = 0,
  }) {
    if (!readerFontSizes.contains(readerFontSize) ||
        !readerLineSpacings.contains(readerLineSpacing) ||
        !readerBubbleOpacity.isFinite || readerBubbleOpacity < 0 || readerBubbleOpacity > 1 ||
        inputTokenBudget < 512 ||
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

  static const readerFontSizes = [16, 18, 22, 26];
  static const readerLineSpacings = [1.4, 1.65, 1.9];

  final AiProfile? profile;
  final bool darkMode;
  final int readerFontSize;
  final double readerLineSpacing;
  /// Alpha of text backing surfaces, not of the text or artwork itself.
  final double readerBubbleOpacity;
  final bool showSceneArt;
  /// Focus mode hides secondary reader chrome and artwork, not story text.
  final bool focusReading;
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
    int? readerFontSize,
    double? readerLineSpacing,
    double? readerBubbleOpacity,
    bool? showSceneArt,
    bool? focusReading,
    bool? extractObservations,
    int? inputTokenBudget,
    int? maxOutputTokens,
    double? temperature,
    int? dailyCallLimit,
    int? dailyTokenLimit,
  }) => SessionPreferences(
    profile: clearProfile ? null : profile ?? this.profile,
    darkMode: darkMode ?? this.darkMode,
    readerFontSize: readerFontSize ?? this.readerFontSize,
    readerLineSpacing: readerLineSpacing ?? this.readerLineSpacing,
    readerBubbleOpacity: readerBubbleOpacity ?? this.readerBubbleOpacity,
    showSceneArt: showSceneArt ?? this.showSceneArt,
    focusReading: focusReading ?? this.focusReading,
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
    // Defaults retain the original wire shape for existing installations.
    if (readerFontSize != 18) 'readerFontSize': readerFontSize,
    if (readerLineSpacing != 1.65) 'readerLineSpacing': readerLineSpacing,
    if (readerBubbleOpacity != 1.0) 'readerBubbleOpacity': readerBubbleOpacity,
    if (!showSceneArt) 'showSceneArt': false,
    if (focusReading) 'focusReading': true,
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
      'readerFontSize',
      'readerLineSpacing',
      'readerBubbleOpacity',
      'showSceneArt',
      'focusReading',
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
        (data.containsKey('readerLineSpacing') && data['readerLineSpacing'] is! num) ||
        (data.containsKey('readerBubbleOpacity') && data['readerBubbleOpacity'] is! num) ||
        (data.containsKey('readerFontSize') && data['readerFontSize'] is! int) ||
        (data.containsKey('showSceneArt') && data['showSceneArt'] is! bool) ||
        (data.containsKey('focusReading') && data['focusReading'] is! bool) ||
        data['extractObservations'] is! bool ||
        data['temperature'] is! num) {
      throw const FormatException('Invalid saved preferences');
    }
    return SessionPreferences(
      profile: data['profile'] == null
          ? null
          : AiProfile.fromJson(data['profile']),
      darkMode: data['darkMode'] as bool,
      readerFontSize: (data['readerFontSize'] as int?) ?? 18,
      readerLineSpacing: (data['readerLineSpacing'] as num?)?.toDouble() ?? 1.65,
      readerBubbleOpacity: (data['readerBubbleOpacity'] as num?)?.toDouble() ?? 1.0,
      showSceneArt: (data['showSceneArt'] as bool?) ?? true,
      focusReading: (data['focusReading'] as bool?) ?? false,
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
