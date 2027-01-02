import 'experience_policy.dart';
import 'player_action.dart';
import 'roleplay_input.dart';
import 'scenario_definition.dart';
import 'simulation_models.dart';
import 'world_state.dart';

bool usesNarrativeFirst(PlayerAction action, int version) =>
    (version == narrativeSimulationRulesVersion || version == adaptiveSimulationRulesVersion) && action.isRoleplay;

/// Only an unambiguous authored movement authorizes relocation. A model
/// may confirm the attempt or describe an obstacle, not choose a destination.
final class NarrativeTravel {
  const NarrativeTravel._(this.destination);
  final ScenarioEntity destination;

  static NarrativeTravel? candidate(ScenarioDefinition scenario,
      WorldState state, PlayerAction action, int version) {
    if (!usesNarrativeFirst(action, version) ||
        state.mode == ExperienceMode.character || action.hasSpeech) {
      return null;
    }
    final parts = parseRoleplay(action.text);
    if (parts.length != 1 || parts.single.channel != RoleplayChannel.narrated) {
      return null;
    }
    final match = RegExp(
      r'^I\s+(?:(?:walk|go|run|head|travel|move|return)\s+(?:to|into)|enter)\s+(.+?)[.!]?$',
      caseSensitive: false,
    ).firstMatch(parts.single.text.trim());
    if (match == null) return null;
    final requested = match.group(1)!.trim().toLowerCase();
    String withoutArticle(String value) => value.startsWith('the ')
        ? value.substring(4).trim() : value;
    final matches = scenario.locations.where((location) =>
        withoutArticle(location.name.trim().toLowerCase()) ==
        withoutArticle(requested)).toList();
    if (matches.length != 1 ||
        matches.single.id == state.actorLocations['player']) {
      return null;
    }
    final destination = matches.single;
    try {
      ExperiencePolicy.fromScenario(scenario)
          .validateAction(state, PlayerAction.move(destination.id));
    } on FormatException {
      return null;
    }
    return NarrativeTravel._(destination);
  }

  static const arrivedMarker = '[[SCENE_MOVE:ARRIVED]]';
  static const stayedMarker = '[[SCENE_MOVE:STAY]]';

  /// Bounded proposal, not proof of prose-level coherence.
  static ({String narration, bool arrived}) decode(String response) {
    final value = response.trim();
    final lastBreak = value.lastIndexOf('\n');
    if (lastBreak < 0) throw const FormatException('Missing travel outcome');
    final marker = value.substring(lastBreak + 1).trim();
    final narration = value.substring(0, lastBreak).trim();
    if (narration.isEmpty || narration.contains('[[SCENE_MOVE:') ||
        (marker != arrivedMarker && marker != stayedMarker)) {
      throw const FormatException('Invalid travel outcome');
    }
    return (narration: narration, arrived: marker == arrivedMarker);
  }
}
