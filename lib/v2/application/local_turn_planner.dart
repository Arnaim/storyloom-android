import '../domain/experience_policy.dart';
import '../domain/narrative_director.dart';
import '../domain/narrative_travel.dart';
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
    bool narrativeArrival = false,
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
    final narrativeFirst = usesNarrativeFirst(action, simulationRulesVersion);
    final adaptive = simulationRulesVersion == adaptiveSimulationRulesVersion;
    if (narrativeArrival && !narrativeFirst) {
      throw const FormatException('Narrative arrival requires narrative-first intent');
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
      final command = action.rpgCommand;
      final travel = NarrativeTravel.candidate(scenario, current, action,
        simulationRulesVersion);
      if (narrativeArrival && travel == null) {
        throw const FormatException('No authorized narrative destination');
      }
      if (narrativeFirst) {
        // Let the immediate interaction lead without unsolicited scheduled events.
        apply([WorldEvent.advanceTime(travel == null ? 1 : 5)]);
      } else if (command == null) {
        apply(planAction(current, action, revision - 1));
      } else {
        final minutes = rpg.actionMinutes(scenario, current, command);
        apply([WorldEvent.advanceTime(minutes)]);
        apply(rpg.planCommand(scenario, current, command: command,
          revision: revision, requestId: requestId));
      }
      apply(characters.planCommand(scenario, current, action: action,
        revision: revision, requestId: requestId, activateGoals: !narrativeFirst || adaptive,
        inferRoleplayTarget: narrativeFirst));
      apply(relationships.planCommand(scenario, current, action: action,
        revision: revision, requestId: requestId, inferRoleplayTarget: narrativeFirst));
      if (narrativeArrival) {
        apply([WorldEvent.moveActor('player', travel!.destination.id)]);
      }
      if (!narrativeFirst || (adaptive && travel == null)) {
        apply(simulation.plan(scenario: scenario, before: before, planned: current,
          action: action, revision: revision, requestId: requestId,
          simulationRulesVersion: simulationRulesVersion));
      }
    } else {
      policy.validateAction(current, action);
    }

    apply([WorldEvent.setNarrative(director.advance(scenario: scenario,
      before: before, planned: current, action: action, revision: revision,
      evidenceId: 'turn:$requestId'))]);
    return LocalTurnPlan(events, current);
  }
}
