import 'json_value.dart';
import 'player_action.dart';
import 'scenario_definition.dart';
import 'world_state.dart';

/// Fixed, deterministic scope and portrayal for each experience. All timed
/// modes retain the same authored-deadline budget; ordinary autonomous work
/// differs without discarding due consequences or changing player agency.
final class ModePolicy {
  const ModePolicy._({
    required this.mode,
    required this.actorUpdates,
    required this.encounters,
    required this.goalActivations,
    required this.narratorActors,
    required this.dueEvents,
    required this.guidance,
  });

  final ExperienceMode mode;
  final int actorUpdates;
  final int encounters;
  final int goalActivations;
  final int narratorActors;
  final int dueEvents;
  final String guidance;

  factory ModePolicy.forMode(ExperienceMode mode) => switch (mode) {
    ExperienceMode.character => const ModePolicy._(
      mode: ExperienceMode.character,
      actorUpdates: 0,
      encounters: 0,
      goalActivations: 0,
      narratorActors: 1,
      dueEvents: 0,
      guidance:
          'Center the selected conversation partner, dialogue, and small '
          'observable reactions. Let the player set the pace. Keep unconfirmed '
          'characters and offscreen developments out of the exchange. Respect '
          'canonical events and never supply the player\'s choices, speech, '
          'thoughts, consent, or additional actions.',
    ),
    ExperienceMode.story => const ModePolicy._(
      mode: ExperienceMode.story,
      actorUpdates: 4,
      encounters: 2,
      goalActivations: 2,
      narratorActors: 4,
      dueEvents: 8,
      guidance:
          'Maintain scene continuity and story momentum through the '
          'player\'s actions, visible consequences, and optional narrative '
          'opportunities. Let scenes breathe and allow opportunities to be '
          'declined. Respect canonical events and never force a route or '
          'supply the player\'s choices, speech, thoughts, consent, or actions.',
    ),
    ExperienceMode.livingWorld => const ModePolicy._(
      mode: ExperienceMode.livingWorld,
      actorUpdates: 8,
      encounters: 4,
      goalActivations: 4,
      narratorActors: 4,
      dueEvents: 8,
      guidance:
          'Portray a world whose characters pursue their own authored '
          'activities and relationships. Show only observable developments '
          'and established reports; private offscreen state stays private. '
          'Respect canonical events, leave the player free to participate '
          'or ignore an opportunity, and never supply their choices, speech, '
          'thoughts, consent, or additional actions.',
    ),
  };
}

/// A directed authored route. A null origin explicitly permits departure
/// from an unknown starting location; it is not a wildcard for known places.
final class TravelLink {
  const TravelLink._({required this.from, required this.to});

  final String? from;
  final String to;

  String get key => canonicalJson([from, to]);

  Map<String, Object?> toJson() => {'from': from, 'to': to};
}

String _id(Object? value, String label) {
  final id = requireText(value, label);
  if (id.length > 512) throw FormatException('$label is too long');
  return id;
}

List<Object?> _list(Object? value, String label, int limit) {
  final values = requireList(value, label);
  if (values.length > limit) throw FormatException('Too many $label');
  return values;
}

void _knownFields(Map<String, Object?> data, Set<String> allowed) {
  if (data.keys.any((key) => !allowed.contains(key))) {
    throw const FormatException('Unknown experience policy field');
  }
}

/// Scenario-authored freedom constraints, separate from prose and the RPG
/// rulebook. Missing policy preserves existing commands and unrestricted
/// movement between known locations. This class never mutates a checkpoint.
final class ExperiencePolicy {
  ExperiencePolicy._({
    required this.scenarioId,
    required this.scenarioRevision,
    required Iterable<String> actorIds,
    required Iterable<String> locationIds,
    required Iterable<ExperienceMode> allowedModes,
    required Iterable<PlayerActionKind> allowedActions,
    required this.entryLocationId,
    required this.focusActorId,
    required Set<String>? allowedLocationIds,
    required List<TravelLink>? travelLinks,
  }) : _actorIds = Set.unmodifiable(actorIds),
       _locationIds = Set.unmodifiable(locationIds),
       allowedModes = Set.unmodifiable(allowedModes),
       allowedActions = Set.unmodifiable(allowedActions),
       allowedLocationIds = allowedLocationIds == null
           ? null
           : Set.unmodifiable(allowedLocationIds),
       travelLinks = travelLinks == null
           ? null
           : List.unmodifiable(travelLinks);

  final String scenarioId;
  final int scenarioRevision;
  final Set<String> _actorIds;
  final Set<String> _locationIds;
  final Set<ExperienceMode> allowedModes;
  final Set<PlayerActionKind> allowedActions;
  final String? entryLocationId;
  final String? focusActorId;
  final Set<String>? allowedLocationIds;
  final List<TravelLink>? travelLinks;

  factory ExperiencePolicy.fromScenario(ScenarioDefinition scenario) {
    final data = scenario.source.containsKey('experience')
        ? jsonObject(scenario.source['experience'])
        : const <String, Object?>{};
    _knownFields(data, {
      'allowedModes',
      'allowedActions',
      'entryLocationId',
      'focusActorId',
      'travelLinks',
      'allowedLocationIds',
    });
    final actorIds = scenario.actors.map((actor) => actor.id).toSet();
    final locationIds = scenario.locations
        .map((location) => location.id)
        .toSet();
    final modes = <ExperienceMode>{};
    if (data.containsKey('allowedModes')) {
      for (final raw in _list(
        data['allowedModes'],
        'allowed modes',
        ExperienceMode.values.length,
      )) {
        final name = requireText(raw, 'experience mode');
        final mode = ExperienceMode.values
            .where((value) => value.name == name)
            .firstOrNull;
        if (mode == null || !modes.add(mode)) {
          throw const FormatException('Unknown or duplicate experience mode');
        }
      }
      if (modes.isEmpty) {
        throw const FormatException('At least one experience mode is required');
      }
    } else {
      modes.addAll(ExperienceMode.values);
    }
    final actions = <PlayerActionKind>{};
    if (data.containsKey('allowedActions')) {
      for (final raw in _list(
        data['allowedActions'],
        'allowed actions',
        PlayerActionKind.values.length - 1,
      )) {
        final name = requireText(raw, 'allowed action');
        final action = PlayerActionKind.values
            .where((value) => value.name == name)
            .firstOrNull;
        if (action == null ||
            action == PlayerActionKind.opening ||
            !actions.add(action)) {
          throw const FormatException(
            'Unknown, duplicate, or reserved allowed action',
          );
        }
      }
    } else {
      actions.addAll(
        PlayerActionKind.values.where(
          (action) => !const {PlayerActionKind.opening, PlayerActionKind.think,
            PlayerActionKind.ooc, PlayerActionKind.mixed}.contains(action),
        ),
      );
    }

    final entry = data.containsKey('entryLocationId')
        ? _id(data['entryLocationId'], 'entry location')
        : null;
    final focus = data.containsKey('focusActorId')
        ? _id(data['focusActorId'], 'focus actor')
        : null;
    if (entry != null && !locationIds.contains(entry) ||
        focus != null && !actorIds.contains(focus)) {
      throw const FormatException(
        'Unknown experience entry location or focus NPC',
      );
    }
    Set<String>? destinations;
    if (data.containsKey('allowedLocationIds')) {
      destinations = <String>{};
      for (final raw in _list(
        data['allowedLocationIds'],
        'allowed locations',
        256,
      )) {
        final id = _id(raw, 'allowed location');
        if (!locationIds.contains(id) || !destinations.add(id)) {
          throw const FormatException('Unknown or duplicate allowed location');
        }
      }
      if (entry != null && !destinations.contains(entry)) {
        throw const FormatException(
          'Entry location is outside allowed destinations',
        );
      }
    }
    List<TravelLink>? links;
    if (data.containsKey('travelLinks')) {
      links = <TravelLink>[];
      final unique = <String>{};
      for (final raw in _list(data['travelLinks'], 'travel links', 512)) {
        final link = jsonObject(raw);
        _knownFields(link, {'from', 'to'});
        if (!link.containsKey('from') || !link.containsKey('to')) {
          throw const FormatException(
            'Travel links require explicit from and to',
          );
        }
        final from = link['from'] == null
            ? null
            : _id(link['from'], 'route origin');
        final to = _id(link['to'], 'route destination');
        final route = TravelLink._(from: from, to: to);
        if (from != null && !locationIds.contains(from) ||
            !locationIds.contains(to) ||
            (destinations != null && !destinations.contains(to)) ||
            !unique.add(route.key)) {
          throw const FormatException(
            'Invalid, duplicate, or disallowed travel link',
          );
        }
        links.add(route);
      }
    }
    return ExperiencePolicy._(
      scenarioId: scenario.id,
      scenarioRevision: scenario.revision,
      actorIds: actorIds,
      locationIds: locationIds,
      allowedModes: modes,
      allowedActions: actions,
      entryLocationId: entry,
      focusActorId: focus,
      allowedLocationIds: destinations,
      travelLinks: links,
    );
  }

  void validateMode(ExperienceMode mode) {
    if (!allowedModes.contains(mode)) {
      throw const FormatException('Experience mode is not allowed');
    }
  }

  ModePolicy modeLimits(ExperienceMode mode) {
    validateMode(mode);
    return ModePolicy.forMode(mode);
  }

  void _validateState(WorldState state) {
    if (state.scenarioId != scenarioId ||
        state.scenarioRevision != scenarioRevision) {
      throw const FormatException(
        'Experience policy does not match scenario revision',
      );
    }
    validateMode(state.mode);
  }

  /// Physical reachability remains CharacterEngine/reducer responsibility.
  /// An authored focus is portrayal/target scope, never proof of an encounter.
  /// Private inputs are conversation controls, not authored physical commands.
  Set<PlayerActionKind> get textInputKinds => {
    if (allowedActions.contains(PlayerActionKind.say)) PlayerActionKind.say,
    if (allowedActions.contains(PlayerActionKind.act)) PlayerActionKind.act,
    if (allowedActions.contains(PlayerActionKind.say) &&
        allowedActions.contains(PlayerActionKind.act)) PlayerActionKind.mixed,
    PlayerActionKind.think,
    PlayerActionKind.ooc,
  };

  void validateAction(WorldState state, PlayerAction action) {
    _validateState(state);
    // Genesis-only opening is checked by the action planner. Arc controls
    // are preferences, so disabling physical actions cannot lock them out.
    if (action.kind == PlayerActionKind.opening || action.arcChoice != null ||
        action.isPrivateInput) {
      return;
    }
    if (action.kind == PlayerActionKind.mixed
        ? !textInputKinds.contains(action.kind)
        : !allowedActions.contains(action.kind)) {
      throw const FormatException('Action is not allowed by this scenario');
    }
    final target = action.targetActorId;
    if (target != null &&
        (!_actorIds.contains(target) || !state.hasActor(target))) {
      throw const FormatException('Unknown experience dialogue target');
    }
    final focus = focusActorId;
    if (state.mode == ExperienceMode.character &&
        action.hasSpeech &&
        focus != null &&
        target != null &&
        target != focus) {
      throw const FormatException(
        'Dialogue target differs from the authored Character focus',
      );
    }
    if (action.kind == PlayerActionKind.move) {
      final destination = action.destinationId;
      if (destination == null ||
          !_locationIds.contains(destination) ||
          !state.locationIds.contains(destination) ||
          allowedLocationIds != null &&
              !allowedLocationIds!.contains(destination)) {
        throw const FormatException('Movement destination is not allowed');
      }
      final links = travelLinks;
      if (links != null &&
          !links.any(
            (link) =>
                link.from == state.actorLocations['player'] &&
                link.to == destination,
          )) {
        throw const FormatException(
          'No authored route connects these locations',
        );
      }
    }
  }

  /// Conversation/portrayal focus for Character Mode. A multi-character
  /// scenario without authored focus uses only an explicit current target.
  String? focusedActorId(WorldState state, PlayerAction action) {
    _validateState(state);
    if (state.mode != ExperienceMode.character) return null;
    final focus = focusActorId;
    if (focus != null) return focus;
    if (_actorIds.length == 1) return _actorIds.single;
    final target = action.targetActorId;
    return target != null && _actorIds.contains(target) ? target : null;
  }
}
