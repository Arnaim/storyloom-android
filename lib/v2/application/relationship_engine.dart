import '../domain/experience_policy.dart';
import '../domain/json_value.dart';
import '../domain/memory_index.dart';
import '../domain/narrative_travel.dart';
import '../domain/player_action.dart';
import '../domain/scenario_definition.dart';
import '../domain/social_models.dart';
import '../domain/social_policy.dart';
import '../domain/social_rules.dart';
import '../domain/world_event.dart';
import '../domain/world_records.dart';
import '../domain/world_state.dart';
import 'character_engine.dart';
import 'memory_engine.dart';
import 'turn_journal.dart';

/// Sparse directional graph, valid for any pair of actors in any scenario.
/// The event ledger is the source of truth; no independent mutable counters.
final class RelationshipEngine {
  const RelationshipEngine({this.characters = const CharacterEngine()});
  final CharacterEngine characters;

  RelationshipState? edge(WorldState state, String from, String to) =>
      state.relationships[canonicalJson([from, to])];

  /// Explicit trusted application command. Do not expose this to raw LLM
  /// output. The reducer enforces channel/chronology; SQLite verifies policy.
  WorldEvent interaction(ScenarioDefinition scenario, WorldState state, {
    required String from, required String to, required SocialSignal signal,
    required int revision, required String evidenceId,
  }) {
    final event = WorldEvent.socialInteraction(SocialInteraction(
      from: from, to: to, signal: signal, revision: revision, evidenceId: evidenceId,
      policy: SocialPolicyResolver(scenario).forPair(from, to),
    ));
    reduceWorld(state, [event]);
    return event;
  }

  /// Neutral free-form speech does not infer emotions, consent or intentions.
  /// Explicit gestures affect the recipient's perspective. Romantic stance
  /// is always the holder's own choice, never an automatic reciprocal update.
  List<WorldEvent> planTurn(ScenarioDefinition scenario, WorldState state, TurnIntent intent) =>
      planCommand(scenario, state, action: intent.action,
        revision: intent.baseRevision + 1, requestId: intent.requestId,
         inferRoleplayTarget: usesNarrativeFirst(intent.action, intent.simulationRulesVersion));

  List<WorldEvent> planCommand(ScenarioDefinition scenario, WorldState state, {
    required PlayerAction action, required int revision, required String requestId,
    bool inferRoleplayTarget = false,
  }) {
    final policy = ExperiencePolicy.fromScenario(scenario);
    final target = characters.dialogueTarget(state, action,
      focusActorId: policy.focusedActorId(state, action), scenario: scenario,
      inferRoleplayTarget: inferRoleplayTarget);
    if (target == null) return const [];
    final evidence = 'turn:$requestId';
    final gesture = action.socialGesture;
    final ownSignal = switch (gesture) {
      SocialGesture.expressInterest => SocialSignal.expressInterest,
      SocialGesture.declineInterest => SocialSignal.declineInterest,
      SocialGesture.reopenInterest => SocialSignal.reopenInterest,
      _ => SocialSignal.conversation,
    };
    final recipientSignal = switch (gesture) {
      SocialGesture.thank => SocialSignal.gratitude,
      SocialGesture.apologize => SocialSignal.apology,
      SocialGesture.encourage => SocialSignal.encouragement,
      SocialGesture.insult => SocialSignal.insult,
      _ => SocialSignal.conversation,
    };
    final events = <WorldEvent>[
      interaction(scenario, state, from: 'player', to: target, signal: ownSignal,
        revision: revision, evidenceId: evidence),
      interaction(scenario, state, from: target, to: 'player', signal: recipientSignal,
        revision: revision, evidenceId: evidence),
    ];
    if (recipientSignal != SocialSignal.conversation) {
      events.add(WorldEvent.recordMemory(MemoryRecord(
        id: 'social-gesture:$requestId:$target', ownerId: target,
        kind: MemoryKind.relationship, text: 'The player said: ${action.text}',
        importance: recipientSignal == SocialSignal.insult ? 85 : 65,
        evidenceId: evidence, revision: revision, origin: MemoryOrigin.playerAction,
        entityIds: ['player'],
      )));
    }
    reduceWorld(state, events);
    return List.unmodifiable(events);
  }

  /// Only explicitly co-located NPCs may be proposed by the optional
  /// narration-observation pass. Reader-visible text is not a remote channel.
  List<ScenarioEntity> observableActors(ScenarioDefinition scenario, WorldState state) {
    // Focused conversation does not invite the optional extraction pass to
    // manufacture an independent NPC-to-NPC scene.
    if (state.mode == ExperienceMode.character) return const [];
    final place = state.actorLocations['player'];
    if (place == null) return const [];
    final actors = scenario.actors.where((a) => state.actorLocations[a.id] == place).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return List.unmodifiable(actors.take(12));
  }

  static const extractable = <SocialSignal>{
    SocialSignal.gratitude, SocialSignal.apology, SocialSignal.encouragement,
    SocialSignal.insult, SocialSignal.help, SocialSignal.sharedSuccess,
    SocialSignal.competition,
  };

  /// The model may propose a narrow, witnessed NPC-to-NPC encounter, not
  /// arbitrary deltas, private feelings, romance or the player's intentions.
  /// Exact quote + both actor names + co-location + allowlist are necessary
  /// mechanical checks, not a claim of semantic truth.
  List<WorldEvent> validateProposals({
    required ScenarioDefinition scenario, required WorldState state,
    required TurnIntent intent, required String narration, required Object? raw,
  }) {
    if (raw == null) return const [];
    final rows = requireList(raw, 'social events');
    if (rows.length > 2) throw const FormatException('Too many social proposals');
    final visible = {for (final a in observableActors(scenario, state)) a.id: a};
    final revision = intent.baseRevision + 1;
    final evidence = 'turn:${intent.requestId}';
    final events = <WorldEvent>[];
    final directions = <String>{};
    var current = state;
    for (final rawRow in rows) {
      final row = jsonObject(rawRow);
      if (row.length != 4 || !row.keys.toSet().containsAll(['from', 'to', 'signal', 'quote'])) {
        throw const FormatException('Invalid social proposal fields');
      }
      final from = requireText(row['from'], 'from');
      final to = requireText(row['to'], 'to');
      final signalName = requireText(row['signal'], 'signal');
      final signal = SocialSignal.values.where((s) => s.name == signalName).firstOrNull;
      final quote = requireText(row['quote'], 'quote');
      final key = canonicalJson([from, to]);
      final mentions = mentionedMemoryEntities(scenario, quote);
      if (!visible.containsKey(from) || !visible.containsKey(to) || from == to ||
          visible[from]?.name.toLowerCase() == visible[to]?.name.toLowerCase() ||
          signal == null || !extractable.contains(signal) || quote.length > 240 ||
          !narration.contains(quote) || !mentions.contains(from) || !mentions.contains(to) ||
          !directions.add(key)) {
        throw const FormatException('Invalid witnessed social evidence');
      }
      // A locally simulated encounter already owns this directional update.
      // Validate the proposal first, then avoid counting the same turn twice.
      // Invalid signals, private actors and fabricated quotes still fail.
      if (edge(current, from, to)?.social?.lastRevision == revision) continue;
      // Repeated exact narration cannot repeatedly award an experience.
      final repeated = current.memories.values.any((m) => m.ownerId == from &&
          m.kind == MemoryKind.relationship && m.origin == MemoryOrigin.observation &&
          m.entityIds.contains(to) && normalizedClaim(m.text) == normalizedClaim(quote));
      if (repeated) continue;
      final event = interaction(scenario, current, from: from, to: to, signal: signal,
        revision: revision, evidenceId: evidence);
      final memory = WorldEvent.recordMemory(MemoryRecord(
        id: 'social-witness:${intent.requestId}:${events.length}', ownerId: from,
        kind: MemoryKind.relationship, text: quote, importance: 75,
        evidenceId: evidence, revision: revision, origin: MemoryOrigin.observation,
        entityIds: [to],
      ));
      events.addAll([event, memory]);
      current = reduceWorld(current, [event, memory]);
    }
    return List.unmodifiable(events);
  }

  /// Actor-oriented debug/inspection API. The UI may render this only on
  /// explicit request; ordinary narration gets qualitative hints instead.
  List<RelationshipState> outgoing(WorldState state, String actorId) {
    if (!state.hasActor(actorId)) throw const FormatException('Unknown social actor');
    final rows = state.relationships.values.where((r) => r.from == actorId).toList()
      ..sort((a, b) => a.to.compareTo(b.to));
    return List.unmodifiable(rows);
  }

  /// Bounded, qualitative behavior cues derived from an existing edge.
  /// These are direction for portraying a response, not facts about motives
  /// or permission to invent a past interaction.
  List<String> _responseCues(RelationshipState relationship) {
    int value(String key) =>
        relationship.dimensions[key] ?? socialDefaults[key] ?? 0;
    final cues = <String>[];
    if (value('fear') >= 25) {
      cues.add('Favor cautious replies and personal space.');
    } else if (value('resentment') >= 20 || value('trust') < 25) {
      cues.add('Allow reserve or disagreement; avoid instant reconciliation.');
    } else if (value('trust') >= 55 && value('affection') >= 35) {
      cues.add('Allow earned warmth while retaining independent priorities.');
    } else if (value('respect') >= 35) {
      cues.add('Take the other perspective seriously without automatic agreement.');
    } else if (value('familiarity') >= 10) {
      cues.add('Use familiar conversational manners without assuming intimacy.');
    }
    if (value('rivalry') >= 15) {
      cues.add('Allow competitive exchanges without inventing hostility.');
    } else if (value('jealousy') >= 15) {
      cues.add('Allow restrained tension without possessiveness or pressure.');
    }
    return List.unmodifiable(cues);
  }

  /// Only selected, confirmed scene participants receive NPC-to-NPC hints.
  /// Do not expose hidden feelings, numeric scores or remote relationships.
  Map<String, Object?> portrayal(WorldState state, String actorId,
      {required Set<String> visibleActorIds, String? dialogueTarget}) {
    final place = state.actorLocations['player'];
    final present = actorId == dialogueTarget ||
        place != null && state.actorLocations[actorId] == place;
    if (!present) return const {};
    final playerEdge = edge(state, actorId, 'player');
    final reverse = edge(state, 'player', actorId);
    final toward = <({String id, bool boundary, int revision, Map<String, Object?> row})>[];
    for (final other in visibleActorIds) {
      if (other == actorId || other == 'player' || place == null ||
          state.actorLocations[other] != place) {
        continue;
      }
      final relationship = edge(state, actorId, other);
      final counterpart = edge(state, other, actorId);
      final boundary = relationship?.social?.stance == RomanticStance.declined ||
          counterpart?.social?.stance == RomanticStance.declined;
      // A decline is meaningful even if only the other direction exists.
      if (relationship == null && !boundary) continue;
      final cues = relationship == null ? const <String>[] : _responseCues(relationship);
      toward.add((
        id: other,
        boundary: boundary,
        revision: relationship?.social?.lastRevision ??
            counterpart?.social?.lastRevision ?? 0,
        row: <String, Object?>{
          'actorId': other,
          if (relationship != null) 'tone': relationshipTone(relationship),
          if (cues.isNotEmpty) 'responseCues': cues,
          if (boundary) 'romanticBoundary': 'Respect declined interest.',
          if (mutualInterest(relationship, counterpart))
            'mutualInterest': 'Independent interest, not implied consent.',
        },
      ));
    }
    // Keep boundaries ahead of routine greetings in the small scene budget.
    toward.sort((a, b) {
      if (a.boundary != b.boundary) return a.boundary ? -1 : 1;
      final recent = b.revision.compareTo(a.revision);
      return recent != 0 ? recent : a.id.compareTo(b.id);
    });
    final playerCues = playerEdge == null ? const <String>[] : _responseCues(playerEdge);
    return {
      if (playerEdge != null) 'towardPlayer': relationshipTone(playerEdge),
      if (playerCues.isNotEmpty) 'playerResponseCues': playerCues,
      if (playerEdge?.social?.stance == RomanticStance.declined ||
          reverse?.social?.stance == RomanticStance.declined)
        'romanticBoundary': 'Respect the declined interest. Do not pursue or pressure.',
      if (mutualInterest(playerEdge, reverse))
        'mutualInterest': 'Both independently expressed interest; no implied consent or commitment.',
      if (toward.isNotEmpty) 'towardNearbyActors': toward.take(3).map((entry) => entry.row).toList(),
    };
  }
}
