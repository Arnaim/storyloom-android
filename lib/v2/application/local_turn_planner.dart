import '../domain/experience_policy.dart';
import '../domain/narrative_director.dart';
import '../domain/player_action.dart';
import '../domain/rpg_engine.dart';
import '../domain/rpg_models.dart';
import '../domain/scenario_definition.dart';
import '../domain/simulation_models.dart';
import '../domain/world_event.dart';
import '../domain/world_simulation.dart';
import '../domain/world_state.dart';
import 'character_engine.dart';
import 'relationship_engine.dart';
import 'turn_context.dart';

/// The deterministic, pre-narration portion of an accepted turn. Both the
/// orchestrator and commit validator use this plan, so an omitted or changed
/// world or RPG effect cannot be hidden behind a plausible final snapshot.
final class LocalTurnPlan {
  LocalTurnPlan(Iterable<WorldEvent> events, this.state)
      : events = List.unmodifiable(events);
  final List<WorldEvent> events;
  final WorldState state;
}

final class LocalTurnPlanner {
  const LocalTurnPlanner({
    this.characters = const CharacterEngine(),
    this.relationships = const RelationshipEngine(),
    this.simulation = const WorldSimulation(),
    this.director = const NarrativeDirector(),
    this.rpg = const RpgEngine(),
  });

  final CharacterEngine characters;
  final RelationshipEngine relationships;
  final WorldSimulation simulation;
  final NarrativeDirector director;
  final RpgEngine rpg;

  LocalTurnPlan plan({
    required ScenarioDefinition scenario,
    required WorldState before,
    required PlayerAction action,
    required int revision,
    required String requestId,
    int simulationRulesVersion = legacySimulationRulesVersion,
  }) {
    requireSimulationRulesVersion(simulationRulesVersion);
    if (revision < 1) throw const FormatException('Invalid local turn revision');
    if (before.scenarioId != scenario.id || before.scenarioRevision != scenario.revision ||
        before.rpgEnabled != scenario.rpgEnabled || before.rating != scenario.rating) {
      throw const FormatException('Scenario does not match the local checkpoint');
    }
    final policy = ExperiencePolicy.fromScenario(scenario);
    policy.validateMode(before.mode);
    // Validate opt-in rules even for metadata-only commands. Ordinary old
    // scenarios have no structured mechanics and keep an absent projection.
    RpgDefinition.fromScenario(scenario);
    // Companion eligibility is evaluated at the accepted starting checkpoint,
    // never after moving an actor or inventing an agreement during the turn.
    final companionCommand = action.rpgCommand;
    if (companionCommand != null && companionCommand.usesCompanion) {
      rpg.actionMinutes(scenario, before, companionCommand);
    }
    if (action.isPrivateInput) {
      if (revision == 1) throw const FormatException('Begin the story before private input');
      policy.validateAction(before, action);
      return LocalTurnPlan(const [], before);
    }
    final events = <WorldEvent>[];
    var current = before;
    void apply(Iterable<WorldEvent> next) {
      final batch = next.toList();
      current = reduceWorld(current, batch);
      events.addAll(batch);
    }

    // A storyline preference is metadata, including on old checkpoints.
    // It neither bootstraps characters nor advances a world scheduler.
    if (action.arcChoice == null) {
      apply(characters.bootstrap(scenario, current, revision));
      if (before.narrative == null && current.actorLocations['player'] == null &&
          policy.entryLocationId != null) {
        apply([WorldEvent.moveActor('player', policy.entryLocationId!)]);
      }
      apply(rpg.bootstrap(scenario, current, revision));
      policy.validateAction(current, action);
      if (action.typedTravel) {
        String normalize(String value) => value.trim().toLowerCase()
            .replaceFirst(RegExp(r'^the\s+'), '');
        final named = PlayerAction.roleplayTravelDestination(action.text);
        final destination = scenario.locations
            .where((location) => location.id == action.destinationId).firstOrNull;
        if (named == null || destination == null ||
            normalize(named) != normalize(destination.name)) {
          throw const FormatException('Typed travel does not match the authored destination');
        }
      }
      final command = action.rpgCommand;
      if (command == null) {
        apply(planAction(current, action, revision - 1));
      } else {
        final minutes = rpg.actionMinutes(scenario, current, command);
        apply([WorldEvent.advanceTime(minutes)]);
        apply(rpg.planCommand(scenario, current, command: command,
          revision: revision, requestId: requestId));
      }
      apply(characters.planCommand(scenario, current, action: action,
        revision: revision, requestId: requestId));
      apply(relationships.planCommand(scenario, current, action: action,
        revision: revision, requestId: requestId));
      apply(simulation.plan(scenario: scenario, before: before, planned: current,
        action: action, revision: revision, requestId: requestId,
        simulationRulesVersion: simulationRulesVersion));
    } else {
      policy.validateAction(current, action);
    }

    apply([WorldEvent.setNarrative(director.advance(scenario: scenario,
      before: before, planned: current, action: action, revision: revision,
      evidenceId: 'turn:$requestId'))]);
    return LocalTurnPlan(events, current);
  }
}
