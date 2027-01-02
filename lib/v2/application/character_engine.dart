import '../domain/character_profile.dart';
import '../domain/character_state.dart';
import '../domain/experience_policy.dart';
import '../domain/json_value.dart';
import '../domain/memory_index.dart';
import '../domain/narrative_travel.dart';
import '../domain/player_action.dart';
import '../domain/roleplay_input.dart';
import '../domain/scenario_definition.dart';
import '../domain/simulation_models.dart';
import '../domain/world_event.dart';
import '../domain/world_records.dart';
import '../domain/world_state.dart';
import 'memory_engine.dart';
import 'turn_journal.dart';

/// A local decision candidate, not proof that an action happened.
/// The world scheduler selects and executes bounded autonomous activities.
final class CharacterInitiative {
  const CharacterInitiative({required this.actorId, required this.goal,
    required this.activity, required this.score});
  final String actorId;
  final CharacterGoal goal;
  final CharacterActivity activity;
  final int score;
}

/// The owner-only internal view. Never serialize this object wholesale into
/// a narrator request, UI, or another actor's view.
final class ActorPerspective {
  ActorPerspective({required this.profile, required this.state,
    required Iterable<KnowledgeRecord> beliefs, required Iterable<MemoryHit> memories})
      : beliefs = List.unmodifiable(beliefs), memories = List.unmodifiable(memories);
  final CharacterProfile profile;
  final CharacterState state;
  final List<KnowledgeRecord> beliefs;
  final List<MemoryHit> memories;
}

final class CharacterEngine {
  const CharacterEngine();

  /// Lazy, event-sourced initialization makes pre-M5 checkpoints compatible.
  /// Only authored locations/knowledge/goals are seeded; unknown stays unknown.
  List<WorldEvent> bootstrap(ScenarioDefinition scenario, WorldState before, int revision) {
    final events = <WorldEvent>[];
    for (final profile in scenarioCharacters(scenario)) {
      if (before.characters.containsKey(profile.id)) continue;
      if (!before.hasActor(profile.id)) {
        throw const FormatException('Scenario actor missing from timeline');
      }
      final evidence = 'scenario:${scenario.id}:${scenario.revision}:${profile.id}';
      events.add(WorldEvent.initializeCharacter(CharacterState.initial(
        profile, revision, before.minute, evidence)));
      final location = profile.initialLocationId;
      if (location != null && before.actorLocations[profile.id] == null) {
        events.add(WorldEvent.moveActor(profile.id, location));
      }
      for (final (label, claims, secret) in [
        ('knowledge', profile.knowledge, false),
        ('secret', profile.secrets, true),
      ]) {
        for (var i = 0; i < claims.length; i++) {
          final id = '$evidence:$label:$i';
          if (before.knowledge.containsKey(id)) {
            throw const FormatException('Duplicate authored knowledge ID');
          }
          events.add(WorldEvent.recordKnowledge(KnowledgeRecord(
            id: id, holderId: profile.id, claim: claims[i], source: evidence,
            confidence: 90, origin: KnowledgeOrigin.authored, isSecret: secret,
          )));
        }
      }
    }
    reduceWorld(before, events);
    return List.unmodifiable(events);
  }

  bool canConverse(WorldState state, String first, String second) {
    if (first == second || !state.hasActor(first) || !state.hasActor(second)) return false;
    final a = state.actorLocations[first];
    final b = state.actorLocations[second];
    return a != null && a == b ||
        state.mode == ExperienceMode.character && state.actorLocations.length == 2 &&
            a == null && b == null;
  }

  String? dialogueTarget(WorldState state, PlayerAction action, {
    String? focusActorId, ScenarioDefinition? scenario,
    bool inferRoleplayTarget = false,
  }) {
    if (!action.hasSpeech) return null;
    final explicit = action.targetActorId;
    if (explicit != null) {
      if (!state.characters.containsKey(explicit) || !canConverse(state, 'player', explicit)) {
        throw const FormatException('Dialogue target is not reachable');
      }
      return explicit;
    }
    if (state.mode == ExperienceMode.character && focusActorId != null &&
        state.characters.containsKey(focusActorId) && canConverse(state, 'player', focusActorId)) {
      return focusActorId;
    }
    if (state.mode == ExperienceMode.character && state.characters.length == 1) {
      final actor = state.characters.keys.single;
      if (canConverse(state, 'player', actor)) return actor;
    }
    if (!inferRoleplayTarget || !action.isRoleplay || scenario == null ||
        state.mode == ExperienceMode.character) {
      return null;
    }
    if (parseRoleplay(action.text).where((part) =>
        part.channel == RoleplayChannel.speech).length != 1) {
      return null;
    }
    // A vocative is stronger evidence than a mere mention. Match the entire
    // cast first so a remote addressee never falls through to a local actor.
    final speech = action.spokenText.trim().toLowerCase().replaceFirst(
      RegExp(r'^hey\s+'), '');
    final addressed = <String>{};
    for (final actor in scenario.actors) {
      final name = actor.name.trim().toLowerCase();
      for (final alias in {name, name.split(RegExp(r'\s+')).first}) {
        if (!speech.startsWith(alias)) continue;
        final remainder = speech.substring(alias.length).trimLeft();
        if (remainder.isEmpty || ',!:'.contains(remainder[0])) {
          addressed.add(actor.id);
        }
      }
    }
    final local = scenario.actors.where((actor) =>
      state.characters.containsKey(actor.id) &&
      canConverse(state, 'player', actor.id)).map((actor) => actor.id).toSet();
    if (addressed.isNotEmpty) {
      return addressed.length == 1 && local.contains(addressed.single)
          ? addressed.single : null;
    }
    // Never broadcast mixed or ambiguous speech to the whole scene.
    return action.kind == PlayerActionKind.say && local.length == 1
        ? local.single : null;
  }

  List<CharacterInitiative> initiatives(ScenarioDefinition scenario, WorldState state,
      {int limit = 8, bool includeActive = true}) {
    if (limit < 1 || limit > 64) throw const FormatException('Invalid initiative limit');
    final candidates = <CharacterInitiative>[];
    for (final profile in scenarioCharacters(scenario)) {
      final actor = state.characters[profile.id];
      if (actor == null || actor.energy < 15) continue;
      for (final goal in profile.goals) {
        final progress = actor.goals[goal.id];
        if (progress == null || (progress.status != GoalStatus.available &&
            progress.status != GoalStatus.active)) {
          continue;
        }
        if (actor.activeGoalId != null && (!includeActive || actor.activeGoalId != goal.id)) {
          continue;
        }
        candidates.add(CharacterInitiative(actorId: profile.id, goal: goal,
          activity: goal.activity,
          score: goal.priority * 2 + actor.energy ~/ 5 - actor.tension ~/ 5 +
              (progress.status == GoalStatus.active ? 20 : 0)));
      }
    }
    candidates.sort((a, b) {
      final score = b.score.compareTo(a.score);
      if (score != 0) return score;
      final actor = a.actorId.compareTo(b.actorId);
      return actor != 0 ? actor : a.goal.id.compareTo(b.goal.id);
    });
    final unique = <String>{};
    return List.unmodifiable(candidates.where((c) => unique.add(c.actorId)).take(limit));
  }

  /// Plan local character events after the explicit player action. Goal
  /// activation is a commitment to an objective, not fabricated progress.
  /// No background clock, model call, random affection or semantic guess.
  List<WorldEvent> planTurn(ScenarioDefinition scenario, WorldState planned, TurnIntent intent) =>
      planCommand(scenario, planned, action: intent.action,
        revision: intent.baseRevision + 1, requestId: intent.requestId,
        activateGoals: intent.simulationRulesVersion == adaptiveSimulationRulesVersion ||
             !usesNarrativeFirst(intent.action, intent.simulationRulesVersion),
        inferRoleplayTarget: usesNarrativeFirst(intent.action, intent.simulationRulesVersion));

  List<WorldEvent> planCommand(ScenarioDefinition scenario, WorldState planned, {
    required PlayerAction action, required int revision, required String requestId,
    bool activateGoals = true, bool inferRoleplayTarget = false,
  }) {
    final evidence = 'turn:$requestId';
    final events = <WorldEvent>[];
    final policy = ExperiencePolicy.fromScenario(scenario);
    final limits = policy.modeLimits(planned.mode);
    final target = dialogueTarget(planned, action,
      focusActorId: policy.focusedActorId(planned, action), scenario: scenario,
      inferRoleplayTarget: inferRoleplayTarget);
    if (target != null) {
      final root = 'speech:$requestId:player';
      final claim = memoryExcerpt(action.spokenText, 800);
      events.add(WorldEvent.recordKnowledge(KnowledgeRecord(
        id: root, holderId: 'player', claim: claim, source: evidence,
        confidence: 100, origin: KnowledgeOrigin.witnessed,
      )));
      events.add(WorldEvent.shareKnowledge(id: 'speech:$requestId:$target',
        sourceId: root, speakerId: 'player', recipientId: target, evidenceId: evidence));
      events.add(WorldEvent.setCharacterActivity(target, CharacterActivity.converse, revision, evidence));
      events.add(WorldEvent.recordMemory(MemoryRecord(
        id: 'heard:$requestId:$target', kind: MemoryKind.episodic,
        ownerId: target, text: 'The player said: $claim', importance: 65,
        evidenceId: evidence, revision: revision, origin: MemoryOrigin.playerAction,
        entityIds: ['player'],
      )));
    }

    if (activateGoals && action.kind != PlayerActionKind.opening && limits.goalActivations > 0) {
      // The mode bounds new goal activations per accepted turn. Existing active
      // goals are not advanced or penalized for lack of player attention.
      var activated = 0;
      for (final candidate in initiatives(scenario, planned,
          limit: limits.goalActivations, includeActive: false)) {
        if (activated >= limits.goalActivations) break;
        final actor = planned.characters[candidate.actorId]!;
        if (actor.activeGoalId != null) continue;
        final goal = actor.goals[candidate.goal.id]!;
        events.add(WorldEvent.updateCharacterGoal(candidate.actorId, goal.id,
          GoalStatus.active, goal.progress, revision, evidence));
        activated++;
      }
    }
    reduceWorld(planned, events);
    return List.unmodifiable(events);
  }

  /// Evidence-backed command for later simulation/relationship engines.
  WorldEvent signal(WorldState state, String actorId, CharacterSignal signal,
      int revision, String evidence) {
    final event = WorldEvent.characterSignal(actorId, signal, revision, evidence);
    reduceWorld(state, [event]);
    return event;
  }

  WorldEvent updateGoal(WorldState state, String actorId, String goalId, GoalStatus status,
      int progress, int revision, String evidence) {
    final event = WorldEvent.updateCharacterGoal(actorId, goalId, status, progress, revision, evidence);
    reduceWorld(state, [event]);
    return event;
  }

  WorldEvent share(WorldState state, {required String id, required String sourceId,
    required String speakerId, required String recipientId, required String evidenceId,
    bool discloseSecret = false}) {
    final event = WorldEvent.shareKnowledge(id: id, sourceId: sourceId, speakerId: speakerId,
      recipientId: recipientId, evidenceId: evidenceId, discloseSecret: discloseSecret);
    reduceWorld(state, [event]);
    return event;
  }

  ActorPerspective perspective(ScenarioDefinition scenario, WorldState state, String actorId,
      {String query = '', required int revision}) {
    final profile = scenarioCharacters(scenario).where((p) => p.id == actorId).firstOrNull;
    final actor = state.characters[actorId];
    if (profile == null || actor == null) throw const FormatException('Unknown actor perspective');
    final terms = memoryTerms(query);
    final beliefs = state.knowledge.values.where((k) => k.holderId == actorId).toList()
      ..sort((a, b) {
        int score(KnowledgeRecord k) =>
            memoryTerms(k.claim).intersection(terms).length * 100 + k.confidence;
        final cmp = score(b).compareTo(score(a));
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
    final memories = MemoryIndex(state, ownerId: actorId).rank(query: query,
      revision: revision, entities: mentionedMemoryEntities(scenario, query), limit: 12);
    return ActorPerspective(profile: profile, state: actor, beliefs: beliefs, memories: memories);
  }

  /// Compare only the endpoints of a scene the player stayed in. A changed
  /// presence or activity is not evidence of an observed route, exact time,
  /// motive, or any activity at a different location.
  List<Map<String, Object?>> localSceneChanges(WorldState before, WorldState after,
      {int limit = 8}) {
    if (limit < 1 || limit > 16) throw const FormatException('Invalid scene change limit');
    final place = after.actorLocations['player'];
    if (after.mode == ExperienceMode.character || place == null ||
        before.actorLocations['player'] != place) {
      return const [];
    }
    final presence = <Map<String, Object?>>[];
    final activities = <Map<String, Object?>>[];
    final ids = after.actorLocations.keys.where((id) => id != 'player').toList()..sort();
    for (final id in ids) {
      final wasHere = before.actorLocations[id] == place;
      final nowHere = after.actorLocations[id] == place;
      if (wasHere != nowHere) {
        presence.add({'actorId': id, 'presence': nowHere ? 'nowPresent' : 'noLongerPresent'});
      } else if (nowHere) {
        final prior = before.characters[id]?.activity;
        final current = after.characters[id]?.activity;
        if (prior != null && current != null && prior != current) {
          activities.add({'actorId': id, 'activity': current.name});
        }
      }
    }
    return List.unmodifiable([...presence, ...activities].take(limit).map(jsonObject));
  }

  /// Narration is one affordable call, not one call per NPC. Legacy prose is
  /// author direction (not public knowledge); explicit secret/backstory and
  /// private knowledge/memory payloads never enter the ordinary narrator view.
  /// V3 also includes bounded relevant nonsecret lore and evidenced local recollections.
  List<Map<String, Object?>> narratorViews(ScenarioDefinition scenario, WorldState state,
      {required String query, String? targetActorId, String? focusActorId, int limit = 4,
       bool narrativeFirst = false, String currentUtterance = '',
       String? currentEvidenceId}) {
    if (limit < 1 || limit > 16) throw const FormatException('Invalid narrator actor limit');
    final mentioned = mentionedMemoryEntities(scenario, query).toSet();
    final terms = memoryTerms(query);
    final currentTerms = memoryTerms(currentUtterance);
    final currentMentioned = mentionedMemoryEntities(scenario, currentUtterance).toSet();
    final playerLocation = state.actorLocations['player'];
    final profiles = scenarioCharacters(scenario).toList()
      ..sort((a, b) {
        int rank(CharacterProfile p) {
          if (p.id == targetActorId || p.id == focusActorId) return 0;
          final local = playerLocation != null && state.actorLocations[p.id] == playerLocation;
          if (narrativeFirst) {
            if (local) {
              return currentMentioned.contains(p.id) ? 1 : mentioned.contains(p.id) ? 2 : 3;
            }
            return currentMentioned.contains(p.id) ? 4 : mentioned.contains(p.id) ? 5 : 6;
          }
          if (local) return mentioned.contains(p.id) ? 1 : 2;
          return mentioned.contains(p.id) ? 3 : 4;
        }
        final cmp = rank(a).compareTo(rank(b));
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
    final roots = state.knowledge.values.where((k) => k.holderId == 'player')
        .map((k) => knowledgeRoot(k, state.knowledge)).toSet();
    final views = <Map<String, Object?>>[];
    for (final profile in profiles.take(limit)) {
      final actor = state.characters[profile.id];
      final entity = scenario.actors.firstWhere((e) => e.id == profile.id);
      final observable = playerLocation != null && state.actorLocations[profile.id] == playerLocation ||
          profile.id == targetActorId;
      final legacy = entity.source['character'] == null;
      final personality = legacy ? profile.personality : profile.publicPersonality;
      final speech = legacy ? profile.speechStyle : profile.publicSpeechStyle;
      final profession = legacy ? profile.profession : profile.publicProfession;
      final publicGoal = profile.goals.where((g) => g.isPublic && g.id == actor?.activeGoalId)
          .firstOrNull;
      final beliefs = state.knowledge.values.where((k) => k.holderId == profile.id &&
          (!narrativeFirst || observable) && roots.contains(knowledgeRoot(k, state.knowledge))).toList()
        ..sort((a, b) {
          int score(KnowledgeRecord record) =>
              memoryTerms(record.claim).intersection(terms).length * 100 + record.confidence;
          final relevance = score(b).compareTo(score(a));
          return relevance != 0 ? relevance : a.id.compareTo(b.id);
        });
      final availableAgenda = narrativeFirst && observable && publicGoal == null
          ? (profile.goals.where((goal) => goal.isPublic &&
                actor?.goals[goal.id]?.status == GoalStatus.available).toList()
              ..sort((a, b) {
                final priority = b.priority.compareTo(a.priority);
                return priority != 0 ? priority : a.id.compareTo(b.id);
              })).firstOrNull
          : null;
      final relevantLore = narrativeFirst && observable && currentTerms.isNotEmpty
          ? (state.knowledge.values.where((record) =>
                record.holderId == profile.id && record.origin == KnowledgeOrigin.authored &&
                !record.isSecret && memoryTerms(record.claim).intersection(currentTerms).isNotEmpty)
              .toList()..sort((a, b) {
                int relevance(KnowledgeRecord record) =>
                    memoryTerms(record.claim).intersection(currentTerms).length;
                final order = relevance(b).compareTo(relevance(a));
                return order != 0 ? order : a.id.compareTo(b.id);
              })).take(2)
          : const <KnowledgeRecord>[];
      final heard = <String, Set<String>>{};
      if (narrativeFirst && observable) {
        for (final belief in beliefs) {
          if (belief.origin == KnowledgeOrigin.reported && belief.speakerId == 'player' &&
              belief.source != currentEvidenceId && !belief.isSecret) {
            (heard[belief.source] ??= {}).add('The player said: ${belief.claim}');
          }
        }
      }
      final recollections = narrativeFirst && observable
          ? (state.memories.values.where((record) => record.ownerId == profile.id &&
                record.isActive && record.evidenceId != currentEvidenceId &&
                (record.id.startsWith('heard:') &&
                    record.origin == MemoryOrigin.playerAction &&
                    (heard[record.evidenceId]?.contains(record.text) ?? false) ||
                 record.id.startsWith('social-witness:') &&
                    record.origin == MemoryOrigin.observation &&
                    record.kind == MemoryKind.relationship))
              .toList()..sort((a, b) {
                final order = b.revision.compareTo(a.revision);
                return order != 0 ? order : a.id.compareTo(b.id);
              })).take(3)
          : const <MemoryRecord>[];
      views.add({
        'id': profile.id, 'name': profile.name, 'ageBand': profile.ageBand.name,
        if (profile.publicDescription.isNotEmpty)
          'description': memoryExcerpt(profile.publicDescription, 400),
        if (profession.isNotEmpty) 'role': memoryExcerpt(profession, 120),
        if (personality.isNotEmpty) 'portrayalGuidance': memoryExcerpt(personality, 500),
        if (speech.isNotEmpty) 'speechStyle': memoryExcerpt(speech, 400),
        'presence': playerLocation != null && state.actorLocations[profile.id] == playerLocation
            ? 'confirmedCoLocated' : profile.id == targetActorId ? 'directConversation'
            : narrativeFirst && playerLocation != null && state.actorLocations[profile.id] != null
                ? 'confirmedElsewhere' : 'unconfirmed',
        if (actor != null && observable) ...{
          'activity': actor.activity.name, 'mood': actor.mood,
          'tension': actor.tension, 'energy': actor.energy,
          'hasOwnActiveGoal': actor.activeGoalId != null,
        },
        if (publicGoal != null && observable) 'publicGoal': memoryExcerpt(publicGoal.objective, 300),
        if (availableAgenda != null) 'possibleOwnAgenda': memoryExcerpt(availableAgenda.objective, 220),
        if (relevantLore.isNotEmpty) 'ownRelevantLore': [
          for (final record in relevantLore) {
            'claim': memoryExcerpt(record.claim, 240), 'confidence': record.confidence,
          },
        ],
        if (recollections.isNotEmpty) 'personalRecollections': [
          for (final record in recollections) {
            'turn': record.revision,
            'source': record.origin == MemoryOrigin.playerAction ? 'heardPlayer' : 'witnessedInteraction',
            'text': memoryExcerpt(record.text, 200),
          },
        ],
        if (beliefs.isNotEmpty) 'sharedBeliefs': [
          for (final belief in beliefs.take(3))
            {'claim': memoryExcerpt(belief.claim, 240), 'confidence': belief.confidence,
              if (narrativeFirst) 'origin': belief.origin.name,
              if (narrativeFirst && belief.speakerId != null) 'speakerId': belief.speakerId},
        ],
      });
    }
    return List.unmodifiable(views.map(jsonObject));
  }
}
