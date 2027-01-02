import 'dart:convert';

import '../domain/player_action.dart';
import '../domain/scenario_definition.dart';
import '../domain/world_state.dart';
import 'timeline_repository.dart';

enum NarrationRejection { playerSpeech, absentSpeaker, repeatedScene, metadata }

/// No generated prose, user guidance or provider payload in the exception.
final class NarrationRejected implements Exception {
  const NarrationRejected(this.reason);
  final NarrationRejection reason;
  @override
  String toString() => 'Narration rejected: $reason';
}

/// Conservative structural checks, not a semantic oracle. Never automatically
/// retry a rejected response or commit its memory/state.
final class NarrationValidator {
  const NarrationValidator();

  String _normalized(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  void validate({
    required ScenarioDefinition scenario,
    required WorldState before,
    required WorldState after,
    required PlayerAction action,
    required String narration,
    required List<TurnCommit> history,
  }) {
    final text = narration.trim();
    if (text.contains('[[SCENE_MOVE:') ||
        RegExp(r'^\x60{3}(?:json|yaml|xml)\b', caseSensitive: false).hasMatch(text) ||
        RegExp(r'^(?:\[OOC\]|OOC\s*:)', caseSensitive: false).hasMatch(text)) {
      throw const NarrationRejected(NarrationRejection.metadata);
    }
    if (text.startsWith('{') || text.startsWith('[')) {
      Object? data;
      try {
        data = jsonDecode(text);
      } on FormatException {
        // Fiction may start with punctuation; only reject actual envelopes.
      }
      if (data is Map || data is List) {
        throw const NarrationRejected(NarrationRejection.metadata);
      }
    }
    final actors = <String, List<ScenarioEntity>>{};
    for (final actor in scenario.actors) {
      (actors[_normalized(actor.name)] ??= []).add(actor);
    }
    final playerNames = {_normalized(before.playerName), 'player', 'you'};
    final origin = before.actorLocations['player'];
    final destination = after.actorLocations['player'];
    for (final line in text.split('\n')) {
      final colon = line.indexOf(':');
      if (colon < 1 || colon > 100) continue;
      final speaker = _normalized(line.substring(0, colon)
          .replaceAll('*', '').replaceAll('_', ''));
      final content = line.substring(colon + 1)
          .replaceFirst(RegExp(r'^\s*\*+\s*'), '').trim();
      if (content.isEmpty) continue;
      final matching = actors[speaker] ?? const <ScenarioEntity>[];
      if (playerNames.contains(speaker) && matching.isEmpty) {
        throw const NarrationRejected(NarrationRejection.playerSpeech);
      }
      if (before.mode == ExperienceMode.character || matching.length != 1 ||
          origin == null || destination == null) {
        continue;
      }
      final id = matching.single.id;
      final was = before.actorLocations[id];
      final now = after.actorLocations[id];
      // Unknown presence is not absence. During travel allow both endpoints.
      if (was != null && now != null &&
          was != origin && was != destination &&
          now != origin && now != destination &&
          (content.startsWith('"') || content.startsWith('“'))) {
        throw const NarrationRejected(NarrationRejection.absentSpeaker);
      }
    }
    final previous = history.where((turn) => turn.playerAction?.arcChoice == null).lastOrNull;
    if (previous != null && text.runes.length >= 180 &&
        _normalized(previous.action) != _normalized(action.text) &&
        _normalized(previous.narration) == _normalized(text)) {
      throw const NarrationRejected(NarrationRejection.repeatedScene);
    }
  }
}
