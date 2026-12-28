import 'adventure_backup.dart';
import 'character_profile.dart';
import 'character_state.dart';
import 'experience_policy.dart';
import 'json_value.dart';
import 'narrative_models.dart';
import 'rpg_engine.dart';
import 'rpg_models.dart';
import 'scenario_definition.dart';
import 'scenario_package.dart';
import 'simulation_models.dart';
import 'social_models.dart';
import 'world_event.dart';
import 'world_records.dart';
import 'world_state.dart';

/// Verifies an internally consistent historical ledger. It never calls the
/// current turn planner, rerolls dice, simulates elapsed time or recaptures
/// memories. Stored versioned events are the sole replay input.
final class AdventureBackupValidator {
  const AdventureBackupValidator();

  void validate(AdventureBackup backup) {
    checkBoundedJson(backup.toJson(),
      maxBytes: AdventureBackupLimits.maxBytes,
      maxDepth: AdventureBackupLimits.maxDepth,
      maxNodes: AdventureBackupLimits.maxNodes);
    if (backup.timelines.isEmpty || backup.timelines.length > AdventureBackupLimits.maxTimelines) {
      throw const FormatException('Invalid adventure timeline count.');
    }
    final branches = <String, AdventureBackupTimeline>{};
    var totalTurns = 0;
    var totalEvents = 0;
    final budget = BackupReplayBudget();
    for (final branch in backup.timelines) {
      if (branches.containsKey(branch.id)) {
        throw const FormatException('Duplicate adventure timeline identity.');
      }
      branches[branch.id] = branch;
      totalTurns += branch.turns.length;
      for (final turn in branch.turns) {
        totalEvents += turn.events.length;
      }
      if (totalTurns > AdventureBackupLimits.maxTurns || totalEvents > AdventureBackupLimits.maxEvents) {
        throw const FormatException('Adventure backup exceeds its history limit.');
      }
      budget.checkWorld(branch.base);
      budget.checkWorld(branch.head);
    }
    final root = branches[backup.adventureId];
    if (root == null || root.parentId != null || root.forkRevision != 0 ||
        !branches.containsKey(backup.selectedTimelineId)) {
      throw const FormatException('Invalid adventure root or selected timeline.');
    }
    final children = <String, List<AdventureBackupTimeline>>{};
    for (final branch in branches.values) {
      final parentId = branch.parentId;
      if (parentId == null) {
        if (branch.id != root.id) {
          throw const FormatException('An adventure must have exactly one root.');
        }
      } else {
        final parent = branches[parentId];
        if (parent == null || branch.forkRevision > parent.headRevision) {
          throw const FormatException('Invalid adventure branch ancestry.');
        }
        (children[parentId] ??= []).add(branch);
      }
    }
    // Breadth-first order proves all branches reach the one root without
    // recursion. Disconnected cycles/orphans cannot enter the replay loop.
    final order = <AdventureBackupTimeline>[root];
    for (var i = 0; i < order.length; i++) {
      order.addAll(children[order[i].id] ?? const []);
      if (order.length > branches.length) {
        throw const FormatException('Adventure branch ancestry contains a cycle.');
      }
    }
    if (order.length != branches.length) {
      throw const FormatException('Adventure branch ancestry contains a cycle or orphan.');
    }
    final scenario = backup.scenario.scenario;
    ExperiencePolicy.fromScenario(scenario).validateMode(root.base.mode);
    final genesis = WorldState.initial(scenario,
      mode: root.base.mode, playerName: root.base.playerName,
      randomSeed: root.base.randomState, adultOptIn: root.base.adultOptIn);
    _sameState(genesis, root.base, 'Adventure genesis differs from its scenario.');

    // A child is allowed to fork before its direct parent's own base. Resolve
    // the actual owner of that inherited revision once, then replay each local
    // segment once. Retain only fork checkpoints needed by descendants.
    final forkOwners = <String, (String, int)>{};
    final wanted = <String, Set<int>>{};
    for (final branch in order.skip(1)) {
      var owner = branches[branch.parentId]!;
      while (branch.forkRevision < owner.forkRevision) {
        owner = branches[owner.parentId]!;
      }
      final key = (owner.id, branch.forkRevision);
      forkOwners[branch.id] = key;
      (wanted[owner.id] ??= {}).add(branch.forkRevision);
    }
    final checkpoints = <(String, int), WorldState>{};
    final profiles = {for (final profile in scenarioCharacters(scenario)) profile.id: profile};
    final projectionRules = _ProjectionRules(scenario);
    for (final branch in order) {
      var state = branch.parentId == null ? genesis : checkpoints[forkOwners[branch.id]]!;
      _sameState(state, branch.base, 'Adventure fork snapshot differs from its inherited history.');
      var revision = branch.forkRevision;
      if (wanted[branch.id]?.contains(revision) ?? false) {
        checkpoints[(branch.id, revision)] = state;
      }
      final requests = <String>{};
      for (final turn in branch.turns) {
        if (turn.timelineId != branch.id || turn.expectedRevision != revision ||
            !requests.add(turn.requestId)) {
          throw const FormatException('Adventure history has a gap, duplicate request or wrong timeline.');
        }
        revision++;
        _validateEvidence(scenario, profiles, state, turn, revision);
        budget.beforeTurn(state, turn.events);
        state = reduceWorld(state, turn.events);
        _validateRevision(state, revision);
        projectionRules.validate(state);
        if (wanted[branch.id]?.contains(revision) ?? false) {
          checkpoints[(branch.id, revision)] = state;
        }
      }
      if (revision != branch.headRevision) {
        throw const FormatException('Adventure history ends before its saved head.');
      }
      _sameState(state, branch.head, 'Adventure head snapshot differs from its accepted events.');
    }
  }
}

/// Authored identities and numeric bounds are schema invariants. Checking
/// them does not rerun historical action timing, event selection or RNG.
final class _ProjectionRules {
  _ProjectionRules(ScenarioDefinition scenario)
      : rpg = RpgDefinition.fromScenario(scenario),
        arcs = {
          for (final raw in requireList(scenario.source['narrativeArcs'] ?? const [], 'narrative arcs'))
            NarrativeArc.fromJson(raw).id: NarrativeArc.fromJson(raw),
        },
        simulation = WorldSimulationDefinition.fromScenario(scenario);

  final RpgDefinition? rpg;
  final Map<String, NarrativeArc> arcs;
  final WorldSimulationDefinition simulation;

  void validate(WorldState state) {
    final narrative = state.narrative;
    if (narrative != null && narrative.arcs.entries.any((entry) =>
        !arcs.containsKey(entry.key) || entry.value.step >= arcs[entry.key]!.steps.length)) {
      throw const FormatException('Historical narrative refers to an unknown authored arc or step.');
    }
    final tasks = simulation.tasks.map((task) => task.id).toSet();
    if (state.simulation?.taskMinutes.keys.any((id) => !tasks.contains(id)) ?? false) {
      throw const FormatException('Historical simulation refers to an unknown authored task.');
    }
    final timed = simulation.timedEvents.map((event) => event.id).toSet();
    for (final queued in state.scheduled.values) {
      if (queued.kind == 'world.timed.v1' &&
          (queued.payload.length != 1 || !timed.contains(queued.payload['definitionId']) ||
            queued.id != 'world:timed:${queued.payload['definitionId']}')) {
        throw const FormatException('Historical queue refers to an unknown authored event.');
      }
    }
    final projection = state.rpg;
    if (projection == null) {
      return;
    }
    final rules = rpg;
    if (rules == null ||
        projection.resources.length != rules.resources.length ||
        projection.inventory.length != rules.items.length ||
        projection.resources.entries.any((entry) => !rules.resources.containsKey(entry.key) ||
          entry.value > rules.resources[entry.key]!.max) ||
        projection.inventory.entries.any((entry) => !rules.items.containsKey(entry.key) ||
          entry.value > rules.items[entry.key]!.maxQuantity) ||
        projection.attempts.entries.any((entry) => !rules.checks.containsKey(entry.key) ||
          entry.value > rules.checks[entry.key]!.maxAttempts) ||
        projection.level != rules.levelFor(projection.xp)) {
      throw const FormatException('Historical RPG values differ from the authored rulebook.');
    }
    rules.validateLoadout(projection);
    rules.validateParty(projection);
    final outcome = projection.lastOutcome;
    if (outcome == null) {
      if (projection.resources.entries.any((entry) => entry.value != rules.resources[entry.key]!.initial) ||
          projection.inventory.entries.any((entry) => entry.value != rules.items[entry.key]!.initial)) {
        throw const FormatException('Historical RPG initialization differs from the authored rulebook.');
      }
      return;
    }
    if (outcome.kind == RpgCommandKind.check) {
      final check = rules.checks[outcome.id];
      if (check == null || outcome.label != check.label ||
          rules.levelFor(projection.xp - outcome.xpGained) < check.minLevel ||
          outcome.modifier != rules.checkModifier(check, projection,
            level: rules.levelFor(projection.xp - outcome.xpGained),
            assistantId: outcome.assistantId) ||
          outcome.dc != check.dc ||
          (projection.attempts[check.id] ?? 0) < 1) {
        throw const FormatException('Historical RPG outcome refers to an unknown authored check.');
      }
      final effect = outcome.success! ? check.success : check.failure;
      if (outcome.text != effect.text || outcome.xpGained != effect.xp ||
          outcome.itemDeltas.entries.any((entry) => entry.value < 1 ||
            entry.value > (effect.items[entry.key] ?? 0))) {
        throw const FormatException('Historical RPG reward differs from its authored outcome.');
      }
      for (final delta in outcome.resourceDeltas.entries) {
        final intended = (effect.resources[delta.key] ?? 0) - (check.costs[delta.key] ?? 0);
        if (intended == 0 || delta.value.sign != intended.sign || delta.value.abs() > intended.abs()) {
          throw const FormatException('Historical RPG resource delta exceeds its authored outcome.');
        }
      }
    } else if (outcome.kind == RpgCommandKind.craft) {
      final recipe = rules.recipes[outcome.id];
      if (recipe == null) throw const FormatException('Unknown historical recipe');
      recipe.validateOutcome(outcome);
    } else if (outcome.kind == RpgCommandKind.equip || outcome.kind == RpgCommandKind.unequip) {
      rules.validateEquipmentOutcome(projection, outcome);
    } else if (outcome.kind == RpgCommandKind.recruit || outcome.kind == RpgCommandKind.dismiss) {
      rules.validatePartyOutcome(projection, outcome);
    } else {
      final item = rules.items[outcome.id];
      if (item == null || !item.consumable || outcome.label != item.label ||
          outcome.resourceDeltas.entries.any((entry) => entry.value > (item.effects[entry.key] ?? 0))) {
        throw const FormatException('Historical consumable refers to unknown authored effects.');
      }
    }
  }
}

void _sameState(WorldState first, WorldState second, String message) {
  if (canonicalJson(first.toJson()) != canonicalJson(second.toJson())) {
    throw FormatException(message);
  }
}

void _validateRevision(WorldState state, int revision) {
  if (state.characters.values.any((value) => value.lastRevision > revision) ||
      state.relationships.values.any((value) => (value.social?.lastRevision ?? 0) > revision) ||
      state.memories.values.any((value) => value.revision > revision) ||
      (state.simulation?.revision ?? 0) > revision ||
      (state.narrative?.revision ?? 0) > revision ||
      (state.rpg?.revision ?? 0) > revision) {
    throw const FormatException('Adventure evidence refers to a future revision.');
  }
}

void _validateEvidence(ScenarioDefinition scenario,
    Map<String, CharacterProfile> profiles, WorldState before,
    AdventureBackupTurn turn, int revision) {
  final initialized = <String>{};
  final evidence = 'turn:${turn.requestId}';
  var rpg = before.rpg;
  for (final event in turn.events) {
    switch (event.kind) {
      case WorldEventKind.initializeCharacter:
        final character = CharacterState.fromJson(event.data);
        final profile = profiles[character.actorId];
        if (profile == null || !initialized.add(character.actorId)) {
          throw const FormatException('Invalid historical character initialization.');
        }
        final expected = CharacterState.initial(profile, revision, before.minute,
          'scenario:${scenario.id}:${scenario.revision}:${profile.id}');
        if (canonicalJson(character.toJson()) != canonicalJson(expected.toJson())) {
          throw const FormatException('Historical character initialization differs from the scenario.');
        }
      case WorldEventKind.recordKnowledge:
        final record = KnowledgeRecord.fromJson(event.data);
        if (record.origin == KnowledgeOrigin.authored) {
          final profile = profiles[record.holderId];
          if (profile == null || !initialized.contains(record.holderId)) {
            throw const FormatException('Invalid authored knowledge provenance.');
          }
          final source = 'scenario:${scenario.id}:${scenario.revision}:${profile.id}';
          final claims = record.isSecret ? profile.secrets : profile.knowledge;
          final label = record.isSecret ? 'secret' : 'knowledge';
          var matches = false;
          for (var i = 0; i < claims.length; i++) {
            if (record.id == '$source:$label:$i' && record.claim == claims[i]) {
              matches = true;
              break;
            }
          }
          if (!matches || record.source != source || record.confidence != 90) {
            throw const FormatException('Authored knowledge differs from its immutable scenario.');
          }
        } else if (turn.playerAction != null && record.origin == KnowledgeOrigin.witnessed && record.source != evidence) {
          throw const FormatException('Witnessed knowledge has different turn evidence.');
        }
      case WorldEventKind.recordMemory:
        final memory = MemoryRecord.fromJson(event.data);
        if (memory.origin != MemoryOrigin.legacy && memory.revision != revision) {
          throw const FormatException('Historical memory has a different evidence revision.');
        }
        if (turn.playerAction != null &&
            memory.origin != MemoryOrigin.legacy && memory.origin != MemoryOrigin.curated &&
            memory.evidenceId != evidence) {
          throw const FormatException('Historical memory has different turn evidence.');
        }
      case WorldEventKind.socialInteraction:
        final social = SocialInteraction.fromJson(event.data);
        if (social.revision != revision || social.evidenceId != evidence) {
          throw const FormatException('Historical relationship has different turn evidence.');
        }
        // Policy inputs are already embedded in the versioned event. Do not
        // recompute modern relationship scoring/compatibility during restore.
        if (social.from == 'player') {
          final gesture = switch (social.signal) {
            SocialSignal.expressInterest => SocialGesture.expressInterest,
            SocialSignal.declineInterest => SocialGesture.declineInterest,
            SocialSignal.reopenInterest => SocialGesture.reopenInterest,
            _ => null,
          };
          if (gesture != null && (turn.playerAction?.socialGesture != gesture ||
              turn.playerAction?.targetActorId != social.to)) {
            throw const FormatException('Historical player stance has no explicit player choice.');
          }
        }
      case WorldEventKind.setCharacterActivity:
      case WorldEventKind.characterSignal:
      case WorldEventKind.updateCharacterGoal:
        if (event.data['revision'] != revision) {
          throw const FormatException('Historical character evidence has a different revision.');
        }
      case WorldEventKind.setNarrative:
        final narrative = NarrativeState.fromJson(event.data);
        if (narrative.revision != revision || narrative.evidenceId != evidence) {
          throw const FormatException('Historical narrative has different turn evidence.');
        }
      case WorldEventKind.setSimulation:
        if (SimulationState.fromJson(event.data).revision != revision) {
          throw const FormatException('Historical simulation has a different revision.');
        }
      case WorldEventKind.setRpg:
        final next = RpgState.fromJson(event.data);
        final outcome = next.lastOutcome;
        if (outcome == null) {
          if (rpg != null || next.revision != revision - 1) {
            throw const FormatException('Invalid historical RPG initialization.');
          }
        } else if (next.revision != revision || outcome.evidenceId != evidence ||
            (turn.playerAction != null && (turn.playerAction?.rpgCommand?.id != outcome.id ||
                turn.playerAction?.rpgCommand?.kind != outcome.kind))) {
          throw const FormatException('Historical RPG outcome has different turn evidence.');
        }
        if (outcome?.kind == RpgCommandKind.craft) {
          final prior = rpg;
          if (prior == null || next.xp != prior.xp || next.level != prior.level ||
              canonicalJson(next.attempts) != canonicalJson(prior.attempts)) {
            throw const FormatException('Invalid historical recipe progression.');
          }
          Map<String, int> deltas(Map<String, int> before, Map<String, int> after) => {
            for (final key in before.keys)
              if (after[key] != null && after[key] != before[key])
                key: after[key]! - before[key]!,
          };
          if (canonicalJson(deltas(prior.resources, next.resources)) !=
                  canonicalJson(outcome!.resourceDeltas) ||
              canonicalJson(deltas(prior.inventory, next.inventory)) !=
                  canonicalJson(outcome.itemDeltas)) {
            throw const FormatException('Historical recipe deltas do not match the inventory.');
          }
        }
        if (outcome != null) {
          final prior = rpg;
          final command = turn.playerAction?.rpgCommand;
          if (outcome.assistantId != command?.assistantId) {
            throw const FormatException('Historical assistance differs from player choice.');
          }
          if (command != null && command.usesCompanion) {
            // This checks the authored gate at the accepted turn's start,
            // not the NPC's position or willingness after simulation.
            const RpgEngine().actionMinutes(scenario, before, command);
          }
          if (outcome.kind == RpgCommandKind.recruit || outcome.kind == RpgCommandKind.dismiss) {
            final rules = RpgDefinition.fromScenario(scenario);
            if (prior == null || rules == null || command == null ||
                next.xp != prior.xp || next.level != prior.level ||
                canonicalJson(next.resources) != canonicalJson(prior.resources) ||
                canonicalJson(next.inventory) != canonicalJson(prior.inventory) ||
                canonicalJson(next.attempts) != canonicalJson(prior.attempts) ||
                canonicalJson(next.party) != canonicalJson(rules.partyAfter(prior, command))) {
              throw const FormatException('Invalid historical party transition.');
            }
          } else if (canonicalJson(next.party) != canonicalJson(prior?.party ?? const [])) {
            throw const FormatException('Unexpected historical party change.');
          }
          if (outcome.kind == RpgCommandKind.equip || outcome.kind == RpgCommandKind.unequip) {
            final rules = RpgDefinition.fromScenario(scenario);
            if (prior == null || rules == null || turn.playerAction?.rpgCommand == null ||
                next.xp != prior.xp || next.level != prior.level ||
                canonicalJson(next.resources) != canonicalJson(prior.resources) ||
                canonicalJson(next.inventory) != canonicalJson(prior.inventory) ||
                canonicalJson(next.attempts) != canonicalJson(prior.attempts) ||
                canonicalJson(next.equipped) != canonicalJson(rules.equipmentAfter(
                  prior, turn.playerAction!.rpgCommand!))) {
              throw const FormatException('Invalid historical equipment transition.');
            }
          } else if (canonicalJson(next.equipped) != canonicalJson(prior?.equipped ?? const {})) {
            throw const FormatException('Unexpected historical loadout change.');
          }
        }
        rpg = next;
      default:
        break;
    }
  }
}

/// Counts the work that replay actually performs, including all provenance
/// walks and each knowledge-sharing scan. A byte limit alone would not bound
/// a small file containing many repeated, expensive graph traversals.
final class BackupReplayBudget {
  int _work = 0;

  void _charge(int amount) {
    _work += amount;
    if (_work > AdventureBackupLimits.maxReplayWork) {
      throw const FormatException('Adventure backup exceeds its replay work limit.');
    }
  }

  void checkRawWorld(Object? raw) {
    if (raw is! Map) {
      throw const FormatException('Invalid adventure world snapshot.');
    }
    var records = 0;
    for (final key in const ['actorLocations', 'characters', 'facts', 'relationships', 'knowledge', 'memories', 'scheduled']) {
      final collection = raw[key] ?? const {};
      if (collection is! Map) {
        throw const FormatException('Invalid adventure world collection.');
      }
      records += collection.length;
    }
    _records(records);
    final knowledge = (raw['knowledge'] ?? const {}) as Map;
    final sources = <String, String?>{};
    for (final entry in knowledge.entries) {
      if (entry.key is! String || entry.value is! Map) {
        throw const FormatException('Invalid knowledge provenance.');
      }
      final parent = (entry.value as Map)['sourceKnowledgeId'];
      if (parent != null && parent is! String) {
        throw const FormatException('Invalid knowledge provenance.');
      }
      sources[entry.key as String] = parent as String?;
    }
    var cost = records + _depths(sources).values.fold<int>(0, (sum, depth) => sum + depth);
    for (final memory in ((raw['memories'] ?? const {}) as Map).values) {
      if (memory is! Map) {
        throw const FormatException('Invalid memory provenance.');
      }
      final sources = memory['sourceMemoryIds'] ?? const [];
      if (sources is! List || sources.length > AdventureBackupLimits.maxSummarySources) {
        throw const FormatException('Memory provenance exceeds its backup limit.');
      }
      cost += sources.length;
    }
    _charge(cost);
  }

  void checkWorld(WorldState state) => checkRawWorld(state.toJson());

  void beforeTurn(WorldState state, List<WorldEvent> events) {
    final sources = {for (final entry in state.knowledge.entries) entry.key: entry.value.sourceKnowledgeId};
    final depths = _depths(sources);
    var knowledgeWork = depths.values.fold<int>(0, (sum, depth) => sum + depth);
    final memorySources = {for (final entry in state.memories.entries) entry.key: entry.value.sourceMemoryIds.length};
    final facts = state.facts.keys.toSet();
    final scheduled = state.scheduled.keys.toSet();
    var recordCount = state.actorLocations.length + state.characters.length +
      state.relationships.length + sources.length + memorySources.length + facts.length + scheduled.length;
    _charge(recordCount + events.length);
    for (final event in events) {
      final data = event.data;
      switch (event.kind) {
        case WorldEventKind.recordKnowledge:
          final record = KnowledgeRecord.fromJson(data);
          if (depths.containsKey(record.id) || record.sourceKnowledgeId != null) {
            throw const FormatException('Invalid historical knowledge insertion.');
          }
          depths[record.id] = 1;
          knowledgeWork++;
          recordCount++;
        case WorldEventKind.shareKnowledge:
          final id = data['id'] as String;
          final parentDepth = depths[data['sourceId']];
          if (depths.containsKey(id) || parentDepth == null || parentDepth >= AdventureBackupLimits.maxKnowledgeDepth) {
            throw const FormatException('Invalid or excessive knowledge provenance.');
          }
          // The reducer checks every possible recipient claim against its
          // root; charging all roots is a safe upper bound on that scan.
          _charge(knowledgeWork + parentDepth);
          depths[id] = parentDepth + 1;
          knowledgeWork += parentDepth + 1;
          recordCount++;
        case WorldEventKind.recordMemory:
          final memory = MemoryRecord.fromJson(data);
          if (memory.sourceMemoryIds.length > AdventureBackupLimits.maxSummarySources ||
              memorySources.containsKey(memory.id)) {
            throw const FormatException('Invalid or excessive memory provenance.');
          }
          memorySources[memory.id] = memory.sourceMemoryIds.length;
          _charge(memory.sourceMemoryIds.length);
          recordCount++;
        case WorldEventKind.setFact:
          if (facts.add(data['id'] as String)) {
            recordCount++;
          }
        case WorldEventKind.schedule:
          if (scheduled.add(data['id'] as String)) {
            recordCount++;
          }
        case WorldEventKind.resolveScheduled:
          if (scheduled.remove(data['id'])) {
            recordCount--;
          }
        case WorldEventKind.initializeCharacter:
          recordCount++;
        case WorldEventKind.socialInteraction:
        case WorldEventKind.setRelationship:
          // These collections are small and bounded by authored actor IDs.
          recordCount++;
        default:
          break;
      }
      _records(recordCount);
    }
    _charge(recordCount + knowledgeWork + memorySources.values.fold<int>(0, (sum, count) => sum + count));
  }

  void _records(int records) {
    if (records > AdventureBackupLimits.maxWorldRecords) {
      throw const FormatException('Adventure world exceeds its record limit.');
    }
  }

  Map<String, int> _depths(Map<String, String?> sources) {
    final depths = <String, int>{};
    for (final id in sources.keys) {
      if (depths.containsKey(id)) {
        continue;
      }
      final path = <String>[];
      final visited = <String>{};
      String? current = id;
      while (current != null && !depths.containsKey(current)) {
        if (!sources.containsKey(current) || !visited.add(current) ||
            path.length == AdventureBackupLimits.maxKnowledgeDepth) {
          throw const FormatException('Invalid or excessive knowledge provenance.');
        }
        path.add(current);
        current = sources[current];
      }
      var depth = current == null ? 0 : depths[current]!;
      for (final node in path.reversed) {
        if (++depth > AdventureBackupLimits.maxKnowledgeDepth) {
          throw const FormatException('Knowledge provenance exceeds its backup limit.');
        }
        depths[node] = depth;
      }
    }
    return depths;
  }
}
