import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/local_turn_planner.dart';
import 'package:storyloom/v2/application/memory_engine.dart';
import 'package:storyloom/v2/application/relationship_engine.dart';
import 'package:storyloom/v2/application/timeline_repository.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/application/turn_orchestrator.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/narrative_models.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/rpg_models.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/social_models.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';
import 'package:storyloom/v2/infrastructure/sqlite_timeline_repository.dart';

typedef _Script = Stream<AiStreamEvent> Function(AiRequest, AiCancellation);

final class _Gateway implements AiGateway {
  final scripts = <_Script>[];
  final calls = <AiRequest>[];

  @override
  Stream<AiStreamEvent> generate(
    AiRequest request,
    AiCancellation cancellation,
  ) {
    calls.add(request);
    if (scripts.isEmpty) throw StateError('Unexpected model request');
    return scripts.removeAt(0)(request, cancellation);
  }

  @override
  Future<List<AiModel>> discover(
    AiProfile profile,
    AiCancellation cancellation,
  ) async => [];
}

_Script _reply(String text) => (_, _) async* {
  yield AiDelta(text);
  yield AiCompleted(
    text: text,
    usage: const AiUsage(totalTokens: 10),
    attempts: 1,
    estimatedInputTokens: 50,
  );
};

Matcher _failure(AiFailureKind kind) =>
    isA<AiFailure>().having((error) => error.kind, 'kind', kind);

ScenarioDefinition _scenario({
  String id = 'm9-rules',
  bool enabled = true,
  bool configured = true,
  Map<String, Object?>? experience,
  bool recipes = false,
  bool equipment = false,
  bool companions = false,
}) => ScenarioDefinition(
  id: id,
  revision: 1,
  title: 'The archive door',
  rating: AudienceRating.general,
  rpgEnabled: enabled,
  actors: [
    ScenarioEntity(
      id: 'guide',
      name: 'Ari',
      source: {
        'character': {
          'initialLocationId': 'hall',
          'public': {'description': 'An archive guide.'},
          'secrets': ['PRIVATE_NPC_SECRET'],
        },
      },
    ),
  ],
  locations: [
    ScenarioEntity(id: 'hall', name: 'Hall', source: {}),
    ScenarioEntity(id: 'vault', name: 'Vault', source: {}),
  ],
  source: {
    'experience':
        experience ??
        {
          'entryLocationId': 'hall',
          'travelLinks': [
            {'from': 'hall', 'to': 'vault'},
          ],
        },
    if (configured)
      'rpg': {
        'resources': [
          {'id': 'health', 'label': 'Health', 'initial': 5, 'max': 10},
          {'id': 'stamina', 'label': 'Stamina', 'initial': 10, 'max': 10},
        ],
        'skills': [
          {'id': 'craft', 'label': 'Craft', 'modifier': 4,
            if (equipment) 'levelBonusEvery': 1},
        ],
        'items': [
          {
            'id': 'tonic',
            'label': 'Tonic',
            'initial': 1,
            'maxQuantity': 5,
            'minutes': 1,
            'effects': {'health': 3},
          },
          if (equipment) {
            'id': 'tools', 'label': 'Archive tools', 'initial': 1, 'maxQuantity': 1,
            'equipment': {'slot': 'tool', 'skillBonuses': {'craft': 3}},
          },
        ],
        'checks': [
          {
            'id': 'unlock',
            'label': 'Open the archive lock',
            'skill': 'craft',
            'dc': 10,
            'minutes': 5,
            'locationId': 'hall',
            'costs': {'stamina': 3},
            'success': {
              'resources': {'health': 2},
              'items': {'tonic': 1},
              'facts': {'door_open': 'yes', if (companions) 'guide_agreed': 'yes'},
              'xp': 120,
              'text': 'The archive lock opens.',
            },
            'failure': {
              'resources': {'health': -1},
              'text': 'The lock remains closed.',
            },
          },
          if (companions) {
            'id': 'defend', 'label': 'Defend the archive', 'skill': 'craft',
            'dc': 14, 'minutes': 5, 'locationId': 'hall', 'combat': true,
            'allowSupport': true, 'costs': {'stamina': 2},
            'requiresFacts': {'door_open': 'yes'},
            'success': {'facts': {'archive_safe': 'yes'}, 'xp': 30,
              'text': 'The threat is repelled.'},
            'failure': {'resources': {'health': -2}, 'text': 'The defense falters.'},
          },
          if (companions) {
            'id': 'secure', 'label': 'Secure the hall', 'skill': 'craft',
            'dc': 10, 'minutes': 5, 'locationId': 'hall', 'combat': true,
            'allowSupport': true, 'costs': {'stamina': 1},
            'requiresFacts': {'archive_safe': 'yes'},
          },
          {
            'id': 'hidden-check',
            'label': 'UNREVEALED_CHECK_LABEL',
            'skill': 'craft',
            'dc': 40,
            'minutes': 5,
            'locationId': 'vault',
            'requiresFacts': {
              'PRIVATE_PREREQUISITE': 'PRIVATE_PREREQUISITE_VALUE',
            },
            'success': {'text': 'UNREVEALED_REWARD_TEXT'},
            'failure': {'text': 'UNREVEALED_FAILURE_TEXT'},
          },
        ],
        if (recipes) 'recipes': [
          {'id': 'supply', 'label': 'Prepare tonic', 'minutes': 3,
            'locationId': 'hall', 'costs': {'stamina': 2}, 'outputs': {'tonic': 1}},
        ],
        if (companions) 'companions': [
          {'actorId': 'guide', 'requiresFacts': {'guide_agreed': 'yes'},
            'skillBonuses': {'craft': 3}},
        ],
        'xpThresholds': [50, 100, 250],
      },
    'narrativeArcs': [
      {
        'id': 'archive',
        'kind': 'discovery',
        'publicTitle': 'The archive',
        'publicResolution': 'The archive is accessible.',
        'steps': [
          {
            'id': 'door',
            'publicHint': 'You may investigate the archive door.',
            'completeWhen': [
              {'kind': 'factEquals', 'key': 'door_open', 'value': 'yes'},
            ],
          },
        ],
      },
    ],
  },
);

void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfi;
  final profile = AiProfile(
    id: 'test',
    provider: AiProvider.openRouter,
    model: 'openrouter/free',
    freeOnly: true,
    supportsJson: true,
  );
  final scenario = _scenario();
  late Directory temp;
  late String databasePath;
  late SqliteTimelineRepository repo;
  late _Gateway gateway;
  late TurnOrchestrator engine;

  void configure() {
    gateway = _Gateway();
    engine = TurnOrchestrator(timelines: repo, journal: repo, gateway: gateway);
  }

  TurnIntent intent(
    String id,
    int revision,
    PlayerAction action, {
    String timeline = 'game',
    bool extract = false,
    int budget = 8000,
  }) => TurnIntent(
    requestId: id,
    sourceId: timeline,
    expectedHead: revision,
    action: action,
    profile: profile,
    extractObservations: extract,
    inputTokenBudget: budget,
  );

  Future<TurnOutcome> start() async {
    gateway.scripts.add(_reply('The archive door stands ahead.'));
    return engine.submit(intent('opening', 0, PlayerAction.opening()));
  }

  Future<void> reopen() async {
    await repo.close();
    repo = await SqliteTimelineRepository.open(
      factory: factory,
      path: databasePath,
    );
    configure();
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('storyloom-m9-');
    databasePath = p.join(temp.path, SqliteTimelineRepository.databaseName);
    repo = await SqliteTimelineRepository.open(
      factory: factory,
      path: databasePath,
    );
    configure();
    await repo.create(
      timelineId: 'game',
      scenario: scenario,
      mode: ExperienceMode.story,
      playerName: 'Player',
      randomSeed: 1,
    );
  });

  tearDown(() async {
    await repo.close();
    await temp.delete(recursive: true);
  });

  test('voluntary party and staged encounter commit, replay and restore without extra model calls', () async {
    final authored = _scenario(id: 'party-fixture', companions: true);
    await repo.create(timelineId: 'party', scenario: authored, mode: ExperienceMode.story,
      playerName: 'Player', randomSeed: 1);
    gateway.scripts.add(_reply('The archive stands ahead.'));
    await engine.submit(intent('party-open', 0, PlayerAction.opening(), timeline: 'party'));
    await expectLater(engine.submit(intent('too-early', 1, PlayerAction.recruit('guide'), timeline: 'party')),
      throwsFormatException);
    expect(gateway.calls, hasLength(1));
    gateway.scripts.add(_reply('The archive opens, and Ari offers to cooperate.'));
    await engine.submit(intent('party-unlock', 1, PlayerAction.check('unlock'), timeline: 'party'));
    gateway.scripts.add(_reply('Ari confirms the agreement.'));
    final joined = await engine.submit(intent('party-join', 2, PlayerAction.recruit('guide'), timeline: 'party'));
    expect(joined.state.rpg!.party, ['guide']);
    await expectLater(engine.submit(intent('skip-stage', 3, PlayerAction.check('secure'), timeline: 'party')),
      throwsFormatException);
    gateway.scripts.add(_reply('Ari assists as the threat is repelled.'));
    final action = PlayerAction.check('defend', assistantId: 'guide');
    final defended = await engine.submit(intent('party-defend', 3, action, timeline: 'party'));
    expect(defended.state.rpg!.lastOutcome!.assistantId, 'guide');
    expect(defended.state.rpg!.lastOutcome!.modifier, 7);
    expect(defended.state.facts['archive_safe'], 'yes');
    expect(defended.state.rpg!.resources['stamina'], 5);
    expect(gateway.calls, hasLength(4));
    final prompt = decodeObject(gateway.calls.last.messages.last.text);
    expect((prompt['rpg'] as Map)['combatEncounter'], isTrue);
    expect(((prompt['rpg'] as Map)['outcome'] as Map)['assistantId'], 'guide');
    final snapshot = canonicalJson(defended.state.toJson());
    final backup = await repo.backups.exportAdventure('party');
    final restored = await repo.backups.restore(backup, newAdventureId: 'party-copy');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()), snapshot);
    await repo.fork(parentId: 'party', revision: 2, newTimelineId: 'solo');
    expect((await repo.head('solo')).state.rpg!.party, isEmpty);
    await reopen();
    expect(canonicalJson((await repo.loadAt('party', 4)).toJson()), snapshot);
    expect((await repo.history('party')).last.playerAction!.rpgCommand!.assistantId, 'guide');
    expect(gateway.calls, isEmpty);
  });

  test('equipment and progression survive branch-local replay and portable restore', () async {
    final authored = _scenario(id: 'gear-fixture', equipment: true);
    await repo.create(timelineId: 'gear', scenario: authored, mode: ExperienceMode.story,
      playerName: 'Player', randomSeed: 1);
    gateway.scripts.add(_reply('The archive stands ahead.'));
    await engine.submit(intent('gear-open', 0, PlayerAction.opening(), timeline: 'gear'));
    gateway.scripts.add(_reply('You equip the archive tools.'));
    final equipped = await engine.submit(intent('gear-equip', 1, PlayerAction.equip('tools'), timeline: 'gear'));
    expect(equipped.state.rpg!.equipped, {'tool': 'tools'});
    expect(equipped.state.randomState, 1);
    gateway.scripts.add(_reply('The archive lock opens.'));
    final checked = await engine.submit(intent('gear-check', 2, PlayerAction.check('unlock'), timeline: 'gear'));
    expect(checked.state.rpg!.lastOutcome!.modifier, 7);
    expect(checked.state.rpg!.level, 3);
    expect(checked.state.rpg!.xp, 120);
    final snapshot = canonicalJson(checked.state.toJson());
    final backup = await repo.backups.exportAdventure('gear');
    final restored = await repo.backups.restore(backup, newAdventureId: 'gear-copy');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()), snapshot);
    await repo.fork(parentId: 'gear', revision: 1, newTimelineId: 'without-tools');
    expect((await repo.head('without-tools')).state.rpg!.equipped, isEmpty);
    await reopen();
    expect(canonicalJson((await repo.loadAt('gear', 3)).toJson()), snapshot);
    expect(gateway.calls, isEmpty);
  });

  test('recipe turn commits atomically and survives portable backup and replay', () async {
    final authored = _scenario(id: 'recipe-fixture', recipes: true);
    await repo.create(timelineId: 'recipe', scenario: authored, mode: ExperienceMode.story,
      playerName: 'Player', randomSeed: 7);
    gateway.scripts.add(_reply('A supply counter.'));
    final opened = await engine.submit(intent('recipe-open', 0, PlayerAction.opening(), timeline: 'recipe'));
    gateway.scripts.add(_reply('You prepare one tonic.'));
    final action = PlayerAction.craft('supply');
    final crafted = await engine.submit(intent('recipe-craft', 1, action, timeline: 'recipe'));
    expect(crafted.state.rpg!.resources['stamina'], 8);
    expect(crafted.state.rpg!.inventory['tonic'], 2);
    expect(crafted.state.randomState, opened.state.randomState);
    expect(crafted.state.minute, 3);
    expect(crafted.turn.playerAction!.rpgCommand!.kind, RpgCommandKind.craft);
    final snapshot = canonicalJson(crafted.state.toJson());
    final backup = await repo.backups.exportAdventure('recipe');
    final restored = await repo.backups.restore(backup, newAdventureId: 'recipe-copy');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()), snapshot);
    await reopen();
    expect(canonicalJson((await repo.loadAt('recipe', 2)).toJson()), snapshot);
    expect((await repo.history('recipe')).last.playerAction!.rpgCommand!.id, 'supply');
    expect(gateway.calls, isEmpty);
  });

  test('a first RPG turn atomically initializes rules and resolves one authored action', () async {
    final genesis = (await repo.head('game')).state;
    expect(genesis.rpg, isNull);
    expect(genesis.actorLocations['player'], isNull);
    expect(genesis.toJson().containsKey('rpg'), isFalse);
    gateway.scripts.add(_reply('The archive lock opens.'));
    final result = await engine.submit(
      intent('first-check', 0, PlayerAction.check('unlock')),
    );
    final state = result.state.rpg!;
    expect(result.state.minute, 5);
    expect(result.state.actorLocations['player'], 'hall');
    expect(state.revision, 1);
    expect(state.lastOutcome?.roll, 8);
    expect(state.lastOutcome?.total, 12);
    expect(state.lastOutcome?.success, isTrue);
    expect(state.resources, {'health': 7, 'stamina': 7});
    expect(state.inventory, {'tonic': 2});
    expect(state.xp, 120);
    expect(state.level, 3);
    expect(result.state.randomState, 16807);
    expect(
      result.turn.events.where((event) => event.kind == WorldEventKind.setRpg),
      hasLength(2),
    );
    expect(gateway.calls, hasLength(1));
    expect(
      canonicalJson((await repo.loadAt('game', 0)).toJson()),
      canonicalJson(genesis.toJson()),
    );
    expect(
      canonicalJson((await repo.loadAt('game', 1)).toJson()),
      canonicalJson(result.state.toJson()),
    );
  });

  test('failed narration spends no resources or RNG; explicit retry and duplicate use one roll', () async {
    final opening = await start();
    final snapshot = canonicalJson(opening.state.toJson());
    final request = intent('roll-retry', 1, PlayerAction.check('unlock'));
    gateway.scripts.add((_, _) async* {
      yield const AiDelta('An unfinished consequence.');
      throw const AiFailure(AiFailureKind.network);
    });
    await expectLater(
      engine.submit(request),
      throwsA(_failure(AiFailureKind.network)),
    );
    final failedContext = jsonObject(
      decodeObject(gateway.calls.last.messages.last.text)['rpg'],
    );
    expect(canonicalJson((await repo.head('game')).state.toJson()), snapshot);
    expect((await repo.lookup('roll-retry'))?.status, TurnStatus.failed);
    gateway.scripts.add(_reply('The archive lock opens.'));
    final accepted = await engine.submit(request, retry: true);
    final acceptedContext = jsonObject(
      decodeObject(gateway.calls.last.messages.last.text)['rpg'],
    );
    expect(canonicalJson(acceptedContext), canonicalJson(failedContext));
    expect(accepted.state.rpg?.attempts, {'unlock': 1});
    expect(accepted.state.randomState, 16807);
    final count = gateway.calls.length;
    final duplicate = await engine.submit(request);
    expect(duplicate.alreadyCommitted, isTrue);
    expect(
      canonicalJson(duplicate.state.toJson()),
      canonicalJson(accepted.state.toJson()),
    );
    expect(gateway.calls, hasLength(count));
    expect((await repo.lookup('roll-retry'))?.attempt, 2);
  });

  test('cancel, restart, replay and forks preserve independent resources and random streams', () async {
    final opening = await start();
    final snapshot = canonicalJson(opening.state.toJson());
    final request = intent('cancel-roll', 1, PlayerAction.check('unlock'));
    gateway.scripts.add(_reply('A discarded draft.'));
    await expectLater(
      engine.submit(request, onDraft: (_) => engine.cancel('cancel-roll')),
      throwsA(_failure(AiFailureKind.cancelled)),
    );
    expect(canonicalJson((await repo.head('game')).state.toJson()), snapshot);
    await reopen();
    expect((await repo.lookup('cancel-roll'))?.status, TurnStatus.cancelled);
    gateway.scripts.add(_reply('The archive lock opens.'));
    final accepted = await engine.submit(request, retry: true);
    await repo.fork(parentId: 'game', revision: 1, newTimelineId: 'branch');
    gateway.scripts.addAll([
      _reply('You pause.'),
      _reply('The lock opens on this branch.'),
    ]);
    final waited = await engine.submit(
      intent('branch-wait', 1, PlayerAction.wait(2), timeline: 'branch'),
    );
    expect(waited.state.randomState, 1);
    final branch = await engine.submit(
      intent(
        'branch-roll',
        2,
        PlayerAction.check('unlock'),
        timeline: 'branch',
      ),
    );
    expect(
      branch.state.rpg?.lastOutcome?.roll,
      accepted.state.rpg?.lastOutcome?.roll,
    );
    expect(branch.state.randomState, accepted.state.randomState);
    gateway.scripts.add(_reply('The tonic restores your health.'));
    final consumed = await engine.submit(
      intent(
        'branch-tonic',
        3,
        PlayerAction.useItem('tonic'),
        timeline: 'branch',
      ),
    );
    expect(consumed.state.rpg?.inventory['tonic'], 1);
    expect(consumed.state.rpg?.resources['health'], 10);
    expect(consumed.state.randomState, branch.state.randomState);
    expect((await repo.head('game')).state.rpg?.inventory['tonic'], 2);
    final parentSnapshot = canonicalJson(accepted.state.toJson());
    final childSnapshot = canonicalJson(consumed.state.toJson());
    await reopen();
    expect(
      canonicalJson((await repo.loadAt('game', 2)).toJson()),
      parentSnapshot,
    );
    expect(
      canonicalJson((await repo.loadAt('branch', 4)).toJson()),
      childSnapshot,
    );
    expect(gateway.calls, isEmpty);
  });

  test('current outcome is mandatory context, resolves M8 facts and reveals no future rulebook', () async {
    await start();
    gateway.scripts.add(_reply('The archive lock opens.'));
    final result = await engine.submit(
      intent('visible-check', 1, PlayerAction.check('unlock')),
    );
    expect(result.state.narrative?.arcs['archive']?.status, ArcStatus.resolved);
    final request = gateway.calls.last;
    final prompt = request.messages.map((message) => message.text).join('\n');
    for (final hidden in [
      'PRIVATE_NPC_SECRET',
      'PRIVATE_PREREQUISITE',
      'UNREVEALED_CHECK_LABEL',
      'UNREVEALED_REWARD_TEXT',
      'UNREVEALED_FAILURE_TEXT',
    ]) {
      expect(prompt, isNot(contains(hidden)));
    }
    expect(prompt, contains('The archive lock opens.'));
    expect(prompt, contains('The archive is accessible.'));
    final mechanics = jsonObject(
      decodeObject(request.messages.last.text)['rpg'],
    );
    expect(mechanics['status'], 'active');
    expect(canonicalJson(mechanics), contains('"roll":8'));
    expect(canonicalJson(mechanics), contains('"total":12'));
    final state = canonicalJson(result.state.toJson());
    await expectLater(
      engine.submit(
        intent('tiny-budget', 2, PlayerAction.useItem('tonic'), budget: 1),
      ),
      throwsA(_failure(AiFailureKind.budget)),
    );
    expect(canonicalJson((await repo.head('game')).state.toJson()), state);
    expect(gateway.calls, hasLength(2));
    gateway.scripts.add(_reply('A quiet pause.'));
    await engine.submit(intent('after-outcome', 2, PlayerAction.wait(1)));
    final later = jsonObject(
      decodeObject(gateway.calls.last.messages.last.text)['rpg'],
    );
    expect(canonicalJson(later), isNot(contains('"roll"')));
  });

  test('invalid RPG intent and spent one-shot checks fail before another model call', () async {
    await start();
    for (final (id, action) in [
      ('unknown-check', PlayerAction.check('missing')),
      ('unknown-item', PlayerAction.useItem('missing')),
      ('remote-check', PlayerAction.check('hidden-check')),
    ]) {
      await expectLater(
        engine.submit(intent(id, 1, action)),
        throwsFormatException,
      );
      expect((await repo.head('game')).revision, 1);
    }
    expect(gateway.calls, hasLength(1));
    gateway.scripts.add(_reply('The archive lock opens.'));
    await engine.submit(intent('one-check', 1, PlayerAction.check('unlock')));
    await expectLater(
      engine.submit(intent('spent-check', 2, PlayerAction.check('unlock'))),
      throwsFormatException,
    );
    expect(gateway.calls, hasLength(2));
    expect((await repo.head('game')).state.rpg?.attempts['unlock'], 1);
    for (final enabled in [false, true]) {
      final id = 'unconfigured-$enabled';
      await repo.create(
        timelineId: id,
        scenario: _scenario(id: id, enabled: enabled, configured: false),
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
      );
      await expectLater(
        engine.submit(
          intent('check-$id', 0, PlayerAction.check('unlock'), timeline: id),
        ),
        throwsFormatException,
      );
      expect((await repo.head(id)).state.rpg, isNull);
    }
    expect(gateway.calls, hasLength(2));
  });

  test('model observations cannot supply RPG patches and failed extraction rolls back the whole turn', () async {
    final opening = await start();
    gateway.scripts.addAll([
      _reply('The archive lock opens.'),
      _reply('{"observations":[],"rpg":{"xp":999999,"roll":20}}'),
    ]);
    await expectLater(
      engine.submit(
        intent(
          'bad-extraction',
          1,
          PlayerAction.check('unlock'),
          extract: true,
        ),
      ),
      throwsFormatException,
    );
    expect(
      canonicalJson((await repo.head('game')).state.toJson()),
      canonicalJson(opening.state.toJson()),
    );
    expect((await repo.lookup('bad-extraction'))?.status, TurnStatus.failed);
    expect(gateway.calls, hasLength(3));
  });

  test('SQLite rejects missing, forged, reordered or appended RPG effects and raw bypasses', () async {
    final opening = await start();
    final snapshot = canonicalJson(opening.state.toJson());
    final action = PlayerAction.check('unlock');
    for (final variation in [
      'omit-rng',
      'forge-rng',
      'omit-state',
      'reorder',
      'append',
      'forge-outcome',
    ]) {
      final id = 'forged-$variation';
      final plan = const LocalTurnPlanner().plan(
        scenario: scenario,
        before: opening.state,
        action: action,
        revision: 2,
        requestId: id,
      );
      final events = plan.events.toList();
      final rollIndex = events.indexWhere(
        (event) => event.kind == WorldEventKind.setRandomState,
      );
      final stateIndex = events.indexWhere(
        (event) => event.kind == WorldEventKind.setRpg,
      );
      switch (variation) {
        case 'omit-rng':
          events.removeAt(rollIndex);
        case 'forge-rng':
          events[rollIndex] = WorldEvent.setRandomState(2);
        case 'omit-state':
          events.removeAt(stateIndex);
        case 'reorder':
          final temporary = events[rollIndex];
          events[rollIndex] = events[stateIndex];
          events[stateIndex] = temporary;
        case 'append':
          events.add(WorldEvent.setRandomState(2));
        case 'forge-outcome':
          final data = Map<String, Object?>.from(events[stateIndex].data);
          data['xp'] = 121; // A structurally valid, unauthorized extra reward.
          events[stateIndex] = WorldEvent.setRpg(RpgState.fromJson(data));
      }
      await expectLater(
        repo.commit(
          TurnCommit(
            timelineId: 'game',
            requestId: id,
            expectedRevision: 1,
            action: action.text,
            playerAction: action,
            narration: 'Untrusted mechanical effects.',
            events: events,
          ),
        ),
        throwsFormatException,
        reason: variation,
      );
      expect(canonicalJson((await repo.head('game')).state.toJson()), snapshot);
    }
    for (final (id, event) in [
      ('raw-rng', WorldEvent.setRandomState(7)),
      (
        'raw-reward',
        WorldEvent.setFact(
          'PRIVATE_PREREQUISITE',
          'PRIVATE_PREREQUISITE_VALUE',
        ),
      ),
      ('raw-move', WorldEvent.moveActor('player', 'vault')),
    ]) {
      await expectLater(
        repo.commit(
          TurnCommit(
            timelineId: 'game',
            requestId: id,
            expectedRevision: 1,
            action: 'Raw bypass',
            narration: 'Untrusted.',
            events: [event],
          ),
        ),
        throwsFormatException,
      );
    }
    expect(canonicalJson((await repo.head('game')).state.toJson()), snapshot);
    expect(await repo.history('game'), hasLength(1));
    expect(gateway.calls, hasLength(1));
  });

  test('new rulebooks reject invalid creation and enforce allowed actions at the storage boundary', () async {
    await expectLater(
      repo.create(
        timelineId: 'bad-opt-in',
        scenario: _scenario(id: 'bad-opt-in', enabled: false),
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
      ),
      throwsFormatException,
    );
    final focused = _scenario(
      id: 'focused-only',
      configured: false,
      experience: {
        'allowedModes': ['character'],
        'allowedActions': ['say'],
        'entryLocationId': 'hall',
        'focusActorId': 'guide',
      },
    );
    await expectLater(
      repo.create(
        timelineId: 'wrong-mode',
        scenario: focused,
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
      ),
      throwsFormatException,
    );
    expect(await repo.list(), hasLength(1));
    await repo.create(
      timelineId: 'focused',
      scenario: focused,
      mode: ExperienceMode.character,
      playerName: 'Player',
      randomSeed: 1,
    );
    final action = PlayerAction.move('vault');
    await expectLater(
      engine.submit(intent('forbidden-move', 0, action, timeline: 'focused')),
      throwsFormatException,
    );
    await expectLater(
      repo.commit(
        TurnCommit(
          timelineId: 'focused',
          requestId: 'raw-before-init',
          expectedRevision: 0,
          action: 'Raw move',
          narration: 'Untrusted.',
          events: [WorldEvent.moveActor('player', 'vault')],
        ),
      ),
      throwsFormatException,
    );
    expect((await repo.head('focused')).revision, 0);
    expect((await repo.head('focused')).state.actorLocations['player'], isNull);
    expect(gateway.calls, isEmpty);
  });

  test(
    'local memory curation remains available before the first mechanical turn',
    () async {
      final genesis = (await repo.head('game')).state;
      final memory = const MemoryEngine().curate(
        state: genesis,
        id: 'player-note',
        ownerId: 'player',
        text: 'I prefer patient investigation.',
        subject: 'approach',
        value: 'patient',
        evidenceId: 'curation:player-note',
        revision: 1,
        pinned: true,
      );
      final curated = await repo.commit(
        TurnCommit(
          timelineId: 'game',
          requestId: 'curation',
          expectedRevision: 0,
          action: 'Pin a preference',
          narration: 'Preference recorded.',
          events: [memory],
        ),
      );
      expect(curated.state.minute, 0);
      expect(curated.state.rpg, isNull);
      expect(curated.state.actorLocations['player'], isNull);
      gateway.scripts.add(_reply('The archive lock opens.'));
      final result = await engine.submit(
        intent('after-curation', 1, PlayerAction.check('unlock')),
      );
      expect(result.state.actorLocations['player'], 'hall');
      expect(result.state.rpg?.lastOutcome?.roll, 8);
      expect(result.state.memories['player-note']?.pinned, isTrue);
      expect(gateway.calls, hasLength(1));
    },
  );

  test(
    'SQLite rejects an appended NPC encounter in a focused Character turn',
    () async {
      final template = _scenario(
        id: 'focused-social',
        enabled: false,
        configured: false,
        experience: {'entryLocationId': 'hall', 'focusActorId': 'guide'},
      );
      final focused = ScenarioDefinition(
        id: template.id,
        revision: 1,
        title: template.title,
        rating: template.rating,
        rpgEnabled: false,
        locations: template.locations,
        source: template.source,
        actors: [
          ...template.actors,
          ScenarioEntity(
            id: 'helper',
            name: 'Bo',
            source: {
              'character': {'initialLocationId': 'hall'},
            },
          ),
        ],
      );
      await repo.create(
        timelineId: 'focused-social',
        scenario: focused,
        mode: ExperienceMode.character,
        playerName: 'Player',
        randomSeed: 1,
      );
      gateway.scripts.add(_reply('Ari listens quietly.'));
      final opening = await engine.submit(
        intent(
          'focused-start',
          0,
          PlayerAction.opening(),
          timeline: 'focused-social',
        ),
      );
      final action = PlayerAction.wait(1);
      const id = 'appended-encounter';
      final plan = const LocalTurnPlanner().plan(
        scenario: focused,
        before: opening.state,
        action: action,
        revision: 2,
        requestId: id,
      );
      final encounter = const RelationshipEngine().interaction(
        focused,
        plan.state,
        from: 'guide',
        to: 'helper',
        signal: SocialSignal.conversation,
        revision: 2,
        evidenceId: 'turn:$id',
      );
      await expectLater(
        repo.commit(
          TurnCommit(
            timelineId: 'focused-social',
            requestId: id,
            expectedRevision: 1,
            action: action.text,
            playerAction: action,
            narration: 'An unplanned encounter.',
            events: [...plan.events, encounter],
          ),
        ),
        throwsFormatException,
      );
      expect(
        canonicalJson((await repo.head('focused-social')).state.toJson()),
        canonicalJson(opening.state.toJson()),
      );
      expect(await repo.history('focused-social'), hasLength(1));
      expect(gateway.calls, hasLength(1));
    },
  );

  test('all sixteen legacy scenarios retain absent mechanics and their original source', () async {
    final scenarios = LegacyScenarioCatalog().load();
    expect(scenarios, hasLength(16));
    for (var index = 0; index < scenarios.length; index++) {
      final legacy = scenarios[index];
      final source = canonicalJson(legacy.toJson());
      final id = 'legacy-$index';
      await repo.create(
        timelineId: id,
        scenario: legacy,
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
        adultOptIn: legacy.rating == AudienceRating.mature,
      );
      gateway.scripts.add(_reply('A preserved opening.'));
      final result = await engine.submit(
        intent('start-$id', 0, PlayerAction.opening(), timeline: id),
      );
      expect(result.state.rpg, isNull);
      expect(result.state.randomState, 1);
      expect(result.state.toJson().containsKey('rpg'), isFalse);
      expect(
        result.turn.events.any((event) => event.kind == WorldEventKind.setRpg),
        isFalse,
      );
      expect(canonicalJson((await repo.scenarioFor(id)).toJson()), source);
    }
    expect(gateway.calls, hasLength(16));
  });
}
