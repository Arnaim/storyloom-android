import '../domain/experience_policy.dart';
import '../domain/scenario_assets.dart';
import '../domain/scenario_definition.dart';
import '../domain/scenario_draft.dart';

/// Catalog provenance is local bookkeeping, never a claim accepted from an
/// imported package. Only the frozen bundled catalog can install built-ins.
enum ScenarioOrigin { builtIn, authored, imported }

/// Explicit presentation metadata, not an authoring document or a world
/// snapshot. NPC secrets, arc conditions and RPG outcomes stay out of cards.
final class ScenarioSummary {
  ScenarioSummary({
    required this.id,
    required this.revision,
    required this.title,
    required this.description,
    required this.genre,
    required Iterable<String> tags,
    required this.rating,
    required this.rpgEnabled,
    required this.rpgConfigured,
    required this.origin,
    required Iterable<ExperienceMode> allowedModes,
    required this.actorCount,
    required this.locationCount,
    this.coverArt,
  }) : tags = List.unmodifiable(tags),
       allowedModes = Set.unmodifiable(allowedModes);

  factory ScenarioSummary.fromDefinition(
    ScenarioDefinition definition,
    ScenarioOrigin origin,
  ) {
    String label(Object? value, int limit) {
      if (value is! String) return '';
      return value.length <= limit ? value : value.substring(0, limit);
    }

    final rawTags = definition.source['tags'];
    return ScenarioSummary(
      id: definition.id,
      revision: definition.revision,
      title: definition.title,
      description: label(definition.source['description'], 600),
      genre: label(definition.source['genre'], 120),
      tags: rawTags is List
          ? rawTags.whereType<String>().take(12).map((tag) => label(tag, 80))
          : const [],
      rating: definition.rating,
      rpgEnabled: definition.rpgEnabled,
      rpgConfigured: definition.rpgEnabled && definition.source['rpg'] != null,
      origin: origin,
      allowedModes: ExperiencePolicy.fromScenario(definition).allowedModes,
      actorCount: definition.actors.length,
      locationCount: definition.locations.length,
      coverArt: definition.source['cover_art'] is String
          ? definition.source['cover_art'] as String
          : null,
    );
  }

  final String id, title, description, genre;
  final int revision, actorCount, locationCount;
  final List<String> tags;
  final AudienceRating rating;
  final bool rpgEnabled, rpgConfigured;
  final ScenarioOrigin origin;
  final Set<ExperienceMode> allowedModes;
  final String? coverArt;
  bool get requiresAdultOptIn => rating == AudienceRating.mature;
}

final class ScenarioPublication {
  const ScenarioPublication({
    required this.definition,
    required this.alreadyStored,
  });
  final ScenarioDefinition definition;
  final bool alreadyStored;
}

final class ScenarioContentConflict implements Exception {
  const ScenarioContentConflict(this.scenarioId, this.revision);
  final String scenarioId;
  final int revision;
  @override
  String toString() =>
      'Scenario revision already exists with different content';
}

final class ScenarioRevisionConflict implements Exception {
  const ScenarioRevisionConflict(this.expected, this.actual);
  final int expected, actual;
  @override
  String toString() =>
      'Scenario revision conflict: expected $expected, actual $actual';
}

final class DraftVersionConflict implements Exception {
  const DraftVersionConflict(this.expected, this.actual);
  final int expected, actual;
  @override
  String toString() =>
      'Draft version conflict: expected $expected, actual $actual';
}

/// Immutable scenario revisions share the timeline repository's definition
/// table. Publishing never updates a scenario row already used by a timeline.
abstract interface class ScenarioCatalog {
  Future<List<ScenarioSummary>> listScenarios();
  Future<ScenarioDefinition> getScenario(String id, {int? revision});
  Future<List<int>> listScenarioRevisions(String id);
  Future<List<ScenarioAsset>> assetsForScenario(String id, int revision);

  /// Authored revisions are consecutive; imported revisions may start above
  /// one or skip unavailable history. An identical stored revision is an
  /// idempotent result, while conflicting content can never replace it.
  Future<ScenarioPublication> publishScenario({
    required ScenarioDefinition definition,
    required int expectedLatestRevision,
    ScenarioOrigin origin = ScenarioOrigin.authored,
    List<ScenarioAsset> assets = const [],
  });
}

/// Drafts have an independent edit version. Publication validates and stores
/// the draft in the same transaction as its immutable catalog revision.
abstract interface class ScenarioDraftStore {
  Future<ScenarioDraft> saveDraft(
    ScenarioDraft draft, {
    required int expectedVersion,
    List<ScenarioAsset>? assets,
  });
  Future<ScenarioDraft> getDraft(String id);
  Future<List<ScenarioDraft>> listDrafts({bool includePublished = false});
  Future<List<ScenarioAsset>> assetsForDraft(String id);
  Future<void> deleteDraft(String id, {required int expectedVersion});

  /// Retains a read-only publication receipt on the draft for safe retries.
  Future<ScenarioPublication> publishDraft(
    String id, {
    required int expectedVersion,
  });
}
