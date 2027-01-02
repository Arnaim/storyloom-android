import 'character_profile.dart';
import 'character_state.dart';
import 'experience_policy.dart';
import 'json_value.dart';
import 'player_action.dart';
import 'scenario_definition.dart';
import 'simulation_models.dart';
import 'social_models.dart';
import 'social_policy.dart';
import 'world_event.dart';
import 'world_records.dart';
import 'world_state.dart';

/// Bounded, pure, final-minute simulation. A long wait offers one opportunity
/// per selected actor; it never replays hundreds of hypothetical activities.
/// The caller commits these events together with narration or discards all.
final class WorldSimulation {
  const WorldSimulation();

  static const scheduledKind = 'world.timed.v1';
  static const maxDueEvents = 8;
  static const maxActorUpdates = 8;
  static const maxEncounters = 4;
  static const actorInterval = 15;
  static const encounterInterval = 15;

  List<WorldEvent> plan({
    required ScenarioDefinition scenario,
    required WorldState before,
    required WorldState planned,
    required PlayerAction action,
    required int revision,
    required String requestId,
    int simulationRulesVersion = legacySimulationRulesVersion,
  }) {
    final version = requireSimulationRulesVersion(simulationRulesVersion);
    final fairEncounters = version >= 2;
    requireText(requestId, 'simulation request');
    if (requestId.length > 128 ||
        revision < 1 ||
        before.scenarioId != scenario.id ||
        planned.scenarioId != scenario.id ||
        before.scenarioRevision != scenario.revision ||
        planned.scenarioRevision != scenario.revision ||
        planned.mode != before.mode ||
        planned.minute < before.minute ||
        canonicalJson(planned.simulation?.toJson()) !=
            canonicalJson(before.simulation?.toJson())) {
      throw const FormatException('Invalid simulation boundary');
    }
    // Invalid immutable authoring must fail before even an opening narration
    // can consume quota; validation itself has no simulated effects.
    final definition = WorldSimulationDefinition.fromScenario(scenario);
    final limits = ModePolicy.forMode(planned.mode);
    if (action.kind == PlayerActionKind.opening ||
        action.arcChoice != null ||
        planned.minute == before.minute ||
        planned.mode == ExperienceMode.character) {
      return const [];
    }
    final previous = before.simulation;
    if (previous != null &&
        (revision <= previous.revision || previous.minute > before.minute)) {
      throw const FormatException('Invalid simulation chronology');
    }
    final profiles = {
      for (final profile in scenarioCharacters(scenario)) profile.id: profile,
    };
    final actorIds = profiles.keys.toList()..sort();
    final tasksById = {for (final task in definition.tasks) task.id: task};
    if ((previous?.actorMinutes.keys.any((id) => !profiles.containsKey(id)) ??
            false) ||
        (previous?.taskMinutes.keys.any((id) => !tasksById.containsKey(id)) ??
            false) ||
        actorIds.any((id) => !planned.characters.containsKey(id))) {
      throw const FormatException(
        'Simulation requires initialized scenario actors',
      );
    }

    final evidence = 'turn:$requestId';
    final requestKey = Uri.encodeComponent(requestId);
    final events = <WorldEvent>[];
    var current = planned;
    void emit(WorldEvent event) {
      current = reduceWorld(current, [event]);
      events.add(event);
    }

    void notice(
      String id,
      String text,
      String? witnessLocation, {
      String? completingActor,
    }) {
      final noticeKey = Uri.encodeComponent(id);
      if (witnessLocation == null ||
          current.actorLocations['player'] == witnessLocation) {
        emit(
          WorldEvent.recordKnowledge(
            KnowledgeRecord(
              id: 'world:$requestKey:notice:$noticeKey',
              holderId: 'player',
              claim: text,
              source: evidence,
              confidence: 100,
              origin: KnowledgeOrigin.witnessed,
            ),
          ),
        );
      }
      // A local public outcome remains learnable after the player returns.
      // Record actual NPC witnesses, not omniscient/global knowledge. Task
      // completion has its actor as witness; a timed local notice has at most
      // eight co-located witnesses. Private effects have no notice at all.
      final witnesses = completingActor != null
          ? [completingActor]
          : witnessLocation == null
          ? <String>[]
          : actorIds
                .where(
                  (actor) => current.actorLocations[actor] == witnessLocation,
                )
                .take(8)
                .toList();
      for (var i = 0; i < witnesses.length; i++) {
        emit(
          WorldEvent.recordKnowledge(
            KnowledgeRecord(
              id: 'world:$requestKey:notice:$noticeKey:witness:$i',
              holderId: witnesses[i],
              claim: text,
              source: evidence,
              confidence: 100,
              origin: KnowledgeOrigin.witnessed,
            ),
          ),
        );
      }
    }

    // Presence of the state marker is the one-time bootstrap flag. An old
    // checkpoint starts overdue authored events now, never retroactively.
    if (previous == null) {
      for (final event in definition.timedEvents) {
        emit(
          WorldEvent.schedule(
            ScheduledWorldEvent(
              id: event.scheduledId,
              dueMinute: event.dueMinute < current.minute
                  ? current.minute
                  : event.dueMinute,
              kind: scheduledKind,
              payload: {'definitionId': event.id},
            ),
          ),
        );
      }
    }
    final definitions = {
      for (final event in definition.timedEvents) event.id: event,
    };
    final due = <ScheduledWorldEvent>[];
    for (final queued in current.scheduled.values) {
      // Another subsystem may own a legacy queue item. It remains intact.
      if (queued.kind != scheduledKind) continue;
      final id = queued.payload['definitionId'];
      final authored = definitions[id];
      if (queued.payload.length != 1 ||
          authored == null ||
          queued.id != authored.scheduledId ||
          queued.dueMinute < authored.dueMinute) {
        throw const FormatException(
          'Scheduled event does not match immutable authoring',
        );
      }
      if (queued.dueMinute <= current.minute) due.add(queued);
    }
    due.sort((a, b) {
      final order = a.dueMinute.compareTo(b.dueMinute);
      if (order != 0) return order;
      final authored = definitions[a.payload['definitionId']]!.dueMinute
          .compareTo(definitions[b.payload['definitionId']]!.dueMinute);
      return authored != 0 ? authored : a.id.compareTo(b.id);
    });
    final protectedActor = action.hasSpeech ? action.targetActorId : null;
    // V4 permits other NPCs and authored events to progress without
    // relocating the cast currently engaged with the player mid-conversation.
    final sceneLocation = planned.actorLocations['player'];
    final sceneActors = version == adaptiveSimulationRulesVersion &&
            action.isRoleplay && sceneLocation != null
        ? actorIds.where((id) => planned.actorLocations[id] == sceneLocation).toSet()
        : const <String>{};
    bool protected(String id) => id == protectedActor ||
        (action.hasSpeech && sceneActors.contains(id));
    final scheduledActors = <String>{};
    final movedActors = <String>{};
    var delivered = 0;
    for (final queued in due) {
      if (delivered >= limits.dueEvents) break;
      final event = definitions[queued.payload['definitionId']]!;
      if (event.moves.keys.any((id) => protected(id) || sceneActors.contains(id)) ||
          event.activities.keys.any(protected)) {
        continue; // Defer the whole event; unrelated due work can still proceed.
      }
      for (final id in event.moves.keys.toList()..sort()) {
        final location = event.moves[id]!;
        scheduledActors.add(id);
        if (current.actorLocations[id] != location) {
          movedActors.add(id);
          emit(WorldEvent.moveActor(id, location));
        }
      }
      for (final id in event.activities.keys.toList()..sort()) {
        scheduledActors.add(id);
        emit(
          WorldEvent.setCharacterActivity(
            id,
            event.activities[id]!,
            revision,
            evidence,
          ),
        );
      }
      for (final fact in event.facts.entries) {
        emit(WorldEvent.setFact(fact.key, fact.value));
      }
      final publicNotice = event.publicNotice;
      if (publicNotice != null) {
        notice('timed:${event.id}', publicNotice, event.witnessLocationId);
      }
      emit(WorldEvent.resolveScheduled(queued.id));
      delivered++;
    }

    final actorMinutes = <String, int>{
      for (final id in actorIds)
        id: previous?.actorMinutes[id] ?? before.minute,
    };
    final taskMinutes = <String, int>{...?previous?.taskMinutes};
    final routines = {
      for (final routine in definition.routines) routine.actorId: routine,
    };
    final selected = <String>[];
    var nextActor = actorIds.isEmpty
        ? 0
        : (previous?.nextActorIndex ?? 0) % actorIds.length;
    var examined = 0;
    final startActor = nextActor;
    while (examined < actorIds.length && selected.length < limits.actorUpdates) {
      final index = (startActor + examined) % actorIds.length;
      final id = actorIds[index];
      examined++;
      nextActor = (index + 1) % actorIds.length;
      if (protected(id) ||
          scheduledActors.contains(id) ||
          current.minute - actorMinutes[id]! < actorInterval) {
        continue;
      }
      selected.add(id);
      actorMinutes[id] = current.minute;
      final actor = current.characters[id]!;
      final segment = routines[id]?.at(current.minute);
      final goal = profiles[id]!.goals
          .where((g) => g.id == actor.activeGoalId)
          .firstOrNull;
      final activity = actor.energy < 15
          ? CharacterActivity.rest
          : segment?.activity ?? goal?.activity ?? CharacterActivity.idle;
      final location = segment?.locationId;
      if (location != null && current.actorLocations[id] != location &&
          !sceneActors.contains(id)) {
        movedActors.add(id);
        emit(WorldEvent.moveActor(id, location));
      }
      if (actor.activity != activity) {
        emit(WorldEvent.setCharacterActivity(id, activity, revision, evidence));
      }
      if (activity == CharacterActivity.rest) {
        emit(
          WorldEvent.characterSignal(
            id,
            CharacterSignal.rest,
            revision,
            evidence,
          ),
        );
      }
    }

    bool ready(WorldTask task, WorldState state) {
      final actor = state.characters[task.actorId];
      final activity = profiles[task.actorId]!.goals
          .firstWhere((g) => g.id == task.goalId)
          .activity;
      return actor != null &&
          actor.activeGoalId == task.goalId &&
          actor.goals[task.goalId]?.status == GoalStatus.active &&
          actor.energy >= 15 &&
          actor.activity == activity &&
          state.actorLocations[task.actorId] == task.locationId &&
          task.requiresFacts.entries.every(
            (e) => state.facts[e.key] == e.value,
          ) &&
          task.requiresKnowledge.every(
            (claim) => state.knowledge.values.any(
              (record) =>
                  record.holderId == task.actorId && record.claim == claim,
            ),
          );
    }

    bool uninterruptedRoutine(WorldTask task) {
      final routine = routines[task.actorId];
      if (routine == null) return true;
      final activity = profiles[task.actorId]!.goals
          .firstWhere((g) => g.id == task.goalId)
          .activity;
      bool matches(RoutineSegment segment) =>
          segment.locationId == task.locationId && segment.activity == activity;
      if (!matches(routine.at(before.minute)) ||
          !matches(routine.at(current.minute))) {
        return false;
      }
      // A complete day crosses every segment. Otherwise inspect at most the
      // eight authored boundaries, without replaying the intervening hours.
      if (current.minute - before.minute >= 1440) {
        return routine.segments.every(matches);
      }
      final day = before.minute ~/ 1440 * 1440;
      for (final segment in routine.segments) {
        var boundary = day + segment.minuteOfDay;
        if (boundary <= before.minute) boundary += 1440;
        if (boundary <= current.minute && !matches(segment)) return false;
      }
      return true;
    }

    for (final task in definition.tasks) {
      // Both endpoints must support actual work. Arrival, newly activated
      // goals, missing requirements, rest and a dialogue interrupt restart
      // the work clock instead of manufacturing a full interval of effort.
      final continuous =
          ready(task, before) &&
          ready(task, current) &&
          uninterruptedRoutine(task) &&
          !movedActors.contains(task.actorId) &&
          !protected(task.actorId) &&
          !scheduledActors.contains(task.actorId);
      if (!continuous) {
        taskMinutes[task.id] = current.minute;
        continue;
      }
      final since = taskMinutes.putIfAbsent(task.id, () => before.minute);
      if (!selected.contains(task.actorId) ||
          current.minute - since < task.durationMinutes) {
        continue;
      }
      final goal = current.characters[task.actorId]!.goals[task.goalId]!;
      final progress = (goal.progress + task.progress).clamp(0, 100).toInt();
      final status = progress == 100 ? GoalStatus.completed : GoalStatus.active;
      emit(
        WorldEvent.updateCharacterGoal(
          task.actorId,
          task.goalId,
          status,
          progress,
          revision,
          evidence,
        ),
      );
      emit(
        WorldEvent.characterSignal(
          task.actorId,
          status == GoalStatus.completed
              ? CharacterSignal.achievement
              : CharacterSignal.exertion,
          revision,
          evidence,
        ),
      );
      taskMinutes[task.id] = current.minute;
      if (status == GoalStatus.completed) {
        for (final fact in task.completionFacts.entries) {
          emit(WorldEvent.setFact(fact.key, fact.value));
        }
        final publicNotice = task.publicNotice;
        if (publicNotice != null) {
          notice(
            'task:${task.id}',
            publicNotice,
            task.locationId,
            completingActor: task.actorId,
          );
        }
      }
    }

    // All movement has finished. Interactions and overhearing use these final
    // confirmed locations, matching the director's scene-visibility contract.
    final sourceSnapshot = current.knowledge;
    final sources =
        sourceSnapshot.values
            .where(
              (record) =>
                  !record.isSecret &&
                  record.confidence > 10 &&
                  record.claim.length <= 600,
            )
            .toList()
          ..sort((a, b) {
            if (fairEncounters) {
              // Prefer witnessed public developments over generic lore.
              // Only actual held, shareable claims enter this list.
              int priority(KnowledgeRecord record) {
                if (!record.id.startsWith('world:')) return 2;
                return record.source == evidence ? 0 : 1;
              }
              final order = priority(a).compareTo(priority(b));
              if (order != 0) return order;
            }
            return a.id.compareTo(b.id);
          });
    final heldRoots = <String, Set<String>>{};
    final heldClaims = <String, Set<String>>{};
    for (final record in sourceSnapshot.values) {
      heldRoots
          .putIfAbsent(record.holderId, () => <String>{})
          .add(knowledgeRoot(record, sourceSnapshot));
      heldClaims
          .putIfAbsent(record.holderId, () => <String>{})
          .add(record.claim);
    }
    bool lacksClaim(String actor, String root, String claim) =>
        !(heldRoots[actor]?.contains(root) ?? false) &&
        !(heldClaims[actor]?.contains(claim) ?? false);
    final pairs = <(String, String)>[];
    bool available(String id) => const {
      CharacterActivity.idle,
      CharacterActivity.converse,
    }.contains(current.characters[id]!.activity);
    for (var first = 0; first < actorIds.length; first++) {
      final a = actorIds[first];
      if (current.minute < encounterInterval ||
          protected(a) ||
          current.actorLocations[a] == null ||
          !available(a)) {
        continue;
      }
      for (var second = first + 1; second < actorIds.length; second++) {
        final b = actorIds[second];
        if (!protected(b) &&
            available(b) &&
            current.actorLocations[a] == current.actorLocations[b]) {
          pairs.add((a, b));
        }
      }
    }
    var nextEncounter = pairs.isEmpty
        ? 0
        : (previous?.nextEncounterIndex ?? 0) % pairs.length;
    final startEncounter = nextEncounter;
    var encounters = 0;
    var considered = 0;
    final engaged = <String>{};
    final policies = SocialPolicyResolver(scenario);
    while (considered < pairs.length && encounters < limits.encounters) {
      final index = (startEncounter + considered) % pairs.length;
      final (a, b) = pairs[index];
      considered++;
      nextEncounter = (index + 1) % pairs.length;
      // New turns spread limited encounters across distinct participants.
      // Legacy planning retains its exact original pair-selection behavior.
      if (fairEncounters && (engaged.contains(a) || engaged.contains(b))) {
        continue;
      }
      final forward = current.relationships[canonicalJson([a, b])]?.social;
      final reverse = current.relationships[canonicalJson([b, a])]?.social;
      if (forward?.lastRevision == revision ||
          reverse?.lastRevision == revision ||
          (forward != null &&
              current.minute - forward.lastMinute < encounterInterval) ||
          (reverse != null &&
              current.minute - reverse.lastMinute < encounterInterval)) {
        continue;
      }
      for (final (from, to) in [(a, b), (b, a)]) {
        emit(
          WorldEvent.socialInteraction(
            SocialInteraction(
              from: from,
              to: to,
              signal: SocialSignal.conversation,
              revision: revision,
              evidenceId: evidence,
              policy: policies.forPair(from, to),
            ),
          ),
        );
      }
      // At most one actually spoken nonsecret claim per encounter. Sources
      // are frozen before this phase, so newly heard reports cannot cascade.
      KnowledgeRecord? spoken;
      String? listener;
      for (final source in sources) {
        if (source.holderId != a && source.holderId != b) continue;
        final recipient = source.holderId == a ? b : a;
        final root = knowledgeRoot(source, sourceSnapshot);
        final playerPresent =
            current.actorLocations['player'] ==
            current.actorLocations[source.holderId];
        if (lacksClaim(recipient, root, source.claim) ||
            playerPresent && lacksClaim('player', root, source.claim)) {
          spoken = source;
          listener = recipient;
          break;
        }
      }
      final source = spoken;
      final recipient = listener;
      if (source != null && recipient != null) {
        final root = knowledgeRoot(source, sourceSnapshot);
        if (lacksClaim(recipient, root, source.claim)) {
          emit(
            WorldEvent.shareKnowledge(
              id: 'world:$requestKey:report:$encounters',
              sourceId: source.id,
              speakerId: source.holderId,
              recipientId: recipient,
              evidenceId: evidence,
            ),
          );
          heldRoots.putIfAbsent(recipient, () => <String>{}).add(root);
          heldClaims.putIfAbsent(recipient, () => <String>{}).add(source.claim);
        }
        if (current.actorLocations['player'] ==
                current.actorLocations[source.holderId] &&
            lacksClaim('player', root, source.claim)) {
          emit(
            WorldEvent.shareKnowledge(
              id: 'world:$requestKey:overheard:$encounters',
              sourceId: source.id,
              speakerId: source.holderId,
              recipientId: 'player',
              evidenceId: evidence,
            ),
          );
          heldRoots.putIfAbsent('player', () => <String>{}).add(root);
          heldClaims.putIfAbsent('player', () => <String>{}).add(source.claim);
        }
      }
      if (fairEncounters) engaged.addAll([a, b]);
      encounters++;
    }
    // Greedy disjoint pairing can examine the whole ring without reaching
    // the encounter cap. Rotate the next starting pair even in that case,
    // rather than repeatedly matching the same neighbors.
    if (fairEncounters && pairs.isNotEmpty && considered == pairs.length &&
        encounters > 0) {
      nextEncounter = (startEncounter + 1) % pairs.length;
    }
    emit(
      WorldEvent.setSimulation(
        SimulationState(
          revision: revision,
          minute: current.minute,
          nextActorIndex: nextActor,
          nextEncounterIndex: nextEncounter,
          actorMinutes: actorMinutes,
          taskMinutes: taskMinutes,
        ),
      ),
    );
    return List.unmodifiable(events);
  }
}
