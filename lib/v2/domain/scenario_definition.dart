import 'json_value.dart';

enum AudienceRating { general, mature }

enum ExperienceMode { character, story, livingWorld }

/// Immutable scenario revision. Original text and artwork are retained in
/// source; explicit entity IDs are separate from mutable presentation labels.
final class ScenarioEntity {
  ScenarioEntity({
    required String id,
    required String name,
    required Map<String, Object?> source,
  }) : id = requireText(id, 'entity ID'),
       name = requireText(name, 'entity name'),
       source = jsonObject(source);

  final String id;
  final String name;
  final Map<String, Object?> source;

  Map<String, Object?> toJson() => {
    'id': id, 'name': name, 'source': source,
  };

  factory ScenarioEntity.fromJson(Object? value) {
    final json = jsonObject(value);
    return ScenarioEntity(
      id: requireText(json['id'], 'entity ID'),
      name: requireText(json['name'], 'entity name'),
      source: jsonObject(json['source']),
    );
  }
}

final class ScenarioDefinition {
  ScenarioDefinition({
    required String id,
    required int revision,
    required String title,
    required this.rating,
    required this.rpgEnabled,
    required Iterable<ScenarioEntity> actors,
    required Iterable<ScenarioEntity> locations,
    required Map<String, Object?> source,
  }) : id = requireText(id, 'scenario ID'),
       revision = requireInt(revision, 'scenario revision', min: 1),
       title = requireText(title, 'scenario title'),
       actors = List.unmodifiable(actors),
       locations = List.unmodifiable(locations),
       source = jsonObject(source) {
    final ids = <String>{'player'};
    for (final entity in [...this.actors, ...this.locations]) {
      if (!ids.add(entity.id)) throw FormatException('Duplicate entity: ${entity.id}');
    }
  }

  static const schemaVersion = 1;
  final String id;
  final int revision;
  final String title;
  final AudienceRating rating;
  final bool rpgEnabled;
  final List<ScenarioEntity> actors;
  final List<ScenarioEntity> locations;
  final Map<String, Object?> source;

  Map<String, Object?> toJson() => {
    'schema': schemaVersion,
    'id': id, 'revision': revision, 'title': title,
    'rating': rating.name, 'rpgEnabled': rpgEnabled,
    'actors': actors.map((e) => e.toJson()).toList(),
    'locations': locations.map((e) => e.toJson()).toList(),
    'source': source,
  };

  factory ScenarioDefinition.fromJson(Object? value) {
    final json = jsonObject(value);
    if (json['schema'] != schemaVersion) {
      throw const FormatException('Unsupported scenario schema');
    }
    if (json['rpgEnabled'] is! bool) {
      throw const FormatException('Invalid RPG flag');
    }
    return ScenarioDefinition(
      id: requireText(json['id'], 'scenario ID'),
      revision: requireInt(json['revision'], 'scenario revision', min: 1),
      title: requireText(json['title'], 'scenario title'),
      rating: AudienceRating.values.byName(requireText(json['rating'], 'rating')),
      rpgEnabled: json['rpgEnabled'] as bool,
      actors: requireList(json['actors'], 'actors').map(ScenarioEntity.fromJson),
      locations: requireList(json['locations'], 'locations').map(ScenarioEntity.fromJson),
      source: jsonObject(json['source']),
    );
  }
}
