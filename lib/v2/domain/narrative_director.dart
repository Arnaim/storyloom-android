import 'character_profile.dart';
import 'json_value.dart';
import 'narrative_models.dart';
import 'player_action.dart';
import 'scenario_definition.dart';
import 'social_models.dart';
import 'world_state.dart';

/// Read typed arc definitions from the immutable scenario. Legacy forks are
/// preserved verbatim; do not interpret old turn-count triggers as consent
/// to a forced route or leak their future opening scenes.
List<NarrativeArc> narrativeArcs(ScenarioDefinition scenario) {
  final raw = requireList(scenario.source['narrativeArcs'] ?? const [], 'narrative arcs');
  if (raw.length > 32) throw const FormatException('Too many narrative arcs');
  if (raw.isEmpty) return const [];
  final arcs = raw.map(NarrativeArc.fromJson).toList()..sort((a, b) => a.id.compareTo(b.id));
  if (arcs.map((a) => a.id).toSet().length != arcs.length) {
    throw const FormatException('Duplicate narrative arc');
  }
  final locations = scenario.locations.map((e) => e.id).toSet();
  final profiles = {for (final p in scenarioCharacters(scenario)) p.id: p};
  for (final arc in arcs) {
    for (final condition in [...arc.activateWhen, ...arc.failWhen, ...arc.outcomeRevealWhen,
      for (final step in arc.steps) ...[...step.completeWhen, ...step.revealWhen]]) {
      if (condition.kind == ArcConditionKind.playerAt && !locations.contains(condition.key)) {
        throw const FormatException('Unknown narrative location');
      }
      if (condition.kind == ArcConditionKind.goalCompleted &&
          !(profiles[condition.key]?.goals.any((g) => g.id == condition.value) ?? false)) {
        throw const FormatException('Unknown narrative goal');
      }
    }
  }
  return List.unmodifiable(arcs);
}

bool _matches(ArcCondition condition, WorldState state) => switch (condition.kind) {
  ArcConditionKind.factEquals => state.facts[condition.key] == condition.value,
  ArcConditionKind.minuteAtLeast => state.minute >= condition.minute!,
  ArcConditionKind.playerAt => state.actorLocations['player'] == condition.key,
  ArcConditionKind.goalCompleted =>
    state.characters[condition.key]?.goals[condition.value]?.status == GoalStatus.completed,
  ArcConditionKind.playerKnows => state.knowledge.values.any(
    (k) => k.holderId == 'player' && k.claim == condition.key),
};

bool _all(Iterable<ArcCondition> conditions, WorldState state) =>
    conditions.every((c) => _matches(c, state));

bool _visibleStep(NarrativeArc arc, int step, WorldState state) =>
    arc.publicTitle != null && arc.steps[step].publicHint != null &&
    _all(arc.steps[step].revealWhen, state);

bool _visibleOutcome(NarrativeArc arc, ArcStatus status, WorldState state) =>
    arc.publicTitle != null && _all(arc.outcomeRevealWhen, state) &&
    (status == ArcStatus.resolved && arc.publicResolution != null ||
        status == ArcStatus.failed && arc.publicFailure != null);

/// Deterministic pacing and story opportunities, not a world-event executor.
/// It consumes the canonical projection after local/simulation actions. It
/// never changes facts, actor position, goals, relationships or player intent.
final class NarrativeDirector {
  const NarrativeDirector();
  static const offerCooldown = 5;
  static const beatSpacing = 3;

  NarrativeState advance({
    required ScenarioDefinition scenario, required WorldState before,
    required WorldState planned, required PlayerAction action,
    required int revision, required String evidenceId,
  }) {
    if (scenario.id != before.scenarioId || scenario.revision != before.scenarioRevision ||
        planned.scenarioId != before.scenarioId || planned.scenarioRevision != before.scenarioRevision ||
        planned.minute < before.minute ||
        revision <= (before.narrative?.revision ?? 0)) {
      throw const FormatException('Invalid narrative checkpoint');
    }
    final definitions = narrativeArcs(scenario);
    final prior = before.narrative;
    final progress = <String, ArcProgress>{};
    if (prior != null && prior.arcs.keys.any((id) => !definitions.any((a) => a.id == id))) {
      throw const FormatException('Unknown persisted arc');
    }
    final selected = action.arcId;
    if (selected != null && (!definitions.any((a) => a.id == selected) ||
        prior?.arcs[selected]?.status != ArcStatus.active)) {
      throw const FormatException('Arc is not active');
    }
    var changed = false;
    var conflict = false;
    var ended = false;
    for (final arc in definitions) {
      final old = prior?.arcs[arc.id] ?? ArcProgress(
        status: ArcStatus.dormant, step: 0, changedRevision: revision);
      if (old.step >= arc.steps.length) throw const FormatException('Unknown persisted arc step');
      var next = old;
      if (action.arcChoice != null) {
        // Preference changes are zero-time meta actions, not world events.
        if (selected == arc.id) {
          next = ArcProgress(status: old.status, step: old.step, changedRevision: revision,
            deferred: action.arcChoice == ArcChoice.defer,
            lastOfferedRevision: old.lastOfferedRevision);
        }
      } else if (old.status == ArcStatus.dormant && _all(arc.activateWhen, planned)) {
        next = ArcProgress(status: ArcStatus.active, step: 0, changedRevision: revision);
        final visible = _visibleStep(arc, 0, planned);
        changed = changed || visible;
        conflict = conflict || visible && arc.kind == ArcKind.conflict;
      } else if (old.status == ArcStatus.active) {
        // One transition per arc per accepted turn. Failure wins if competing
        // predicates are simultaneously true; deferred arcs still progress.
        if (arc.failWhen.isNotEmpty && _all(arc.failWhen, planned)) {
          next = ArcProgress(status: ArcStatus.failed, step: old.step, changedRevision: revision,
            lastOfferedRevision: old.lastOfferedRevision);
        } else if (_all(arc.steps[old.step].completeWhen, planned)) {
          final last = old.step + 1 == arc.steps.length;
          next = ArcProgress(status: last ? ArcStatus.resolved : ArcStatus.active,
            step: last ? old.step : old.step + 1, changedRevision: revision,
            deferred: !last && old.deferred, lastOfferedRevision: old.lastOfferedRevision);
        }
        // Hidden progression remains canonical, but must not telegraph itself
        // through pacing instructions or suppress a public opportunity.
        final transitioned = next.status != old.status || next.step != old.step;
        final visibleEnd = transitioned && _visibleOutcome(arc, next.status, planned);
        final visibleStep = transitioned && next.status == ArcStatus.active &&
            _visibleStep(arc, next.step, planned);
        changed = changed || visibleEnd || visibleStep;
        ended = ended || visibleEnd;
        conflict = conflict || visibleStep && arc.kind == ArcKind.conflict;
      }
      progress[arc.id] = next;
    }

    // M7 interactions are emitted at their confirmed final locations. A
    // remote argument must not change the player's narration direction.
    final playerLocation = planned.actorLocations['player'];
    final socialTension = planned.relationships.values.any((r) =>
      (r.from == 'player' || r.to == 'player' || playerLocation != null &&
          planned.actorLocations[r.from] == playerLocation &&
          planned.actorLocations[r.to] == playerLocation) &&
      r.social?.lastRevision == revision && const {
        SocialSignal.betrayal, SocialSignal.threat, SocialSignal.insult,
      }.contains(r.social?.lastSignal));
    final pace = action.arcChoice != null ? NarrativePace.quiet
        : action.kind == PlayerActionKind.opening ? NarrativePace.opening
        : socialTension ? NarrativePace.tension
        : ended ? NarrativePace.aftermath
        : conflict ? NarrativePace.tension
        : prior?.pace == NarrativePace.tension ? NarrativePace.aftermath
        : action.kind == PlayerActionKind.wait ? NarrativePace.quiet
        : action.kind == PlayerActionKind.say ? NarrativePace.dialogue
        : action.kind == PlayerActionKind.move || action.kind == PlayerActionKind.act ||
            action.kind == PlayerActionKind.rpg
            ? NarrativePace.exploration : NarrativePace.quiet;
    var lastBeat = prior?.lastBeatRevision ?? 0;
    if (changed || socialTension) lastBeat = revision;
    String? offered;
    // Give dialogue, opening and explicitly quiet actions room to breathe.
    // At most one optional hint, with global spacing and per-arc cooldown.
    final mayOffer = planned.mode != ExperienceMode.character &&
        action.arcChoice == null && action.kind != PlayerActionKind.opening &&
        action.kind != PlayerActionKind.say && action.kind != PlayerActionKind.wait &&
        action.kind != PlayerActionKind.rpg &&
        !changed && !ended && !socialTension && pace != NarrativePace.aftermath &&
        (prior == null || revision - prior.lastBeatRevision >= beatSpacing);
    if (mayOffer) {
      final candidates = definitions.where((arc) {
        final p = progress[arc.id]!;
        final step = arc.steps[p.step];
        return p.status == ArcStatus.active && !p.deferred &&
            arc.publicTitle != null && step.publicHint != null &&
            _all(step.revealWhen, planned) &&
            (p.lastOfferedRevision == null || revision - p.lastOfferedRevision! >= offerCooldown);
      }).toList()..sort((a, b) {
        final aOffered = progress[a.id]!.lastOfferedRevision ?? 0;
        final bOffered = progress[b.id]!.lastOfferedRevision ?? 0;
        final age = aOffered.compareTo(bOffered);
        if (age != 0) return age;
        final priority = b.priority.compareTo(a.priority);
        return priority != 0 ? priority : a.id.compareTo(b.id);
      });
      if (candidates.isNotEmpty) {
        offered = candidates.first.id;
        final p = progress[offered]!;
        progress[offered] = ArcProgress(status: p.status, step: p.step,
          changedRevision: p.changedRevision, lastOfferedRevision: revision);
        lastBeat = revision;
      }
    }
    return NarrativeState(revision: revision, minute: planned.minute, pace: pace,
      arcs: progress, lastBeatRevision: lastBeat, evidenceId: evidenceId, offeredArcId: offered);
  }

  /// No raw trigger values, secret goal text, future steps or hidden arcs.
  /// The hint is an opportunity, not a command to move or choose for the player.
  Map<String, Object?> guidance(ScenarioDefinition scenario, WorldState state,
      {bool includeActiveThreads = false}) {
    final narrative = state.narrative;
    if (narrative == null) return const {};
    final definitions = narrativeArcs(scenario);
    final arc = definitions.where((a) => a.id == narrative.offeredArcId).firstOrNull;
    final progress = arc == null ? null : narrative.arcs[arc.id];
    final step = arc == null || progress == null ? null : arc.steps[progress.step];
    final outcomes = <Map<String, Object?>>[];
    for (final definition in definitions) {
      final p = narrative.arcs[definition.id];
      if (p == null || p.changedRevision != narrative.revision || definition.publicTitle == null ||
          !_all(definition.outcomeRevealWhen, state)) {
        continue;
      }
      final text = switch (p.status) {
        ArcStatus.resolved => definition.publicResolution,
        ArcStatus.failed => definition.publicFailure,
        _ => null,
      };
      if (text != null) outcomes.add({'title': definition.publicTitle, 'outcome': text});
    }
    // Persistent public threads give the narrator continuity even between
    // optional offers. Reveal only the current, already-public step.
    final active = includeActiveThreads && state.mode != ExperienceMode.character
        ? (definitions.where((definition) {
            final p = narrative.arcs[definition.id];
            return p != null && p.status == ArcStatus.active && !p.deferred &&
                _visibleStep(definition, p.step, state);
          }).toList()..sort((a, b) {
            final order = b.priority.compareTo(a.priority);
            return order != 0 ? order : a.id.compareTo(b.id);
          }))
        : const <NarrativeArc>[];
    return {
      if (active.isNotEmpty) 'activePublicThreads': [
        for (final definition in active.take(3))
          {'title': definition.publicTitle,
            'hint': definition.steps[narrative.arcs[definition.id]!.step].publicHint},
      ],
      'pace': narrative.pace.name,
      'instruction': switch (narrative.pace) {
        NarrativePace.opening => 'Establish the current scene; leave the next action open.',
        NarrativePace.quiet => 'Allow downtime; do not force a crisis or new objective.',
        NarrativePace.dialogue => 'Let the conversation breathe; preserve distinct voices.',
        NarrativePace.exploration => 'Develop the immediate environment and choices naturally.',
        NarrativePace.tension => 'Show only established conflict consequences; avoid arbitrary escalation.',
        NarrativePace.aftermath => 'Allow consequences and reflection before another major beat.',
      },
      if (outcomes.isNotEmpty) 'establishedPublicOutcomes': outcomes.take(2).toList(),
      if (arc != null && progress != null && step != null &&
          progress.status == ArcStatus.active && !progress.deferred &&
          arc.publicTitle != null && step.publicHint != null && _all(step.revealWhen, state))
        'optionalOpportunity': {'title': arc.publicTitle, 'hint': step.publicHint},
    };
  }
}
