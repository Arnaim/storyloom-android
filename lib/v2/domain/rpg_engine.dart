import 'character_profile.dart';
import 'json_value.dart';
import 'rpg_models.dart';
import 'scenario_definition.dart';
import 'social_rules.dart';
import 'world_event.dart';
import 'world_state.dart';

/// A small, authored rules engine. This class never reads a wall clock, calls
/// a model, infers a check from prose, or invents resources for a legacy flag.
final class RpgEngine {
  const RpgEngine();

  RpgDefinition? _definition(ScenarioDefinition scenario, WorldState state) {
    if (state.scenarioId != scenario.id ||
        state.scenarioRevision != scenario.revision ||
        state.rpgEnabled != scenario.rpgEnabled) {
      throw const FormatException('RPG scenario and world do not match');
    }
    final definition = RpgDefinition.fromScenario(scenario);
    final projection = state.rpg;
    if (definition == null) {
      if (projection != null) {
        throw const FormatException('RPG projection has no authored rules');
      }
    } else if (projection != null) {
      _validateSnapshot(definition, state, projection);
    }
    return definition;
  }

  void _validateSnapshot(
    RpgDefinition definition,
    WorldState state,
    RpgState projection,
  ) {
    bool sameKeys(Map<String, Object?> actual, Map<String, Object?> expected) =>
        actual.length == expected.length &&
        actual.keys.every(expected.containsKey);
    if (projection.minute > state.minute ||
        !sameKeys(projection.resources, definition.resources) ||
        !sameKeys(projection.inventory, definition.items) ||
        projection.resources.entries.any(
          (entry) => entry.value > definition.resources[entry.key]!.max,
        ) ||
        projection.inventory.entries.any(
          (entry) => entry.value > definition.items[entry.key]!.maxQuantity,
        ) ||
        projection.level != definition.levelFor(projection.xp) ||
        projection.attempts.entries.any(
          (entry) =>
              !definition.checks.containsKey(entry.key) ||
              entry.value > definition.checks[entry.key]!.maxAttempts,
        )) {
      throw const FormatException(
        'RPG projection does not match authored rules',
      );
    }
    definition.validateLoadout(projection);
    definition.validateParty(projection);
    final outcome = projection.lastOutcome;
    if (outcome == null) {
      if (projection.resources.entries.any(
            (entry) => entry.value != definition.resources[entry.key]!.initial,
          ) ||
          projection.inventory.entries.any(
            (entry) => entry.value != definition.items[entry.key]!.initial,
          )) {
        throw const FormatException('Invalid initial RPG projection');
      }
      return;
    }
    if (outcome.kind == RpgCommandKind.check) {
      final check = definition.checks[outcome.id];
      if (check == null ||
          outcome.label != check.label ||
          definition.levelFor(projection.xp - outcome.xpGained) < check.minLevel ||
          outcome.modifier != definition.checkModifier(check, projection,
            level: definition.levelFor(projection.xp - outcome.xpGained),
            assistantId: outcome.assistantId) ||
          outcome.dc != check.dc ||
          (projection.attempts[check.id] ?? 0) < 1) {
        throw const FormatException(
          'RPG check result does not match authored rules',
        );
      }
      final effect = outcome.success! ? check.success : check.failure;
      if (outcome.text != effect.text ||
          outcome.xpGained != effect.xp ||
          outcome.itemDeltas.entries.any(
            (entry) =>
                entry.value < 1 || entry.value > (effect.items[entry.key] ?? 0),
          )) {
        throw const FormatException(
          'RPG reward does not match authored outcome',
        );
      }
      for (final delta in outcome.resourceDeltas.entries) {
        final intended =
            (effect.resources[delta.key] ?? 0) - (check.costs[delta.key] ?? 0);
        if (intended == 0 ||
            delta.value.sign != intended.sign ||
            delta.value.abs() > intended.abs()) {
          throw const FormatException(
            'RPG resource change does not match authored outcome',
          );
        }
      }
    } else if (outcome.kind == RpgCommandKind.craft) {
      final recipe = definition.recipes[outcome.id];
      if (recipe == null) throw const FormatException('Unknown authored recipe result');
      recipe.validateOutcome(outcome);
    } else if (outcome.kind == RpgCommandKind.equip || outcome.kind == RpgCommandKind.unequip) {
      definition.validateEquipmentOutcome(projection, outcome);
    } else if (outcome.kind == RpgCommandKind.recruit || outcome.kind == RpgCommandKind.dismiss) {
      definition.validatePartyOutcome(projection, outcome);
    } else {
      final item = definition.items[outcome.id];
      if (item == null || !item.consumable ||
          outcome.label != item.label ||
          outcome.resourceDeltas.entries.any(
            (entry) => entry.value > (item.effects[entry.key] ?? 0),
          )) {
        throw const FormatException(
          'Consumable result does not match authored rules',
        );
      }
    }
  }

  /// Initialization belongs to the checkpoint immediately before the incoming
  /// turn. A first-turn RPG command can then advance the projection strictly
  /// to that turn's revision without a special same-revision reducer rule.
  List<WorldEvent> bootstrap(
    ScenarioDefinition scenario,
    WorldState state,
    int revision,
  ) {
    if (revision < 1 || revision > rpgMaxMinute) {
      throw const FormatException('Invalid RPG bootstrap revision');
    }
    final definition = _definition(scenario, state);
    if (definition == null || state.rpg != null) return const [];
    final projection = RpgState(
      revision: revision - 1,
      minute: state.minute,
      resources: {
        for (final resource in definition.resources.values)
          resource.id: resource.initial,
      },
      inventory: {
        for (final item in definition.items.values) item.id: item.initial,
      },
    );
    final events = [WorldEvent.setRpg(projection)];
    reduceWorld(state, events);
    return List.unmodifiable(events);
  }

  /// No offsite help or forced following. An authored agreement is suspended
  /// when its willingness facts change or the NPC is busy, afraid or tired.
  bool companionAvailable(WorldState state, RpgCompanion companion) {
    final place = state.actorLocations['player'];
    if (state.mode == ExperienceMode.character || place == null ||
        state.actorLocations[companion.actorId] != place) {
      return false;
    }
    final character = state.characters[companion.actorId];
    if (character == null || character.energy < 25 ||
        (character.activity != CharacterActivity.idle &&
         character.activity != CharacterActivity.converse)) {
      return false;
    }
    final relationship = state.relationships[canonicalJson([companion.actorId, 'player'])];
    final trust = relationship?.dimensions['trust'] ?? socialDefaults['trust']!;
    final fear = relationship?.dimensions['fear'] ?? socialDefaults['fear']!;
    return trust >= companion.minTrust && fear < 25 &&
      companion.requiresFacts.entries.every((entry) => state.facts[entry.key] == entry.value);
  }

  int _legalMinutes(
    RpgDefinition definition,
    WorldState state,
    RpgState projection,
    RpgCommand command,
  ) {
    switch (command.kind) {
      case RpgCommandKind.check:
        final check = definition.checks[command.id];
        if (check == null) {
          throw const FormatException('Unknown authored RPG check');
        }
        final assistant = command.assistantId;
        if (assistant != null) {
          definition.checkModifier(check, projection, assistantId: assistant);
          if (!companionAvailable(state, definition.companions[assistant]!)) {
            throw const FormatException('Companion is not available for this action');
          }
        }
        if ((projection.attempts[check.id] ?? 0) >= check.maxAttempts) {
          throw const FormatException('RPG check attempt limit reached');
        }
        if (projection.level < check.minLevel ||
            check.locationId != null &&
                state.actorLocations['player'] != check.locationId ||
            check.requiresFacts.entries.any(
              (entry) => state.facts[entry.key] != entry.value,
            )) {
          throw const FormatException('RPG check prerequisites are not met');
        }
        if (check.costs.entries.any(
          (entry) => projection.resources[entry.key]! < entry.value,
        )) {
          throw const FormatException('Insufficient resources for RPG check');
        }
        // Both possible results must fit before spending time or drawing a
        // roll. Legitimate authored play cannot approach this bound: at most
        // 64 checks * 10 attempts * 1,000,000 XP per outcome are available.
        if (projection.xp > rpgMaxXp - check.success.xp ||
            projection.xp > rpgMaxXp - check.failure.xp) {
          throw const FormatException('RPG XP limit reached');
        }
        return check.minutes;
      case RpgCommandKind.useItem:
        final item = definition.items[command.id];
        if (item == null || !item.consumable) {
          throw const FormatException('Unknown authored consumable');
        }
        if (projection.inventory[item.id]! < 1) {
          throw const FormatException('Consumable is not in inventory');
        }
        if (!item.effects.keys.any(
          (id) => projection.resources[id]! < definition.resources[id]!.max,
        )) {
          throw const FormatException('Consumable would have no effect');
        }
        return item.minutes;
      case RpgCommandKind.craft:
        final recipe = definition.recipes[command.id];
        if (recipe == null) throw const FormatException('Unknown authored recipe');
        if ((recipe.locationId != null && state.actorLocations['player'] != recipe.locationId) ||
            projection.level < recipe.minLevel ||
            recipe.requiresFacts.entries.any((entry) => state.facts[entry.key] != entry.value)) {
          throw const FormatException('Recipe prerequisites are not met');
        }
        if (recipe.ingredients.keys.any(projection.equipped.containsValue)) {
          throw const FormatException('Unequip gear before using it in a recipe');
        }
        if (recipe.costs.entries.any((entry) => projection.resources[entry.key]! < entry.value) ||
            recipe.ingredients.entries.any((entry) => projection.inventory[entry.key]! < entry.value)) {
          throw const FormatException('Insufficient recipe inputs');
        }
        if (recipe.outputs.entries.any((entry) =>
            projection.inventory[entry.key]! > definition.items[entry.key]!.maxQuantity - entry.value)) {
          throw const FormatException('Insufficient inventory capacity for recipe');
        }
        return recipe.minutes;
      case RpgCommandKind.equip:
      case RpgCommandKind.unequip:
        definition.equipmentAfter(projection, command);
        return definition.items[command.id]!.minutes;
      case RpgCommandKind.recruit:
      case RpgCommandKind.dismiss:
        definition.partyAfter(projection, command);
        if (command.kind == RpgCommandKind.recruit &&
            !companionAvailable(state, definition.companions[command.id]!)) {
          throw const FormatException('Party agreement is not available');
        }
        return 1;
    }
  }

  /// Called before the player clock advances. This also rejects unaffordable
  /// or unavailable commands before any narration request is made.
  int actionMinutes(
    ScenarioDefinition scenario,
    WorldState state,
    RpgCommand command,
  ) {
    final definition = _definition(scenario, state);
    final projection = state.rpg;
    if (definition == null || projection == null) {
      throw const FormatException('Authored RPG mechanics are not initialized');
    }
    final minutes = _legalMinutes(definition, state, projection, command);
    if (state.minute > rpgMaxMinute - minutes) {
      throw const FormatException('RPG action exceeds world time limit');
    }
    return minutes;
  }

  /// Player-facing preview of an already legal action. This does not draw
  /// the random stream, expose hidden prerequisites/branches, or mutate time.
  ({int minutes, String details}) previewAction(
    ScenarioDefinition scenario, WorldState state, RpgCommand command,
  ) {
    final minutes = actionMinutes(scenario, state, command);
    final definition = RpgDefinition.fromScenario(scenario)!;
    final projection = state.rpg!;
    final details = <String>[];
    switch (command.kind) {
      case RpgCommandKind.check:
        final check = definition.checks[command.id]!;
        final skill = definition.skills[check.skill]!;
        final modifier = definition.checkModifier(check, projection, assistantId: command.assistantId);
        final assistant = command.assistantId;
        if (check.combat) details.add('Combat encounter');
        if (assistant != null) details.add('Support: ${definition.companions[assistant]!.name}');
        final faces = (21 + modifier - check.dc).clamp(0, 20);
        details.add('${skill.label} • $faces/20 successful roll faces');
        details.add('${check.maxAttempts - (projection.attempts[check.id] ?? 0)} attempts left');
        for (final cost in check.costs.entries) {
          details.add('Costs ${cost.value} ${definition.resources[cost.key]!.label}');
        }
      case RpgCommandKind.useItem:
        final item = definition.items[command.id]!;
        for (final effect in item.effects.entries) {
          final missing = definition.resources[effect.key]!.max - projection.resources[effect.key]!;
          final restored = effect.value.clamp(0, missing);
          if (restored > 0) details.add('Restores $restored ${definition.resources[effect.key]!.label}');
        }
        details.add('${projection.inventory[item.id]} in inventory');
      case RpgCommandKind.craft:
        final recipe = definition.recipes[command.id]!;
        for (final cost in recipe.costs.entries) {
          details.add('Costs ${cost.value} ${definition.resources[cost.key]!.label}');
        }
        for (final ingredient in recipe.ingredients.entries) {
          details.add('Uses ${ingredient.value} × ${definition.items[ingredient.key]!.label}');
        }
        for (final output in recipe.outputs.entries) {
          details.add('Produces ${output.value} × ${definition.items[output.key]!.label}');
        }
      case RpgCommandKind.equip:
      case RpgCommandKind.unequip:
        final item = definition.items[command.id]!;
        final gear = item.equipment!;
        final next = definition.equipmentAfter(projection, command);
        details.add('Slot: ${gear.slot}');
        final replaced = projection.equipped[gear.slot];
        if (command.kind == RpgCommandKind.equip && replaced != null) {
          details.add('Replaces ${definition.items[replaced]!.label}');
        }
        for (final skill in definition.skills.values) {
          final before = definition.skillModifier(skill.id, projection.level, projection.equipped);
          final after = definition.skillModifier(skill.id, projection.level, next);
          if (before != after) details.add('${skill.label}: $before → $after');
        }
      case RpgCommandKind.recruit:
        details.add('Voluntary cooperation; independent activities continue');
        details.add('${projection.party.length + 1}/$rpgMaxParty companions');
      case RpgCommandKind.dismiss:
        details.add('Remove from roster; does not move the character');
    }
    return (minutes: minutes, details: details.join(' • '));
  }

  /// Park-Miller gameplay PRNG, not a source of security randomness. The
  /// existing world envelope admits the modulus as a seed, so normalize that
  /// one value to 1 rather than allowing the absorbing zero state. A check
  /// advances once and maps to 1 + next % 20; replay stores the resulting roll.
  int _nextRandom(int seed) {
    if (seed < 1 || seed > rpgMaxMinute) {
      throw const FormatException('Invalid RPG random state');
    }
    final normalized = seed == rpgMaxMinute ? 1 : seed;
    return normalized * 16807 % rpgMaxMinute;
  }

  List<WorldEvent> planCommand(
    ScenarioDefinition scenario,
    WorldState state, {
    required RpgCommand command,
    required int revision,
    required String requestId,
  }) {
    final definition = _definition(scenario, state);
    final previous = state.rpg;
    requireText(requestId, 'RPG request ID');
    if (definition == null ||
        previous == null ||
        requestId.length > 128 ||
        revision < 1 ||
        revision > rpgMaxMinute ||
        revision <= previous.revision) {
      throw const FormatException('Invalid RPG command boundary');
    }
    final minutes = _legalMinutes(definition, state, previous, command);
    if (state.minute - previous.minute < minutes) {
      throw const FormatException(
        'RPG command requires its authored elapsed time',
      );
    }
    final resources = Map<String, int>.of(previous.resources);
    final inventory = Map<String, int>.of(previous.inventory);
    final attempts = Map<String, int>.of(previous.attempts);
    var equipped = previous.equipped;
    var party = previous.party;
    final events = <WorldEvent>[];
    var xp = previous.xp;
    String label;
    String? text;
    int? roll, modifier, dc, total;
    bool? success;
    switch (command.kind) {
      case RpgCommandKind.check:
        final check = definition.checks[command.id]!;
        label = check.label;
        final random = _nextRandom(state.randomState);
        roll = 1 + random % 20;
        modifier = definition.checkModifier(check, previous, assistantId: command.assistantId);
        dc = check.dc;
        total = roll + modifier;
        success = total >= dc;
        final effect = success ? check.success : check.failure;
        text = effect.text;
        attempts[check.id] = (attempts[check.id] ?? 0) + 1;
        for (final cost in check.costs.entries) {
          resources[cost.key] = resources[cost.key]! - cost.value;
        }
        for (final change in effect.resources.entries) {
          resources[change.key] = (resources[change.key]! + change.value)
              .clamp(0, definition.resources[change.key]!.max)
              .toInt();
        }
        for (final reward in effect.items.entries) {
          inventory[reward.key] = (inventory[reward.key]! + reward.value)
              .clamp(0, definition.items[reward.key]!.maxQuantity)
              .toInt();
        }
        xp += effect.xp;
        events.add(WorldEvent.setRandomState(random));
        events.addAll(
          effect.facts.entries.map(
            (fact) => WorldEvent.setFact(fact.key, fact.value),
          ),
        );
      case RpgCommandKind.useItem:
        final item = definition.items[command.id]!;
        label = item.label;
        inventory[item.id] = inventory[item.id]! - 1;
        for (final restore in item.effects.entries) {
          resources[restore.key] = (resources[restore.key]! + restore.value)
              .clamp(0, definition.resources[restore.key]!.max)
              .toInt();
        }
      case RpgCommandKind.craft:
        final recipe = definition.recipes[command.id]!;
        label = recipe.label;
        for (final delta in recipe.resourceDeltas.entries) {
          resources[delta.key] = resources[delta.key]! + delta.value;
        }
        for (final delta in recipe.itemDeltas.entries) {
          inventory[delta.key] = inventory[delta.key]! + delta.value;
        }
      case RpgCommandKind.equip:
      case RpgCommandKind.unequip:
        label = definition.items[command.id]!.label;
        equipped = definition.equipmentAfter(previous, command);
      case RpgCommandKind.recruit:
      case RpgCommandKind.dismiss:
        label = definition.companions[command.id]!.name;
        party = definition.partyAfter(previous, command);
    }
    Map<String, int> changes(Map<String, int> from, Map<String, int> to) => {
      for (final id in from.keys)
        if (from[id] != to[id]) id: to[id]! - from[id]!,
    };
    final outcome = RpgOutcome(
      kind: command.kind,
      id: command.id,
      label: label,
      revision: revision,
      minute: state.minute,
      evidenceId: 'turn:$requestId',
      resourceDeltas: changes(previous.resources, resources),
      itemDeltas: changes(previous.inventory, inventory),
      xpGained: xp - previous.xp,
      text: text,
      roll: roll,
      modifier: modifier,
      dc: dc,
      total: total,
      success: success,
      assistantId: command.assistantId,
    );
    final next = RpgState(
      revision: revision,
      minute: state.minute,
      resources: resources,
      inventory: inventory,
      xp: xp,
      level: definition.levelFor(xp),
      attempts: attempts,
      equipped: equipped,
      party: party,
      lastOutcome: outcome,
    );
    events.add(WorldEvent.setRpg(next));
    reduceWorld(state, events);
    return List.unmodifiable(events);
  }

  /// Current player-visible values only. Zero-quantity future loot, complete
  /// check definitions, prerequisites and unselected outcomes never enter
  /// narration. The caller suppresses a stale outcome on ordinary turns.
  Map<String, Object?> narratorView(
    ScenarioDefinition scenario,
    WorldState state, {
    bool includeOutcome = true,
  }) {
    final definition = _definition(scenario, state);
    final projection = state.rpg;
    if (definition == null || projection == null) return const {};
    final outcome = projection.lastOutcome;
    final tracksXp =
        definition.xpThresholds.isNotEmpty ||
        definition.checks.values.any(
          (check) => check.success.xp > 0 || check.failure.xp > 0,
        );
    return jsonObject({
      'resources': [
        for (final resource in definition.resources.values)
          {
            'id': resource.id,
            'label': resource.label,
            'value': projection.resources[resource.id],
            'max': resource.max,
          },
      ],
      'inventory': [
        for (final item in definition.items.values)
          if (projection.inventory[item.id]! > 0)
            {
              'id': item.id,
              'label': item.label,
              'quantity': projection.inventory[item.id],
              if (projection.equipped.containsValue(item.id)) 'equippedSlot': item.equipment!.slot,
            },
      ],
      if (tracksXp) 'xp': projection.xp,
      if (definition.xpThresholds.isNotEmpty) ...{
        'level': projection.level,
        if (projection.level <= definition.xpThresholds.length)
          'nextLevelXp': definition.xpThresholds[projection.level - 1],
      },
      if (definition.skills.values.any((skill) => skill.levelBonusEvery > 0) ||
          projection.equipped.isNotEmpty)
        'skillModifiers': [
          for (final skill in definition.skills.values) {
            'label': skill.label,
            'modifier': definition.skillModifier(skill.id, projection.level, projection.equipped),
          },
        ],
      if (projection.party.isNotEmpty) 'party': [
        for (final id in projection.party) {
          'actorId': id,
          'name': definition.companions[id]!.name,
          'available': companionAvailable(state, definition.companions[id]!),
        },
      ],
      if (includeOutcome && outcome != null) ...{
        'outcome': outcome.toJson(),
        if (outcome.kind == RpgCommandKind.check && definition.checks[outcome.id]?.combat == true)
          'combatEncounter': true,
      },
    });
  }
}
