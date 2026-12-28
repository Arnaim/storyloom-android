import '../domain/narrative_director.dart';
import '../domain/player_action.dart';
import '../domain/scenario_definition.dart';
import '../domain/world_event.dart';
import '../domain/world_simulation.dart';
import '../domain/world_state.dart';
import 'character_engine.dart';
import 'relationship_engine.dart';
import 'turn_context.dart';

/// The deterministic, pre-narration portion of an accepted turn. Both the
/// orchestrator and commit validator use this plan, so an omitted or changed
/// simulation effect cannot be hidden behind a plausible final snapshot.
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
  });

  final CharacterEngine characters;
  final RelationshipEngine relationships;
  final WorldSimulation simulation;
  final NarrativeDirector director;

  LocalTurnPlan plan({
    required ScenarioDefinition scenario,
    required WorldState before,
    required PlayerAction action,
    required int revision,
    required String requestId,
  }) {
    if (revision < 1) throw const FormatException('Invalid local turn revision');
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
      apply(planAction(current, action, revision - 1));
      apply(characters.planCommand(scenario, current, action: action,
        revision: revision, requestId: requestId));
      apply(relationships.planCommand(scenario, current, action: action,
        revision: revision, requestId: requestId));
      apply(simulation.plan(scenario: scenario, before: before, planned: current,
        action: action, revision: revision, requestId: requestId));
    }

    apply([WorldEvent.setNarrative(director.advance(scenario: scenario,
      before: before, planned: current, action: action, revision: revision,
      evidenceId: 'turn:$requestId'))]);
    return LocalTurnPlan(events, current);
  }
}
