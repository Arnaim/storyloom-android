import 'json_value.dart';
import 'scenario_definition.dart';

enum CharacterAgeBand { minor, adult, unknown }
enum CharacterActivity { idle, converse, pursueGoal, rest, travel, investigate, work }
enum GoalStatus { available, active, blocked, completed, abandoned }

List<String> _strings(Object? value, String field) {
  if (value == null) return const [];
  if (value is String) return value.trim().isEmpty ? const [] : [value];
  return List.unmodifiable(requireList(value, field).map((e) => requireText(e, field)));
}

String _string(Object? value) => value is String ? value : '';

final class CharacterGoal {
  CharacterGoal({
    required String id,
    required String objective,
    required int priority,
    this.isPublic = false,
    this.activity = CharacterActivity.pursueGoal,
  }) : id = requireText(id, 'goal ID'),
       objective = requireText(objective, 'goal objective'),
       priority = requireInt(priority, 'goal priority') {
    if (priority > 100 || id.length > 128 || objective.length > 8000) {
      throw const FormatException('Invalid character goal limits');
    }
  }
  final String id;
  final String objective;
  final int priority;
  final bool isPublic;
  final CharacterActivity activity;

  Map<String, Object?> toJson() => {
    'id': id, 'objective': objective, 'priority': priority,
    'public': isPublic, 'activity': activity.name,
  };

  factory CharacterGoal.fromJson(Object? raw) {
    final data = jsonObject(raw);
    if (data.containsKey('public') && data['public'] is! bool) {
      throw const FormatException('Invalid goal visibility');
    }
    return CharacterGoal(
      id: requireText(data['id'], 'goal ID'),
      objective: requireText(data['objective'], 'goal objective'),
      priority: requireInt(data['priority'] ?? 50, 'goal priority'),
      isPublic: data['public'] as bool? ?? false,
      activity: CharacterActivity.values.byName((data['activity'] ?? 'pursueGoal') as String),
    );
  }
}

/// Derived from an immutable scenario revision. Legacy text remains intact
/// in ScenarioEntity.source; this adapter never rewrites or invents a profile.
/// New scenarios can supply a typed "character" object with stable goal IDs,
/// explicit age, location, values and knowledge. No story-specific branches.
final class CharacterProfile {
  CharacterProfile._({
    required this.id, required this.name, required this.description,
    required this.personality, required this.speechStyle, required this.profession,
    required this.backstory, required this.ageYears, required this.goals,
    required this.values, required this.fears, required this.knowledge,
    required this.secrets, required this.initialLocationId,
    required this.publicDescription, required this.publicPersonality,
    required this.publicSpeechStyle, required this.publicProfession,
  });

  final String id;
  final String name;
  final String description;
  final String personality;
  final String speechStyle;
  final String profession;
  final String backstory;
  final int? ageYears;
  final List<CharacterGoal> goals;
  final List<String> values;
  final List<String> fears;
  final List<String> knowledge;
  final List<String> secrets;
  final String? initialLocationId;
  final String publicDescription;
  final String publicPersonality;
  final String publicSpeechStyle;
  final String publicProfession;

  CharacterAgeBand get ageBand => ageYears == null ? CharacterAgeBand.unknown
      : ageYears! < 18 ? CharacterAgeBand.minor : CharacterAgeBand.adult;

  factory CharacterProfile.fromEntity(ScenarioEntity actor) {
    final source = actor.source;
    final structured = source['character'] == null
        ? const <String, Object?>{} : jsonObject(source['character']);
    Object? field(String key) => structured.containsKey(key) ? structured[key] : source[key];
    final description = _string(field('description'));
    final personality = _string(field('personality'));
    final speech = _string(field('speech_style'));
    final goals = <CharacterGoal>[];
    final rawGoals = field('goals');
    if (rawGoals is List && rawGoals.any((e) => e is Map)) {
      goals.addAll(rawGoals.map(CharacterGoal.fromJson));
    } else {
      final strings = _strings(rawGoals, 'goals');
      for (var i = 0; i < strings.length; i++) {
        goals.add(CharacterGoal(id: 'legacy-goal-$i', objective: strings[i], priority: 50));
      }
    }
    if (goals.map((g) => g.id).toSet().length != goals.length) {
      throw const FormatException('Duplicate goal IDs');
    }
    if (goals.length > 32) throw const FormatException('Too many character goals');
    final public = structured['public'] == null
        ? const <String, Object?>{} : jsonObject(structured['public']);
    return CharacterProfile._(
      id: actor.id, name: actor.name, description: description,
      personality: personality, speechStyle: speech,
      profession: _string(field('profession_class')),
      backstory: _string(field('backstory_hook')),
      ageYears: _declaredAge(field('ageYears') ?? field('age'), description),
      goals: List.unmodifiable(goals),
      values: List.unmodifiable(_strings(field('values'), 'values')),
      fears: List.unmodifiable(_strings(field('fears'), 'fears')),
      knowledge: List.unmodifiable(_strings(field('knowledge'), 'knowledge')),
      secrets: List.unmodifiable(_strings(field('secrets'), 'secrets')),
      initialLocationId: field('initialLocationId') == null ? null
          : requireText(field('initialLocationId'), 'initial location'),
      publicDescription: _string(public['description']),
      publicPersonality: _string(public['personality']),
      publicSpeechStyle: _string(public['speech_style']),
      publicProfession: _string(public['profession_class']),
    );
  }

  /// Conservative: only explicit ages or unambiguous leading/age-labeled
  /// legacy declarations. Do not infer adulthood from occupation or rating.
  /// If explicit age and a legacy declaration disagree, fail to unknown/minor.
  static int? _declaredAge(Object? value, String description) {
    final declared = <int>{};
    if (value != null) {
      if (value is! int || value < 0 || value > 150) {
        return null;
      }
      declared.add(value);
    }
    final labeled = RegExp(r'\bage\s*[:=]?\s*(\d{1,3})\b', caseSensitive: false);
    final leading = RegExp(r'^\s*(\d{1,3})(?:\s+years?\s+old|-year-old|\s*\.)',
      caseSensitive: false);
    for (final match in labeled.allMatches(description)) {
      final age = int.parse(match.group(1)!);
      if (age <= 150) declared.add(age);
    }
    final first = leading.firstMatch(description);
    if (first != null) {
      final age = int.parse(first.group(1)!);
      if (age <= 150) declared.add(age);
    }
    // Legacy biographies sometimes begin with a spelled-out age.
    const units = {'one':1,'two':2,'three':3,'four':4,'five':5,'six':6,'seven':7,
      'eight':8,'nine':9,'ten':10,'eleven':11,'twelve':12,'thirteen':13,
      'fourteen':14,'fifteen':15,'sixteen':16,'seventeen':17,'eighteen':18,'nineteen':19};
    const tens = {'twenty':20,'thirty':30,'forty':40,'fifty':50,'sixty':60,
      'seventy':70,'eighty':80,'ninety':90};
    final word = RegExp(r'^\s*([a-z]+)(?:[- ]([a-z]+))?\s*\.',
      caseSensitive: false).firstMatch(description.toLowerCase());
    if (word != null) {
      final a = word.group(1)!;
      final b = word.group(2);
      final base = units[a] ?? tens[a];
      if (base != null && (b == null || (tens.containsKey(a) &&
          units.containsKey(b) && units[b]! <= 9))) {
        declared.add(base + (b == null ? 0 : units[b]!));
      }
    }
    if (declared.isEmpty) return null;
    final minors = declared.where((age) => age < 18).toList()..sort();
    if (minors.isNotEmpty) return minors.first;
    return declared.length == 1 ? declared.single : null;
  }
}

List<CharacterProfile> scenarioCharacters(ScenarioDefinition scenario) {
  final profiles = scenario.actors.map(CharacterProfile.fromEntity).toList();
  final locations = scenario.locations.map((e) => e.id).toSet();
  for (final profile in profiles) {
    if (profile.initialLocationId != null && !locations.contains(profile.initialLocationId)) {
      throw const FormatException('Unknown character initial location');
    }
  }
  return List.unmodifiable(profiles);
}
