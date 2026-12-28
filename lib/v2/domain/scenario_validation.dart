import 'dart:convert';

import 'character_profile.dart';
import 'experience_policy.dart';
import 'narrative_director.dart';
import 'narrative_models.dart';
import 'rpg_models.dart';
import 'scenario_assets.dart';
import 'scenario_definition.dart';
import 'simulation_models.dart';
import 'social_models.dart';
import 'social_policy.dart';

String _bounded(String value, int limit) =>
    String.fromCharCodes(value.runes.take(limit));

/// A safe field diagnostic. Messages never contain rejected authored values,
/// credentials, private biographies, or serialized input documents.
final class ScenarioIssue {
  ScenarioIssue({
    required String path,
    required String code,
    required String message,
  }) : path = _bounded(path, 256),
       code = _bounded(code, 64),
       message = _bounded(message, 240);

  final String path;
  final String code;
  final String message;

  Map<String, Object?> toJson() => {
    'path': path,
    'code': code,
    'message': message,
  };
}

final class ScenarioValidationReport {
  ScenarioValidationReport({
    required Iterable<ScenarioIssue> issues,
    this.definition,
  }) : issues = List.unmodifiable(issues.take(ScenarioValidator.maxIssues));

  final List<ScenarioIssue> issues;
  final ScenarioDefinition? definition;
  bool get isValid => issues.isEmpty && definition != null;
}

/// Compatible with callers already handling malformed import FormatExceptions.
/// The source document is deliberately absent from this exception.
final class ScenarioValidationException extends FormatException {
  ScenarioValidationException(Iterable<ScenarioIssue> issues)
    : issues = List.unmodifiable(issues.take(ScenarioValidator.maxIssues)),
      super('Scenario authoring validation failed.');

  final List<ScenarioIssue> issues;
}

/// Publication validation, separate from historical replay. Drafts can use
/// [checkJson] while incomplete; only a playable scenario needs [requireValid].
/// No validation step rewrites source text, changes ages, or invokes an AI.
final class ScenarioValidator {
  const ScenarioValidator();

  static const maxIssues = 32;
  static const maxJsonDepth = 32;
  static const maxJsonNodes = 100000;
  static const maxStringBytes = 64 * 1024;
  static const maxDocumentBytes = 2 * 1024 * 1024;
  static const maxRevision = 0x7fffffff;

  /// Bounds raw JSON before any recursive immutable conversion. Nodes include
  /// containers, values and object keys. Canonical encoded bytes are counted
  /// incrementally, including escaping and keys.
  /// This also rejects cycles by their finite depth bound and non-JSON values.
  static void checkJson(Object? value) => _JsonBudget().check(value);

  ScenarioValidationReport inspect(Object? document) {
    final raw = document is ScenarioDefinition ? document.toJson() : document;
    try {
      checkJson(raw);
    } on ScenarioValidationException catch (error) {
      return ScenarioValidationReport(issues: error.issues);
    }

    final shape = _AuthoringShape();
    shape.definition(raw);
    if (shape.issues.isNotEmpty) {
      return ScenarioValidationReport(issues: shape.issues);
    }

    ScenarioDefinition? candidate;
    void subsystem(String path, String code, void Function() validate) {
      try {
        validate();
      } on Object catch (error) {
        if (error is! FormatException &&
            error is! ArgumentError &&
            error is! TypeError) {
          rethrow;
        }
        shape.issue(path, code, 'This authored definition is invalid.');
      }
    }

    subsystem(r'$', 'definition', () {
      candidate = ScenarioDefinition.fromJson(raw);
    });
    final scenario = candidate;
    if (scenario == null) {
      return ScenarioValidationReport(issues: shape.issues);
    }
    subsystem(r'$.actors', 'characters', () {
      scenarioCharacters(scenario);
    });
    subsystem(r'$.source.experience', 'experience', () {
      ExperiencePolicy.fromScenario(scenario);
    });
    subsystem(r'$.source.worldSimulation', 'simulation', () {
      WorldSimulationDefinition.fromScenario(scenario);
    });
    subsystem(r'$.source.narrativeArcs', 'narrative', () {
      narrativeArcs(scenario);
    });
    subsystem(r'$.source.rpg', 'rpg', () {
      RpgDefinition.fromScenario(scenario);
    });
    subsystem(r'$.source.playerSocial', 'social', () {
      final policies = SocialPolicyResolver(scenario);
      for (final actor in scenario.actors) {
        policies.forPair('player', actor.id);
        policies.forPair(actor.id, 'player');
      }
    });
    subsystem(r'$.source', 'artwork', () {
      // Syntax only. A portable package separately checks attachment bytes
      // and completeness; validation never reads files or fetches a URL.
      ScenarioArtwork.referencedAssetIds(scenario);
    });
    return ScenarioValidationReport(
      issues: shape.issues,
      definition: shape.issues.isEmpty ? scenario : null,
    );
  }

  ScenarioDefinition requireValid(Object? document) {
    final report = inspect(document);
    if (!report.isValid) throw ScenarioValidationException(report.issues);
    return report.definition!;
  }

  void validate(ScenarioDefinition definition) {
    requireValid(definition);
  }
}

final class _JsonBudget {
  int _nodes = 0;
  int _bytes = 0;

  Never _reject(String code, String message) =>
      throw ScenarioValidationException([
        ScenarioIssue(path: r'$', code: code, message: message),
      ]);

  void _addBytes(int count) {
    _bytes += count;
    if (_bytes > ScenarioValidator.maxDocumentBytes) {
      _reject('jsonBytes', 'Scenario JSON exceeds the two MiB limit.');
    }
  }

  void _node() {
    if (++_nodes > ScenarioValidator.maxJsonNodes) {
      _reject('jsonNodes', 'Scenario JSON has too many values and keys.');
    }
  }

  void _string(String value) {
    if (value.length > ScenarioValidator.maxStringBytes) {
      _reject('jsonString', 'A JSON string exceeds the 64 KiB limit.');
    }
    for (var i = 0; i < value.length; i++) {
      final unit = value.codeUnitAt(i);
      if (unit >= 0xd800 && unit <= 0xdbff) {
        if (++i >= value.length ||
            value.codeUnitAt(i) < 0xdc00 ||
            value.codeUnitAt(i) > 0xdfff) {
          _reject('jsonUnicode', 'JSON text must contain valid Unicode.');
        }
      } else if (unit >= 0xdc00 && unit <= 0xdfff) {
        _reject('jsonUnicode', 'JSON text must contain valid Unicode.');
      }
    }
    if (utf8.encode(value).length > ScenarioValidator.maxStringBytes) {
      _reject('jsonString', 'A JSON string exceeds the 64 KiB limit.');
    }
    _addBytes(utf8.encode(jsonEncode(value)).length);
  }

  void check(Object? value, [int depth = 0]) {
    if (depth > ScenarioValidator.maxJsonDepth) {
      _reject('jsonDepth', 'Scenario JSON exceeds the nesting limit.');
    }
    _node();
    if (value == null) {
      _addBytes(4);
    } else if (value is String) {
      _string(value);
    } else if (value is bool || value is int) {
      _addBytes(jsonEncode(value).length);
    } else if (value is double && value.isFinite) {
      _addBytes(jsonEncode(value).length);
    } else if (value is List) {
      _addBytes(2);
      for (var i = 0; i < value.length; i++) {
        if (i > 0) _addBytes(1);
        check(value[i], depth + 1);
      }
    } else if (value is Map) {
      _addBytes(2);
      var first = true;
      for (final entry in value.entries) {
        final key = entry.key;
        if (key is! String) {
          _reject('jsonKey', 'JSON object keys must be strings.');
        }
        if (!first) _addBytes(1);
        first = false;
        _node();
        _string(key);
        _addBytes(1);
        check(entry.value, depth + 1);
      }
    } else {
      _reject('jsonType', 'Only finite JSON values are accepted.');
    }
  }
}

final class _AuthoringShape {
  final List<ScenarioIssue> issues = [];
  final Set<String> _actors = {};
  final Set<String> _locations = {};

  static final _controls = RegExp(
    r'[\x00-\x1f\x7f-\x9f\u200b-\u200f\u202a-\u202e\u2060-\u206f\ufeff]',
  );
  static final _fieldName = RegExp(r'^[A-Za-z_][A-Za-z0-9_]{0,63}$');
  static const _transportFields = {
    'apiKey',
    'api_key',
    'apiKeys',
    'authorization',
    'credentials',
    'accessToken',
    'access_token',
    'provider',
    'providers',
    'providerProfiles',
    'providerSettings',
    'aiProfile',
    'aiProfiles',
    'endpoint',
    'baseUrl',
    'headers',
    'settings',
    'secretStore',
  };
  static const _sourceFields = {
    'id',
    'title',
    'description',
    'genre',
    'tags',
    'premise',
    'opening_scene',
    'world_description',
    'rules',
    'tone',
    'narrator_style',
    'content_rating',
    'rpg_enabled',
    'player_role',
    'npcs',
    'locations',
    'lore',
    'opening_suggestions',
    'is_sample',
    'play_count',
    'author',
    'cover_art',
    'background_art',
    'seed_version',
    'forks',
    'experience',
    'playerSocial',
    'romanceEnabled',
    'worldSimulation',
    'narrativeArcs',
    'rpg',
  };
  static const _profileFields = {
    'description',
    'personality',
    'speech_style',
    'profession_class',
    'backstory_hook',
    'ageYears',
    'age',
    'goals',
    'values',
    'fears',
    'knowledge',
    'secrets',
    'initialLocationId',
  };

  void issue(String path, String code, String message) {
    if (issues.length < ScenarioValidator.maxIssues) {
      issues.add(ScenarioIssue(path: path, code: code, message: message));
    }
  }

  String child(String path, String key) =>
      '$path.${_fieldName.hasMatch(key) ? key : '<field>'}';

  Map<String, Object?>? object(Object? value, String path) {
    if (value is! Map) {
      issue(path, 'type', 'Expected a JSON object.');
      return null;
    }
    return value.cast<String, Object?>();
  }

  List<Object?>? list(Object? value, String path, int limit, {int min = 0}) {
    if (value is! List) {
      issue(path, 'type', 'Expected a JSON array.');
      return null;
    }
    if (value.length < min || value.length > limit) {
      issue(path, 'count', 'This array is outside its permitted size.');
      return null;
    }
    return value.cast<Object?>();
  }

  void fields(
    Map<String, Object?> value,
    String path,
    Set<String> allowed, {
    Set<String> required = const {},
  }) {
    for (final key in value.keys) {
      if (allowed.contains(key)) continue;
      final transport = _transportFields.contains(key);
      issue(
        child(path, key),
        transport ? 'transportField' : 'unknownField',
        transport
            ? 'Provider settings and credentials do not belong in a scenario.'
            : 'This field is not supported at this authoring position.',
      );
    }
    for (final key in required) {
      if (!value.containsKey(key)) {
        issue(child(path, key), 'required', 'This field is required.');
      }
    }
  }

  String? text(
    Object? value,
    String path, {
    int max = ScenarioValidator.maxStringBytes,
    bool nonempty = false,
    bool nullable = false,
  }) {
    if (nullable && value == null) return null;
    if (value is! String) {
      issue(path, 'type', 'Expected text.');
      return null;
    }
    if ((nonempty && value.trim().isEmpty) || value.length > max) {
      issue(
        path,
        'text',
        'This text is empty or exceeds its permitted length.',
      );
      return null;
    }
    return value;
  }

  String? id(Object? value, String path, {int max = 128}) {
    final result = text(value, path, max: max, nonempty: true);
    if (result != null &&
        (result != result.trim() || _controls.hasMatch(result))) {
      issue(
        path,
        'identity',
        'IDs must be trimmed and contain no control characters.',
      );
      return null;
    }
    return result;
  }

  void number(Object? value, String path, {int min = 0, int max = 0x7fffffff}) {
    if (value is! int || value < min || value > max) {
      issue(path, 'number', 'Expected an integer within the permitted range.');
    }
  }

  void boolean(Object? value, String path) {
    if (value is! bool) issue(path, 'type', 'Expected a boolean.');
  }

  void choice(Object? value, String path, Iterable<String> names) {
    if (value is! String || !names.contains(value)) {
      issue(path, 'choice', 'This option is not supported.');
    }
  }

  void strings(Object? value, String path, {int limit = 128, int max = 8000}) {
    // Legacy profiles accept a single prose entry as well as an array.
    if (value == null) return;
    if (value is String) {
      text(value, path, max: max);
      return;
    }
    final values = list(value, path, limit);
    if (values == null) return;
    for (var i = 0; i < values.length; i++) {
      text(values[i], '$path[$i]', max: max, nonempty: true);
    }
  }

  void definition(Object? raw) {
    final data = object(raw, r'$');
    if (data == null) return;
    const required = {
      'schema',
      'id',
      'revision',
      'title',
      'rating',
      'rpgEnabled',
      'actors',
      'locations',
      'source',
    };
    fields(data, r'$', required, required: required);
    if (data['schema'] is! int ||
        data['schema'] != ScenarioDefinition.schemaVersion) {
      issue(r'$.schema', 'schema', 'Unsupported scenario schema.');
    }
    id(data['id'], r'$.id');
    number(data['revision'], r'$.revision', min: 1);
    text(data['title'], r'$.title', max: 240, nonempty: true);
    choice(
      data['rating'],
      r'$.rating',
      AudienceRating.values.map((v) => v.name),
    );
    boolean(data['rpgEnabled'], r'$.rpgEnabled');
    final actors = list(data['actors'], r'$.actors', 256);
    final locations = list(data['locations'], r'$.locations', 256);
    final entities = <(Object?, String, bool)>[
      if (actors != null)
        for (var i = 0; i < actors.length; i++)
          (
            actors[i],
            r'$.actors'
                '[$i]',
            true,
          ),
      if (locations != null)
        for (var i = 0; i < locations.length; i++)
          (
            locations[i],
            r'$.locations'
                '[$i]',
            false,
          ),
    ];
    final unique = <String>{'player'};
    for (final (rawEntity, path, actor) in entities) {
      final entity = object(rawEntity, path);
      if (entity == null) continue;
      fields(
        entity,
        path,
        {'id', 'name', 'source'},
        required: {'id', 'name', 'source'},
      );
      final key = id(entity['id'], '$path.id', max: 512);
      if (key != null) {
        if (!unique.add(key)) {
          issue(
            '$path.id',
            'duplicate',
            'Entity IDs must be globally unique and cannot be player.',
          );
        }
        (actor ? _actors : _locations).add(key);
      }
      text(entity['name'], '$path.name', max: 256, nonempty: true);
    }
    for (final (rawEntity, path, actor) in entities) {
      if (rawEntity is! Map) continue;
      final source = object(rawEntity['source'], '$path.source');
      if (source == null) continue;
      if (actor) {
        actorSource(
          source,
          '$path.source',
          owner: rawEntity['id'] is String ? rawEntity['id'] as String : null,
          canonical: true,
        );
      } else {
        locationSource(source, '$path.source');
      }
    }
    final source = object(data['source'], r'$.source');
    if (source != null) scenarioSource(source, r'$.source');
  }

  void profileFields(
    Map<String, Object?> data,
    String path, {
    required bool canonical,
  }) {
    for (final key in [
      'description',
      'personality',
      'speech_style',
      'profession_class',
      'backstory_hook',
    ]) {
      if (data.containsKey(key)) text(data[key], child(path, key));
    }
    for (final key in ['ageYears', 'age']) {
      if (data[key] != null) number(data[key], child(path, key), max: 150);
    }
    for (final key in ['values', 'fears', 'knowledge', 'secrets']) {
      if (data.containsKey(key)) strings(data[key], child(path, key));
    }
    if (data['initialLocationId'] != null) {
      final location = id(
        data['initialLocationId'],
        '$path.initialLocationId',
        max: 512,
      );
      if (canonical && location != null && !_locations.contains(location)) {
        issue(
          '$path.initialLocationId',
          'reference',
          'The initial location is not in this scenario.',
        );
      }
    }
    if (data['goals'] != null) goals(data['goals'], '$path.goals');
  }

  void actorSource(
    Map<String, Object?> data,
    String path, {
    String? owner,
    required bool canonical,
  }) {
    fields(data, path, {..._profileFields, 'id', 'name', 'image', 'character'});
    if (data.containsKey('name')) text(data['name'], '$path.name', max: 256);
    if (data.containsKey('id')) legacyIdentity(data['id'], '$path.id');
    if (data.containsKey('image')) {
      text(data['image'], '$path.image', nullable: true);
    }
    profileFields(
      data,
      path,
      canonical: canonical && data['character'] == null,
    );
    if (data['character'] == null) return;
    final character = object(data['character'], '$path.character');
    if (character == null) return;
    final target = '$path.character';
    fields(character, target, {
      ..._profileFields,
      'public',
      'social',
      'romanceWith',
    });
    profileFields(character, target, canonical: canonical);
    if (character['public'] != null) {
      final public = object(character['public'], '$target.public');
      if (public != null) {
        fields(public, '$target.public', {
          'description',
          'personality',
          'speech_style',
          'profession_class',
        });
        for (final key in public.keys) {
          if (const {
            'description',
            'personality',
            'speech_style',
            'profession_class',
          }.contains(key)) {
            text(public[key], child('$target.public', key));
          }
        }
      }
    }
    if (character['social'] != null) {
      traits(character['social'], '$target.social');
    }
    if (character['romanceWith'] != null) {
      counterparts(
        character['romanceWith'],
        '$target.romanceWith',
        owner,
        canonical: canonical,
      );
    }
    // Structured fields may fall back to a legacy field when omitted. Check
    // the active initial-location reference even in that mixed representation.
    if (canonical &&
        !character.containsKey('initialLocationId') &&
        data['initialLocationId'] != null) {
      final location = data['initialLocationId'];
      if (location is String && !_locations.contains(location)) {
        issue(
          '$path.initialLocationId',
          'reference',
          'The initial location is not in this scenario.',
        );
      }
    }
  }

  void locationSource(Map<String, Object?> data, String path) {
    fields(data, path, {'id', 'name', 'description', 'image'});
    if (data.containsKey('id')) legacyIdentity(data['id'], '$path.id');
    if (data.containsKey('name')) text(data['name'], '$path.name', max: 256);
    if (data.containsKey('description')) {
      text(data['description'], '$path.description');
    }
    if (data.containsKey('image')) {
      text(data['image'], '$path.image', nullable: true);
    }
  }

  void legacyIdentity(Object? value, String path) {
    if (value is int) {
      number(value, path);
    } else {
      id(value, path, max: 512);
    }
  }

  void goals(Object? value, String path) {
    if (value is String) {
      text(value, path, max: 8000);
      return;
    }
    final values = list(value, path, 32);
    if (values == null) return;
    final structured = values.any((item) => item is Map);
    for (var i = 0; i < values.length; i++) {
      final target = '$path[$i]';
      if (!structured) {
        text(values[i], target, max: 8000, nonempty: true);
        continue;
      }
      final goal = object(values[i], target);
      if (goal == null) continue;
      fields(
        goal,
        target,
        {'id', 'objective', 'priority', 'public', 'activity'},
        required: {'id', 'objective'},
      );
      id(goal['id'], '$target.id');
      text(goal['objective'], '$target.objective', max: 8000, nonempty: true);
      if (goal.containsKey('priority')) {
        number(goal['priority'], '$target.priority', max: 100);
      }
      if (goal.containsKey('public')) boolean(goal['public'], '$target.public');
      if (goal.containsKey('activity')) {
        choice(
          goal['activity'],
          '$target.activity',
          CharacterActivity.values.map((a) => a.name),
        );
      }
    }
  }

  void traits(Object? value, String path) {
    final data = object(value, path);
    if (data == null) return;
    const numbers = {
      'openness',
      'warmth',
      'caution',
      'forgiveness',
      'competitiveness',
      'romancePace',
    };
    fields(data, path, {...numbers, 'romanceEnabled'});
    for (final key in numbers) {
      if (data.containsKey(key)) number(data[key], child(path, key), max: 100);
    }
    if (data.containsKey('romanceEnabled')) {
      boolean(data['romanceEnabled'], '$path.romanceEnabled');
    }
    // This constructor remains the authority for trait defaults and ranges.
    if (issues.isEmpty) SocialTraits.fromJson(data);
  }

  void counterparts(
    Object? value,
    String path,
    String? owner, {
    required bool canonical,
  }) {
    final values = list(value, path, 257);
    if (values == null) return;
    final unique = <String>{};
    for (var i = 0; i < values.length; i++) {
      final key = id(values[i], '$path[$i]', max: 512);
      if (key == null) continue;
      if (!unique.add(key)) {
        issue('$path[$i]', 'duplicate', 'Counterpart IDs must be unique.');
      }
      if (canonical &&
          (key == owner || key != 'player' && !_actors.contains(key))) {
        issue(
          '$path[$i]',
          'reference',
          'A counterpart must be another known actor.',
        );
      }
    }
  }

  void scenarioSource(Map<String, Object?> data, String path) {
    fields(data, path, _sourceFields);
    for (final key in [
      'description',
      'premise',
      'opening_scene',
      'world_description',
      'rules',
      'tone',
      'narrator_style',
      'player_role',
    ]) {
      if (data.containsKey(key)) text(data[key], child(path, key));
    }
    for (final key in ['title', 'genre', 'author']) {
      if (data.containsKey(key)) text(data[key], child(path, key), max: 240);
    }
    for (final key in ['cover_art', 'background_art']) {
      if (data.containsKey(key)) {
        text(data[key], child(path, key), nullable: true);
      }
    }
    if (data.containsKey('id')) legacyIdentity(data['id'], '$path.id');
    for (final key in ['play_count', 'seed_version']) {
      if (data.containsKey(key)) number(data[key], child(path, key));
    }
    for (final key in ['is_sample', 'rpg_enabled']) {
      if (data.containsKey(key) &&
          data[key] is! bool &&
          (data[key] is! int || data[key] != 0 && data[key] != 1)) {
        issue(
          child(path, key),
          'type',
          'Expected a legacy boolean or zero/one flag.',
        );
      }
    }
    if (data.containsKey('content_rating')) {
      choice(
        data['content_rating'],
        '$path.content_rating',
        AudienceRating.values.map((r) => r.name),
      );
    }
    for (final key in ['tags', 'opening_suggestions']) {
      if (!data.containsKey(key)) continue;
      final values = list(data[key], child(path, key), 64);
      if (values == null) continue;
      for (var i = 0; i < values.length; i++) {
        text(
          values[i],
          '${child(path, key)}[$i]',
          max: key == 'tags' ? 128 : 2000,
          nonempty: true,
        );
      }
    }
    for (final (key, actor) in [('npcs', true), ('locations', false)]) {
      if (!data.containsKey(key)) continue;
      final values = list(data[key], child(path, key), 256);
      if (values == null) continue;
      for (var i = 0; i < values.length; i++) {
        final target = '${child(path, key)}[$i]';
        final source = object(values[i], target);
        if (source == null) continue;
        if (actor) {
          actorSource(source, target, canonical: false);
        } else {
          locationSource(source, target);
        }
      }
    }
    if (data.containsKey('lore')) {
      final values = list(data['lore'], '$path.lore', 256);
      if (values != null) {
        for (var i = 0; i < values.length; i++) {
          final target = '$path.lore[$i]';
          final lore = object(values[i], target);
          if (lore == null) continue;
          fields(lore, target, {'id', 'name', 'description', 'type'});
          for (final key in ['name', 'description', 'type']) {
            if (lore.containsKey(key)) text(lore[key], child(target, key));
          }
          if (lore.containsKey('id')) id(lore['id'], '$target.id');
        }
      }
    }
    if (data.containsKey('forks')) forks(data['forks'], '$path.forks');
    if (data.containsKey('romanceEnabled')) {
      boolean(data['romanceEnabled'], '$path.romanceEnabled');
    }
    if (data['playerSocial'] != null) {
      final player = object(data['playerSocial'], '$path.playerSocial');
      if (player != null) {
        final target = '$path.playerSocial';
        fields(player, target, {'ageYears', 'traits', 'values', 'romanceWith'});
        if (player['ageYears'] != null) {
          number(player['ageYears'], '$target.ageYears', max: 150);
        }
        if (player['traits'] != null) {
          traits(player['traits'], '$target.traits');
        }
        if (player.containsKey('values')) {
          final values = list(player['values'], '$target.values', 128);
          if (values != null) {
            for (var i = 0; i < values.length; i++) {
              text(values[i], '$target.values[$i]', max: 8000, nonempty: true);
            }
          }
        }
        if (player['romanceWith'] != null) {
          counterparts(
            player['romanceWith'],
            '$target.romanceWith',
            'player',
            canonical: true,
          );
        }
      }
    }
    if (data['narrativeArcs'] != null) {
      arcs(data['narrativeArcs'], '$path.narrativeArcs');
    }
    authoredIds(data['worldSimulation'], '$path.worldSimulation', {
      'timedEvents': 64,
      'tasks': 32,
    });
    authoredIds(data['rpg'], '$path.rpg', {
      'resources': 16,
      'skills': 32,
      'items': 32,
      'checks': 64,
    });
  }

  /// Existing subsystem parsers own their fields and mechanics. Apply the
  /// publication identity rule to their defining IDs as well, so whitespace
  /// or invisible controls cannot create an ambiguous authored reference.
  void authoredIds(Object? value, String path, Map<String, int> collections) {
    if (value == null) return;
    final data = object(value, path);
    if (data == null) return;
    for (final entry in collections.entries) {
      final raw = data[entry.key];
      if (raw == null) continue;
      final values = list(raw, child(path, entry.key), entry.value);
      if (values == null) continue;
      for (var i = 0; i < values.length; i++) {
        final target = '${child(path, entry.key)}[$i]';
        final item = object(values[i], target);
        if (item != null) id(item['id'], '$target.id');
      }
    }
  }

  void forks(Object? value, String path) {
    final values = list(value, path, 32);
    if (values == null) return;
    for (var i = 0; i < values.length; i++) {
      final target = '$path[$i]';
      final fork = object(values[i], target);
      if (fork == null) continue;
      fields(fork, target, {
        'id',
        'label',
        'leadsTo',
        'leads_to',
        'openingScene',
        'opening_scene',
        'triggers',
      });
      if (fork.containsKey('id')) id(fork['id'], '$target.id');
      for (final key in [
        'label',
        'leadsTo',
        'leads_to',
        'openingScene',
        'opening_scene',
      ]) {
        if (fork.containsKey(key)) {
          text(fork[key], child(target, key), nullable: true);
        }
      }
      if (!fork.containsKey('triggers')) continue;
      final triggers = list(fork['triggers'], '$target.triggers', 8);
      if (triggers == null) continue;
      for (var j = 0; j < triggers.length; j++) {
        final point = '$target.triggers[$j]';
        final trigger = object(triggers[j], point);
        if (trigger == null) continue;
        fields(trigger, point, {'type', 'npc', 'key', 'op', 'value'});
        for (final key in ['type', 'npc', 'key', 'op']) {
          if (trigger.containsKey(key)) {
            text(trigger[key], child(point, key), nullable: true);
          }
        }
        if (trigger['value'] is List || trigger['value'] is Map) {
          issue(
            '$point.value',
            'type',
            'A legacy trigger value must be a JSON scalar.',
          );
        }
      }
    }
  }

  void conditions(Object? value, String path) {
    if (value == null) return;
    final values = list(value, path, 8);
    if (values == null) return;
    for (var i = 0; i < values.length; i++) {
      final target = '$path[$i]';
      final condition = object(values[i], target);
      if (condition == null) continue;
      fields(
        condition,
        target,
        {'kind', 'key', 'value', 'minute'},
        required: {'kind', 'key'},
      );
      choice(
        condition['kind'],
        '$target.kind',
        ArcConditionKind.values.map((v) => v.name),
      );
      text(condition['key'], '$target.key', max: 512, nonempty: true);
      if (condition['value'] != null) {
        text(condition['value'], '$target.value', max: 2000);
      }
      if (condition['minute'] != null) {
        number(condition['minute'], '$target.minute');
      }
    }
  }

  void arcs(Object? value, String path) {
    final values = list(value, path, 32);
    if (values == null) return;
    for (var i = 0; i < values.length; i++) {
      final target = '$path[$i]';
      final arc = object(values[i], target);
      if (arc == null) continue;
      fields(
        arc,
        target,
        {
          'id',
          'kind',
          'priority',
          'publicTitle',
          'publicResolution',
          'publicFailure',
          'activateWhen',
          'failWhen',
          'outcomeRevealWhen',
          'steps',
        },
        required: {'id', 'steps'},
      );
      id(arc['id'], '$target.id');
      if (arc.containsKey('kind')) {
        choice(arc['kind'], '$target.kind', ArcKind.values.map((v) => v.name));
      }
      if (arc.containsKey('priority')) {
        number(arc['priority'], '$target.priority', max: 100);
      }
      for (final key in ['publicTitle', 'publicResolution', 'publicFailure']) {
        if (arc.containsKey(key)) {
          text(
            arc[key],
            child(target, key),
            max: key == 'publicTitle' ? 160 : 400,
            nullable: true,
          );
        }
      }
      for (final key in ['activateWhen', 'failWhen', 'outcomeRevealWhen']) {
        conditions(arc[key], child(target, key));
      }
      final steps = list(arc['steps'], '$target.steps', 12, min: 1);
      if (steps == null) continue;
      for (var j = 0; j < steps.length; j++) {
        final point = '$target.steps[$j]';
        final step = object(steps[j], point);
        if (step == null) continue;
        fields(
          step,
          point,
          {'id', 'publicHint', 'completeWhen', 'revealWhen'},
          required: {'id', 'completeWhen'},
        );
        id(step['id'], '$point.id');
        if (step.containsKey('publicHint')) {
          text(
            step['publicHint'],
            '$point.publicHint',
            max: 600,
            nullable: true,
          );
        }
        conditions(step['completeWhen'], '$point.completeWhen');
        conditions(step['revealWhen'], '$point.revealWhen');
      }
    }
  }
}
