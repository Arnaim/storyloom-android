import 'json_value.dart';
import 'scenario_definition.dart';

const rpgMaxValue = 1000000;
const rpgMaxXp = 1000000000;
const rpgMaxMinute = 0x7fffffff;

String _text(Object? raw, String field, [int limit = 128]) {
  final value = requireText(raw, field);
  if (value.length > limit) throw FormatException('$field is too long');
  return value;
}

String _id(Object? raw, String field) {
  final value = _text(raw, field);
  if (value != value.trim() || RegExp(r'[\x00-\x1f\x7f]').hasMatch(value)) {
    throw FormatException('Invalid $field');
  }
  return value;
}

int _number(Object? raw, String field, {int min = 0, int max = rpgMaxValue}) {
  final value = requireInt(raw, field, min: min);
  if (value > max) throw FormatException('$field exceeds its limit');
  return value;
}

void _fields(Map<String, Object?> data, Set<String> allowed) {
  if (data.keys.any((key) => !allowed.contains(key))) {
    throw const FormatException('Unexpected RPG field');
  }
}

List<Object?> _list(Object? raw, String field, int limit) {
  final values = requireList(raw ?? const [], field);
  if (values.length > limit) throw FormatException('Too many $field');
  return values;
}

Map<String, int> _values(
  Object? raw,
  String field, {
  required int limit,
  int min = 0,
  int max = rpgMaxValue,
  bool nonzero = false,
}) {
  final data = jsonObject(raw ?? const {});
  if (data.length > limit) throw FormatException('Too many $field');
  final values = <String, int>{};
  for (final key in data.keys.toList()..sort()) {
    final value = _number(data[key], field, min: min, max: max);
    if (nonzero && value == 0) throw FormatException('Zero $field entry');
    values[_id(key, '$field ID')] = value;
  }
  return Map.unmodifiable(values);
}

Map<String, String> _facts(Object? raw) {
  final data = jsonObject(raw ?? const {});
  if (data.length > 8) throw const FormatException('Too many RPG facts');
  return Map.unmodifiable({
    for (final key in data.keys.toList()..sort())
      _id(key, 'RPG fact ID'): _text(data[key], 'RPG fact value', 512),
  });
}

const rpgMaxParty = 3;

enum RpgCommandKind { check, useItem, craft, equip, unequip, recruit, dismiss }

/// A player chooses only an authored check, item, recipe or equipment action. Roll, result,
/// quantities, rewards and resource deltas never come from the caller.
final class RpgCommand {
  RpgCommand._(this.kind, String id, {String? assistantId})
      : id = _id(id, 'RPG command ID'),
        assistantId = assistantId == null ? null : _id(assistantId, 'assistant ID') {
    if (this.assistantId != null &&
        (kind != RpgCommandKind.check || this.assistantId == 'player')) {
      throw const FormatException('Invalid companion assistance');
    }
  }

  factory RpgCommand.check(String id, {String? assistantId}) =>
      RpgCommand._(RpgCommandKind.check, id, assistantId: assistantId);
  factory RpgCommand.useItem(String id) =>
      RpgCommand._(RpgCommandKind.useItem, id);

  factory RpgCommand.craft(String id) =>
      RpgCommand._(RpgCommandKind.craft, id);
  factory RpgCommand.equip(String id) =>
      RpgCommand._(RpgCommandKind.equip, id);
  factory RpgCommand.unequip(String id) =>
      RpgCommand._(RpgCommandKind.unequip, id);

  factory RpgCommand.recruit(String id) => RpgCommand._(RpgCommandKind.recruit, id);
  factory RpgCommand.dismiss(String id) => RpgCommand._(RpgCommandKind.dismiss, id);

  final RpgCommandKind kind;
  final String id;
  final String? assistantId;
  bool get changesParty => kind == RpgCommandKind.recruit || kind == RpgCommandKind.dismiss;
  bool get usesCompanion => changesParty || assistantId != null;

  String get text => switch (kind) {
    RpgCommandKind.check => assistantId == null
        ? 'Attempt RPG check: $id.'
        : 'Attempt RPG check: $id with support from $assistantId.',
    RpgCommandKind.useItem => 'Use item: $id.',
    RpgCommandKind.craft => 'Complete recipe: $id.',
    RpgCommandKind.equip => 'Equip item: $id.',
    RpgCommandKind.unequip => 'Unequip item: $id.',
    RpgCommandKind.recruit => 'Confirm party agreement with $id.',
    RpgCommandKind.dismiss => 'Remove $id from the party roster.',
  };

  Map<String, Object?> toJson() => {
    'kind': kind.name, 'id': id, 'assistantId': ?assistantId,
  };

  factory RpgCommand.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {'kind', 'id', 'assistantId'});
    final id = _id(data['id'], 'RPG command ID');
    if (data.containsKey('assistantId') &&
        (data['kind'] != 'check' || data['assistantId'] == null)) {
      throw const FormatException('Invalid assistant field');
    }
    return switch (data['kind']) {
      'check' => RpgCommand.check(id, assistantId: data['assistantId'] == null
          ? null : _id(data['assistantId'], 'assistant ID')),
      'useItem' => RpgCommand.useItem(id),
      'craft' => RpgCommand.craft(id),
      'equip' => RpgCommand.equip(id),
      'unequip' => RpgCommand.unequip(id),
      'recruit' => RpgCommand.recruit(id),
      'dismiss' => RpgCommand.dismiss(id),
      _ => throw const FormatException('Invalid RPG command kind'),
    };
  }
}

final class RpgResource {
  RpgResource._({
    required this.id,
    required this.label,
    required this.initial,
    required this.max,
  });
  final String id, label;
  final int initial, max;

  factory RpgResource.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {'id', 'label', 'initial', 'max'});
    final maximum = _number(data['max'], 'resource maximum', min: 1);
    return RpgResource._(
      id: _id(data['id'], 'resource ID'),
      label: _text(data['label'], 'resource label', 120),
      initial: _number(data['initial'], 'initial resource', max: maximum),
      max: maximum,
    );
  }
}

final class RpgSkill {
  RpgSkill._({required this.id, required this.label, required this.modifier,
    required this.levelBonusEvery});
  final String id, label;
  final int modifier, levelBonusEvery;

  int levelBonusAt(int level) => levelBonusEvery == 0
      ? 0 : ((level - 1) ~/ levelBonusEvery).clamp(0, 5).toInt();

  factory RpgSkill.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {'id', 'label', 'modifier', 'levelBonusEvery'});
    return RpgSkill._(
      id: _id(data['id'], 'skill ID'),
      label: _text(data['label'], 'skill label', 120),
      modifier: _number(data['modifier'], 'skill modifier', min: -20, max: 20),
      levelBonusEvery: _number(data['levelBonusEvery'] ?? 0, 'skill progression interval', max: 50),
    );
  }
}

/// An owned unique item can occupy one authored slot. Modifiers are small,
/// positive and refer only to declared skills. Gear is never consumed.
final class RpgEquipment {
  RpgEquipment._(this.slot, this.minLevel, this.skillBonuses);
  final String slot;
  final int minLevel;
  final Map<String, int> skillBonuses;

  factory RpgEquipment.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {'slot', 'minLevel', 'skillBonuses'});
    final bonuses = _values(data['skillBonuses'], 'equipment skill bonus',
      limit: 8, min: 1, max: 5);
    if (bonuses.isEmpty) throw const FormatException('Equipment has no skill bonus');
    return RpgEquipment._(
      _id(data['slot'], 'equipment slot'),
      _number(data['minLevel'] ?? 1, 'equipment minimum level', min: 1, max: 51),
      bonuses,
    );
  }
}

/// Consumables restore named resources; materials can be held and exchanged
/// but cannot be used as consumables. Neither grants arbitrary model effects.
final class RpgItem {
  RpgItem._({
    required this.id,
    required this.label,
    required this.initial,
    required this.maxQuantity,
    required this.minutes,
    required this.effects,
    required this.material,
    required this.equipment,
  });
  final String id, label;
  final int initial, maxQuantity, minutes;
  final bool material;
  final Map<String, int> effects;
  final RpgEquipment? equipment;
  bool get consumable => !material && equipment == null;

  factory RpgItem.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'id',
      'label',
      'initial',
      'maxQuantity',
      'minutes',
      'effects',
      'material',
      'equipment',
    });
    final maximum = _number(data['maxQuantity'], 'inventory maximum', min: 1);
    final effects = _values(data['effects'], 'item effect', limit: 16, min: 1);
    final material = data['material'] ?? false;
    final gear = data['equipment'] == null ? null : RpgEquipment.fromJson(data['equipment']);
    if (material is! bool ||
        (gear != null ? material || effects.isNotEmpty || maximum != 1
            : material == effects.isNotEmpty)) {
      throw const FormatException('Invalid consumable, material or unique equipment definition');
    }
    return RpgItem._(
      id: _id(data['id'], 'item ID'),
      label: _text(data['label'], 'item label', 120),
      initial: _number(data['initial'], 'initial item quantity', max: maximum),
      maxQuantity: maximum,
      minutes: _number(
        data['minutes'] ?? 1,
        'item duration',
        min: 1,
        max: 1440,
      ),
      effects: effects,
      material: material,
      equipment: gear,
    );
  }
}

/// Only the selected branch is applied or exposed. Resource changes may be
/// signed; item rewards and XP are nonnegative and always bounded.
final class RpgEffects {
  RpgEffects._({
    required this.resources,
    required this.items,
    required this.facts,
    required this.xp,
    required this.text,
  });
  final Map<String, int> resources, items;
  final Map<String, String> facts;
  final int xp;
  final String? text;

  factory RpgEffects.fromJson(Object? raw) {
    final data = jsonObject(raw ?? const {});
    _fields(data, {'resources', 'items', 'facts', 'xp', 'text'});
    return RpgEffects._(
      resources: _values(
        data['resources'],
        'outcome resource change',
        limit: 16,
        min: -rpgMaxValue,
        nonzero: true,
      ),
      items: _values(data['items'], 'outcome item reward', limit: 32, min: 1),
      facts: _facts(data['facts']),
      xp: _number(data['xp'] ?? 0, 'outcome XP'),
      text: data['text'] == null
          ? null
          : _text(data['text'], 'outcome text', 600),
    );
  }
}

/// An author must establish willingness through explicit world facts.
/// Joining is a standing cooperation agreement, never ownership or movement.
final class RpgCompanion {
  RpgCompanion._(this.actorId, this.name, this.requiresFacts, this.minTrust, this.skillBonuses);
  final String actorId, name;
  final Map<String, String> requiresFacts;
  final int minTrust;
  final Map<String, int> skillBonuses;

  factory RpgCompanion.fromJson(Object? raw, ScenarioDefinition scenario) {
    final data = jsonObject(raw);
    _fields(data, {'actorId', 'requiresFacts', 'minTrust', 'skillBonuses'});
    final actorId = _id(data['actorId'], 'companion actor');
    final actor = scenario.actors.where((actor) => actor.id == actorId).firstOrNull;
    final facts = _facts(data['requiresFacts']);
    final bonuses = _values(data['skillBonuses'], 'companion skill bonus',
      limit: 8, min: 1, max: 3);
    if (actorId == 'player' || actor == null || facts.isEmpty || bonuses.isEmpty) {
      throw const FormatException('Companion requires an authored NPC, willingness and skills');
    }
    return RpgCompanion._(actorId, _text(actor.name, 'companion name', 120), facts,
      _number(data['minTrust'] ?? 25, 'companion trust', max: 100), bonuses);
  }
}

bool _flag(Object? raw, String field) {
  if (raw is! bool) throw FormatException('Invalid $field flag');
  return raw;
}

final class RpgCheck {
  RpgCheck._({
    required this.id,
    required this.label,
    required this.skill,
    required this.dc,
    required this.minutes,
    required this.costs,
    required this.locationId,
    required this.requiresFacts,
    required this.maxAttempts,
    required this.minLevel,
    required this.combat,
    required this.allowSupport,
    required this.success,
    required this.failure,
  });
  final String id, label, skill;
  final int dc, minutes, maxAttempts, minLevel;
  final bool combat, allowSupport;
  final Map<String, int> costs;
  final String? locationId;
  final Map<String, String> requiresFacts;
  final RpgEffects success, failure;

  factory RpgCheck.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'id',
      'label',
      'skill',
      'dc',
      'minutes',
      'costs',
      'locationId',
      'requiresFacts',
      'maxAttempts',
      'minLevel',
      'combat',
      'allowSupport',
      'success',
      'failure',
    });
    return RpgCheck._(
      id: _id(data['id'], 'check ID'),
      label: _text(data['label'], 'check label', 120),
      skill: _id(data['skill'], 'check skill'),
      dc: _number(data['dc'], 'check DC', min: 1, max: 40),
      minutes: _number(data['minutes'], 'check duration', min: 1, max: 1440),
      costs: _values(data['costs'], 'check cost', limit: 16, min: 1),
      locationId: data['locationId'] == null
          ? null
          : _text(data['locationId'], 'check location', 512),
      requiresFacts: _facts(data['requiresFacts']),
      maxAttempts: _number(
        data['maxAttempts'] ?? 1,
        'check attempts',
        min: 1,
        max: 10,
      ),
      minLevel: _number(data['minLevel'] ?? 1, 'check minimum level', min: 1, max: 51),
      combat: _flag(data['combat'] ?? false, 'combat'),
      allowSupport: _flag(data['allowSupport'] ?? false, 'support'),
      success: RpgEffects.fromJson(data['success']),
      failure: RpgEffects.fromJson(data['failure']),
    );
  }
}

/// A deterministic, location- and progression-gated exchange. Ingredients
/// and costs are spent exactly; all outputs must fit. No dice or XP farming.
final class RpgRecipe {
  RpgRecipe._({
    required this.id,
    required this.label,
    required this.minutes,
    required this.minLevel,
    required this.locationId,
    required this.requiresFacts,
    required this.ingredients,
    required this.costs,
    required this.outputs,
  });

  final String id, label;
  final int minutes, minLevel;
  final String? locationId;
  final Map<String, String> requiresFacts;
  final Map<String, int> ingredients, costs, outputs;

  factory RpgRecipe.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'id', 'label', 'minutes', 'minLevel', 'locationId', 'requiresFacts',
      'ingredients', 'costs', 'outputs',
    });
    final ingredients = _values(data['ingredients'], 'recipe ingredients', limit: 32, min: 1);
    final costs = _values(data['costs'], 'recipe resource costs', limit: 16, min: 1);
    final outputs = _values(data['outputs'], 'recipe outputs', limit: 32, min: 1);
    if ((ingredients.isEmpty && costs.isEmpty) || outputs.isEmpty ||
        ingredients.keys.any(outputs.containsKey)) {
      throw const FormatException('Recipe requires distinct inputs and outputs');
    }
    return RpgRecipe._(
      id: _id(data['id'], 'recipe ID'),
      label: _text(data['label'], 'recipe label', 120),
      minutes: _number(data['minutes'], 'recipe duration', min: 1, max: 1440),
      minLevel: _number(data['minLevel'] ?? 1, 'recipe minimum level', min: 1, max: 51),
      locationId: data['locationId'] == null
          ? null : _text(data['locationId'], 'recipe location', 512),
      requiresFacts: _facts(data['requiresFacts']),
      ingredients: ingredients, costs: costs, outputs: outputs,
    );
  }

  Map<String, int> get resourceDeltas =>
      Map.unmodifiable({for (final entry in costs.entries) entry.key: -entry.value});

  Map<String, int> get itemDeltas => Map.unmodifiable({
    for (final entry in ingredients.entries) entry.key: -entry.value,
    ...outputs,
  });

  /// Shared by live snapshot validation and historical backup validation.
  void validateOutcome(RpgOutcome outcome) {
    if (outcome.kind != RpgCommandKind.craft || outcome.id != id ||
        outcome.label != label ||
        canonicalJson(outcome.resourceDeltas) != canonicalJson(resourceDeltas) ||
        canonicalJson(outcome.itemDeltas) != canonicalJson(itemDeltas)) {
      throw const FormatException('Recipe outcome differs from authored exchange');
    }
  }
}

/// The RPG flag alone never creates stats or mechanics. An absent authored
/// rules object keeps legacy scenarios narrative-only, including flagged ones.
final class RpgDefinition {
  RpgDefinition._({
    required this.resources,
    required this.skills,
    required this.items,
    required this.checks,
    required this.recipes,
    required this.companions,
    required this.xpThresholds,
  });
  final Map<String, RpgResource> resources;
  final Map<String, RpgSkill> skills;
  final Map<String, RpgItem> items;
  final Map<String, RpgCheck> checks;
  final Map<String, RpgRecipe> recipes;
  final Map<String, RpgCompanion> companions;
  final List<int> xpThresholds;

  int levelFor(int xp) {
    _number(xp, 'XP', max: rpgMaxXp);
    return 1 + xpThresholds.where((threshold) => xp >= threshold).length;
  }

  /// The same modifier drives the action preview, actual roll and verification.
  /// Gear bonuses cap at +8, earned level bonuses at +5, and the total remains
  /// within the historical d20 result bounds. No bonus exists by default.
  int skillModifier(String skillId, int level, Map<String, String> equipped) {
    final skill = skills[skillId]!;
    var equipmentBonus = 0;
    for (final itemId in equipped.values) {
      equipmentBonus += items[itemId]?.equipment?.skillBonuses[skillId] ?? 0;
    }
    return (skill.modifier + skill.levelBonusAt(level) +
        equipmentBonus.clamp(0, 8)).clamp(-20, 20).toInt();
  }

  int checkModifier(RpgCheck check, RpgState state, {String? assistantId, int? level}) {
    var bonus = skillModifier(check.skill, level ?? state.level, state.equipped);
    if (assistantId != null) {
      final support = companions[assistantId]?.skillBonuses[check.skill];
      if (!check.allowSupport || !state.party.contains(assistantId) || support == null) {
        throw const FormatException('Invalid authored companion assistance');
      }
      bonus = (bonus + support).clamp(-20, 20).toInt();
    }
    return bonus;
  }

  void validateParty(RpgState state) {
    if (state.party.any((id) => !companions.containsKey(id))) {
      throw const FormatException('Party member is not an authored companion');
    }
  }

  List<String> partyAfter(RpgState state, RpgCommand command) {
    validateParty(state);
    if (!command.changesParty || !companions.containsKey(command.id)) {
      throw const FormatException('Unknown party agreement');
    }
    final result = state.party.toList();
    if (command.kind == RpgCommandKind.recruit) {
      if (result.length >= rpgMaxParty || result.contains(command.id)) {
        throw const FormatException('Party is full or already includes this companion');
      }
      result.add(command.id);
    } else if (!result.remove(command.id)) {
      throw const FormatException('Companion is not in the party');
    }
    return List.unmodifiable(result..sort());
  }

  void validatePartyOutcome(RpgState state, RpgOutcome outcome) {
    final companion = companions[outcome.id];
    if (companion == null || outcome.label != companion.name ||
        state.party.contains(outcome.id) != (outcome.kind == RpgCommandKind.recruit)) {
      throw const FormatException('Invalid party agreement result');
    }
  }

  void validateLoadout(RpgState state) {
    for (final entry in state.equipped.entries) {
      final gear = items[entry.value]?.equipment;
      if (gear == null || gear.slot != entry.key || state.level < gear.minLevel ||
          state.inventory[entry.value] != 1) {
        throw const FormatException('Equipment does not match owned gear or authored slot');
      }
    }
  }

  /// One slot per item. Replacing gear returns the old item to the unequipped
  /// inventory view; ownership does not change. Used for both planning and
  /// validating historical equipment transitions.
  Map<String, String> equipmentAfter(RpgState state, RpgCommand command) {
    if (command.kind != RpgCommandKind.equip && command.kind != RpgCommandKind.unequip) {
      throw const FormatException('Not an equipment command');
    }
    validateLoadout(state);
    final gear = items[command.id]?.equipment;
    if (gear == null || state.inventory[command.id] != 1 ||
        state.level < gear.minLevel) {
      throw const FormatException('Equipment is not available');
    }
    final result = Map<String, String>.of(state.equipped);
    if (command.kind == RpgCommandKind.equip) {
      if (result[gear.slot] == command.id) throw const FormatException('Item is already equipped');
      result[gear.slot] = command.id;
    } else {
      if (result[gear.slot] != command.id) throw const FormatException('Item is not equipped');
      result.remove(gear.slot);
    }
    return Map.unmodifiable(result);
  }

  void validateEquipmentOutcome(RpgState state, RpgOutcome outcome) {
    final item = items[outcome.id];
    final gear = item?.equipment;
    if (gear == null || item!.label != outcome.label || state.inventory[item.id] != 1 ||
        state.level < gear.minLevel ||
        (outcome.kind == RpgCommandKind.equip
          ? state.equipped[gear.slot] != item.id
          : state.equipped.containsKey(gear.slot))) {
      throw const FormatException('Invalid equipment result');
    }
  }

  static RpgDefinition? fromScenario(ScenarioDefinition scenario) {
    final declared = scenario.source.containsKey('rpg');
    if (!scenario.rpgEnabled) {
      if (declared) {
        throw const FormatException('RPG rules require scenario opt-in');
      }
      return null;
    }
    if (!declared || scenario.source['rpg'] == null) return null;
    final data = jsonObject(scenario.source['rpg']);
    _fields(data, {'resources', 'skills', 'items', 'checks', 'recipes', 'companions', 'xpThresholds'});
    Map<String, T> indexed<T>(List<T> entries, String Function(T) id) {
      final result = <String, T>{};
      for (final entry in entries) {
        if (result.containsKey(id(entry))) {
          throw const FormatException('Duplicate RPG definition ID');
        }
        result[id(entry)] = entry;
      }
      return Map.unmodifiable({
        for (final key in result.keys.toList()..sort()) key: result[key] as T,
      });
    }

    final resources = indexed(
      _list(
        data['resources'],
        'resources',
        16,
      ).map(RpgResource.fromJson).toList(),
      (resource) => resource.id,
    );
    final skills = indexed(
      _list(data['skills'], 'skills', 32).map(RpgSkill.fromJson).toList(),
      (skill) => skill.id,
    );
    final items = indexed(
      _list(data['items'], 'items', 32).map(RpgItem.fromJson).toList(),
      (item) => item.id,
    );
    final checks = indexed(
      _list(data['checks'], 'checks', 64).map(RpgCheck.fromJson).toList(),
      (check) => check.id,
    );
    final recipes = indexed(
      _list(data['recipes'], 'recipes', 64).map(RpgRecipe.fromJson).toList(),
      (recipe) => recipe.id,
    );
    final companions = indexed(
      _list(data['companions'], 'companions', 32)
        .map((raw) => RpgCompanion.fromJson(raw, scenario)).toList(),
      (companion) => companion.actorId,
    );
    if (resources.isEmpty &&
        skills.isEmpty &&
        items.isEmpty &&
        checks.isEmpty) {
      throw const FormatException('RPG rules have no authored mechanics');
    }
    final thresholds = _list(data['xpThresholds'], 'XP thresholds', 50)
        .map((raw) => _number(raw, 'XP threshold', min: 1, max: rpgMaxXp))
        .toList();
    for (var i = 1; i < thresholds.length; i++) {
      if (thresholds[i] <= thresholds[i - 1]) {
        throw const FormatException('XP thresholds must strictly increase');
      }
    }
    final slots = <String>{};
    for (final item in items.values) {
      if (item.effects.keys.any((id) => !resources.containsKey(id))) {
        throw const FormatException('Unknown consumable resource');
      }
      final gear = item.equipment;
      if (gear != null) {
        slots.add(gear.slot);
        if (gear.minLevel > thresholds.length + 1 ||
            gear.skillBonuses.keys.any((id) => !skills.containsKey(id))) {
          throw const FormatException('Invalid equipment skill or level reference');
        }
      }
    }
    if (slots.length > 8) throw const FormatException('Too many equipment slots');
    for (final companion in companions.values) {
      if (companion.skillBonuses.keys.any((id) => !skills.containsKey(id))) {
        throw const FormatException('Unknown companion skill');
      }
    }
    final locations = scenario.locations.map((location) => location.id).toSet();
    for (final check in checks.values) {
      if (check.combat && (check.locationId == null || check.costs.isEmpty)) {
        throw const FormatException('Combat requires an authored location and resource cost');
      }
      if (!skills.containsKey(check.skill) ||
          check.minLevel > thresholds.length + 1 ||
          (check.locationId != null && !locations.contains(check.locationId)) ||
          check.costs.entries.any(
            (entry) =>
                !resources.containsKey(entry.key) ||
                entry.value > resources[entry.key]!.max,
          )) {
        throw const FormatException('Invalid check skill, location or cost');
      }
      for (final effect in [check.success, check.failure]) {
        if (effect.resources.keys.any((id) => !resources.containsKey(id)) ||
            effect.items.keys.any((id) => !items.containsKey(id))) {
          throw const FormatException('Unknown RPG outcome reference');
        }
      }
    }
    for (final recipe in recipes.values) {
      if ((recipe.locationId != null && !locations.contains(recipe.locationId)) ||
          recipe.minLevel > thresholds.length + 1 ||
          recipe.costs.entries.any((entry) =>
            !resources.containsKey(entry.key) || entry.value > resources[entry.key]!.max) ||
          [...recipe.ingredients.entries, ...recipe.outputs.entries].any((entry) =>
            !items.containsKey(entry.key) || entry.value > items[entry.key]!.maxQuantity)) {
        throw const FormatException('Invalid recipe reference or capacity');
      }
    }
    return RpgDefinition._(
      resources: resources,
      skills: skills,
      items: items,
      checks: checks,
      recipes: recipes,
      companions: companions,
      xpThresholds: List.unmodifiable(thresholds),
    );
  }
}

/// An exact local result, retained for replay and current-turn portrayal.
/// Deltas are the changes actually applied after costs and clamping.
final class RpgOutcome {
  RpgOutcome({
    required this.kind,
    required String id,
    required String label,
    required int revision,
    required int minute,
    required String evidenceId,
    Map<String, int> resourceDeltas = const {},
    Map<String, int> itemDeltas = const {},
    int xpGained = 0,
    this.text,
    this.roll,
    this.modifier,
    this.dc,
    this.total,
    this.success,
    String? assistantId,
  }) : assistantId = assistantId == null ? null : _id(assistantId, 'assistant ID'),
       id = _id(id, 'RPG outcome ID'),
       label = _text(label, 'RPG outcome label', 120),
       revision = _number(
         revision,
         'RPG outcome revision',
         min: 1,
         max: rpgMaxMinute,
       ),
       minute = _number(minute, 'RPG outcome minute', max: rpgMaxMinute),
       evidenceId = _text(evidenceId, 'RPG outcome evidence', 256),
       resourceDeltas = _values(
         resourceDeltas,
         'applied resource change',
         limit: 16,
         min: -rpgMaxValue,
         nonzero: true,
       ),
       itemDeltas = _values(
         itemDeltas,
         'applied item change',
         limit: 32,
         min: -rpgMaxValue,
         nonzero: true,
       ),
       xpGained = _number(xpGained, 'applied XP') {
    if (!evidenceId.startsWith('turn:') || evidenceId.length <= 5) {
      throw const FormatException('RPG result requires turn evidence');
    }
    if (this.assistantId != null &&
        (kind != RpgCommandKind.check || this.assistantId == 'player')) {
      throw const FormatException('Invalid assistance outcome');
    }
    final message = text;
    if (message != null) _text(message, 'RPG result text', 600);
    final die = roll;
    final bonus = modifier;
    final difficulty = dc;
    final sum = total;
    final passed = success;
    if (kind == RpgCommandKind.check) {
      if (die == null ||
          bonus == null ||
          difficulty == null ||
          sum == null ||
          passed == null ||
          die < 1 ||
          die > 20 ||
          bonus < -20 ||
          bonus > 20 ||
          difficulty < 1 ||
          difficulty > 40 ||
          sum != die + bonus ||
          passed != (sum >= difficulty)) {
        throw const FormatException('Invalid deterministic check result');
      }
    } else {
      if (die != null || bonus != null || difficulty != null ||
          sum != null || passed != null || xpGained != 0 || text != null) {
        throw const FormatException('Invalid deterministic item result');
      }
      if (kind == RpgCommandKind.useItem &&
          (this.itemDeltas.length != 1 || this.itemDeltas[id] != -1 ||
           this.resourceDeltas.isEmpty ||
           this.resourceDeltas.values.any((value) => value <= 0))) {
        throw const FormatException('Invalid consumable result');
      }
      if (kind == RpgCommandKind.craft &&
          (!this.itemDeltas.values.any((value) => value > 0) ||
           (!this.itemDeltas.values.any((value) => value < 0) &&
            this.resourceDeltas.isEmpty) ||
           this.resourceDeltas.values.any((value) => value >= 0))) {
        throw const FormatException('Invalid recipe result');
      }
      if ((kind == RpgCommandKind.equip || kind == RpgCommandKind.unequip ||
           kind == RpgCommandKind.recruit || kind == RpgCommandKind.dismiss) &&
          (this.itemDeltas.isNotEmpty || this.resourceDeltas.isNotEmpty)) {
        throw const FormatException('Equipment or party changes cannot grant or spend inventory or resources');
      }
    }
  }

  final RpgCommandKind kind;
  final String id, label, evidenceId;
  final int revision, minute, xpGained;
  final Map<String, int> resourceDeltas, itemDeltas;
  final String? text, assistantId;
  final int? roll, modifier, dc, total;
  final bool? success;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'id': id,
    'label': label,
    'revision': revision,
    'minute': minute,
    'evidenceId': evidenceId,
    'resourceDeltas': resourceDeltas,
    'itemDeltas': itemDeltas,
    'xpGained': xpGained,
    'text': ?text,
    'assistantId': ?assistantId,
    if (kind == RpgCommandKind.check) ...{
      'roll': roll,
      'modifier': modifier,
      'dc': dc,
      'total': total,
      'success': success,
    },
  };

  factory RpgOutcome.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'kind',
      'id',
      'label',
      'revision',
      'minute',
      'evidenceId',
      'resourceDeltas',
      'itemDeltas',
      'xpGained',
      'assistantId',
      'text',
      'roll',
      'modifier',
      'dc',
      'total',
      'success',
    });
    final command = RpgCommand.fromJson({
      'kind': data['kind'],
      'id': data['id'],
      if (data.containsKey('assistantId')) 'assistantId': data['assistantId'],
    });
    if (data['success'] != null && data['success'] is! bool) {
      throw const FormatException('Invalid RPG success flag');
    }
    final result = RpgOutcome(
      kind: command.kind,
      id: command.id,
      label: _text(data['label'], 'outcome label', 120),
      revision: _number(
        data['revision'],
        'outcome revision',
        min: 1,
        max: rpgMaxMinute,
      ),
      minute: _number(data['minute'], 'outcome minute', max: rpgMaxMinute),
      evidenceId: _text(data['evidenceId'], 'outcome evidence', 256),
      resourceDeltas: _values(
        data['resourceDeltas'],
        'applied resource change',
        limit: 16,
        min: -rpgMaxValue,
        nonzero: true,
      ),
      itemDeltas: _values(
        data['itemDeltas'],
        'applied item change',
        limit: 32,
        min: -rpgMaxValue,
        nonzero: true,
      ),
      xpGained: _number(data['xpGained'], 'applied XP'),
      text: data['text'] as String?,
      roll: data['roll'] as int?,
      modifier: data['modifier'] as int?,
      dc: data['dc'] as int?,
      total: data['total'] as int?,
      success: data['success'] as bool?,
      assistantId: command.assistantId,
    );
    if (canonicalJson(result.toJson()) != canonicalJson(data)) {
      throw const FormatException('Noncanonical RPG result');
    }
    return result;
  }
}

/// Optional branch-local projection. A revision-zero bootstrap is allowed;
/// a result always belongs to a committed positive revision and exact minute.
final class RpgState {
  RpgState({
    required int revision,
    required int minute,
    required Map<String, int> resources,
    required Map<String, int> inventory,
    int xp = 0,
    int level = 1,
    Map<String, int> attempts = const {},
    Map<String, String> equipped = const {},
    List<String> party = const [],
    this.lastOutcome,
  }) : revision = _number(revision, 'RPG revision', max: rpgMaxMinute),
       minute = _number(minute, 'RPG minute', max: rpgMaxMinute),
       resources = _values(resources, 'resource state', limit: 16),
       inventory = _values(inventory, 'inventory state', limit: 32),
       equipped = Map.unmodifiable({
         for (final entry in equipped.entries)
           _id(entry.key, 'equipment slot'): _id(entry.value, 'equipped item'),
       }),
       party = List.unmodifiable(party.map((id) => _id(id, 'party actor')).toList()..sort()),
       xp = _number(xp, 'XP', max: rpgMaxXp),
       level = _number(level, 'level', min: 1, max: 51),
       attempts = _values(
         attempts,
         'attempt state',
         limit: 64,
         min: 1,
         max: 10,
       ) {
    if (this.equipped.length > 8 ||
        this.equipped.values.toSet().length != this.equipped.length ||
        this.equipped.values.any((id) => this.inventory[id] != 1)) {
      throw const FormatException('Invalid equipped inventory');
    }
    if (this.party.length > rpgMaxParty ||
        this.party.toSet().length != this.party.length || this.party.contains('player')) {
      throw const FormatException('Invalid party roster');
    }
    final outcome = lastOutcome;
    if (outcome != null &&
        (outcome.revision != revision ||
            outcome.minute != minute ||
            outcome.xpGained > xp ||
            outcome.resourceDeltas.keys.any(
              (id) => !this.resources.containsKey(id),
            ) ||
            outcome.itemDeltas.keys.any(
              (id) => !this.inventory.containsKey(id),
            ))) {
      throw const FormatException('RPG outcome does not match its projection');
    }
    if (outcome == null &&
        (xp != 0 || level != 1 || this.attempts.isNotEmpty || this.equipped.isNotEmpty || this.party.isNotEmpty)) {
      throw const FormatException('Uninitialized RPG progression');
    }
  }

  static const schemaVersion = 1;
  final int revision, minute, xp, level;
  final Map<String, int> resources, inventory, attempts;
  final Map<String, String> equipped;
  final List<String> party;
  final RpgOutcome? lastOutcome;

  Map<String, Object?> toJson() => {
    'schema': schemaVersion,
    'revision': revision,
    'minute': minute,
    'resources': resources,
    'inventory': inventory,
    'xp': xp,
    'level': level,
    'attempts': attempts,
    if (equipped.isNotEmpty) 'equipped': equipped,
    if (party.isNotEmpty) 'party': party,
    if (lastOutcome != null) 'lastOutcome': lastOutcome!.toJson(),
  };

  factory RpgState.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'schema',
      'revision',
      'minute',
      'resources',
      'inventory',
      'xp',
      'level',
      'attempts',
      'equipped',
      'party',
      'lastOutcome',
    });
    if (data['schema'] != schemaVersion) {
      throw const FormatException('Unsupported RPG state schema');
    }
    final result = RpgState(
      revision: _number(data['revision'], 'RPG revision', max: rpgMaxMinute),
      minute: _number(data['minute'], 'RPG minute', max: rpgMaxMinute),
      resources: _values(data['resources'], 'resource state', limit: 16),
      inventory: _values(data['inventory'], 'inventory state', limit: 32),
      xp: _number(data['xp'], 'XP', max: rpgMaxXp),
      level: _number(data['level'], 'level', min: 1, max: 51),
      attempts: _values(
        data['attempts'],
        'attempt state',
        limit: 64,
        min: 1,
        max: 10,
      ),
      equipped: jsonObject(data['equipped'] ?? const {}).map(
        (slot, id) => MapEntry(slot, _id(id, 'equipped item'))),
      party: _list(data['party'], 'party', rpgMaxParty)
        .map((id) => _id(id, 'party actor')).toList(),
      lastOutcome: data['lastOutcome'] == null
          ? null
          : RpgOutcome.fromJson(data['lastOutcome']),
    );
    if (canonicalJson(result.toJson()) != canonicalJson(data)) {
      throw const FormatException('Noncanonical RPG state');
    }
    return result;
  }
}
