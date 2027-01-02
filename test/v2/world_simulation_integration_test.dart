import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/local_turn_planner.dart';
import 'package:storyyou/v2/application/story_continuity.dart';
import 'package:storyyou/v2/application/timeline_repository.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/application/turn_orchestrator.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/narrative_models.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/domain/world_records.dart';
import 'package:storyyou/v2/infrastructure/sqlite_timeline_repository.dart';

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

AiCompleted _completed(String text) => AiCompleted(
  text: text,
  usage: const AiUsage(totalTokens: 10),
  attempts: 1,
  estimatedInputTokens: 50,
);

_Script _reply(String text) => (_, _) async* {
  yield AiDelta(text);
  yield _completed(text);
};

Matcher _failure(AiFailureKind kind) =>
    isA<AiFailure>().having((error) => error.kind, 'kind', kind);

ScenarioDefinition _scenario() => ScenarioDefinition(
  id: 'world-integration',
  revision: 1,
  title: 'Clockwork hall',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: [
    ScenarioEntity(
      id: 'ari',
      name: 'Ari',
      source: {
        'character': {
          'initialLocationId': 'hall',
          'public': {'description': 'A local guide.'},
        },
      },
    ),
    ScenarioEntity(
      id: 'bo',
      name: 'Bo',
      source: {
        'character': {
          'initialLocationId': 'vault',
          'public': {'description': 'A librarian.'},
          'secrets': ['PRIVATE_CHARACTER_SECRET'],
          'goals': [
            {
              'id': 'catalogue',
              'objective': 'PUBLIC_GOAL_ONLY_WHEN_PRESENT',
              'priority': 50,
              'public': true,
              'activity': 'work',
            },
          ],
        },
      },
    ),
  ],
  locations: [
    ScenarioEntity(id: 'hall', name: 'Hall', source: {}),
    ScenarioEntity(id: 'vault', name: 'Vault', source: {}),
  ],
  source: {
    'rules': 'Respect the player.',
    'worldSimulation': {
      'timedEvents': [
        {
          'id': 'hidden-shift',
          'dueMinute': 10,
          'facts': {'vault_code': 'PRIVATE_CANONICAL_VALUE'},
          'activities': [
            {'actorId': 'bo', 'activity': 'work'},
          ],
          'publicNotice': 'PRIVATE_DEVELOPMENT_TEXT',
          'witnessLocationId': 'vault',
        },
        {
          'id': 'bell',
          'dueMinute': 15,
          'facts': {'bell_rung': 'yes'},
          'publicNotice': 'The hall bell rings.',
          'witnessLocationId': 'hall',
        },
        {
          'id': 'late-market',
          'dueMinute': 60,
          'facts': {'market_closed': 'yes'},
          'publicNotice': 'The market closes.',
        },
      ],
    },
    'narrativeArcs': [
      {
        'id': 'bell',
        'kind': 'discovery',
        'publicTitle': 'The bell',
        'publicResolution': 'The bell has rung.',
        'outcomeRevealWhen': [
          {'kind': 'playerAt', 'key': 'hall'},
        ],
        'steps': [
          {
            'id': 'listen',
            'publicHint': 'You may listen for the hall bell.',
            'completeWhen': [
              {'kind': 'factEquals', 'key': 'bell_rung', 'value': 'yes'},
            ],
          },
        ],
      },
      {
        'id': 'vault-route',
        'kind': 'conflict',
        'activateWhen': [
          {
            'kind': 'factEquals',
            'key': 'vault_code',
            'value': 'PRIVATE_CANONICAL_VALUE',
          },
        ],
        'steps': [
          {
            'id': 'private-step',
            'publicHint': 'PRIVATE_FUTURE_HOOK',
            'completeWhen': [
              {'kind': 'factEquals', 'key': 'vault_finished', 'value': 'yes'},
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
    id: 'test-free',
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
    String timeline = 'world',
    bool extract = false,
  }) => TurnIntent(
    requestId: id,
    sourceId: timeline,
    expectedHead: revision,
    action: action,
    profile: profile,
    extractObservations: extract,
  );

  Future<TurnOutcome> start() async {
    gateway.scripts.addAll([
      _reply('A quiet beginning.'),
      _reply('You enter the hall.'),
    ]);
    final opening = await engine.submit(
      intent('opening', 0, PlayerAction.opening()),
    );
    expect(opening.state.minute, 0);
    expect(opening.state.simulation, isNull);
    expect(opening.state.scheduled, isEmpty);
    return engine.submit(intent('arrive', 1, PlayerAction.move('hall')));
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
    temp = await Directory.systemTemp.createTemp('storyloom-m7-integration-');
    databasePath = p.join(temp.path, SqliteTimelineRepository.databaseName);
    repo = await SqliteTimelineRepository.open(
      factory: factory,
      path: databasePath,
    );
    configure();
    await repo.create(
      timelineId: 'world',
      scenario: scenario,
      mode: ExperienceMode.livingWorld,
      playerName: 'Player',
      randomSeed: 73,
    );
  });

  tearDown(() async {
    await repo.close();
    await temp.delete(recursive: true);
  });

  test('adaptive story restores independent world events, public threads and rolling summaries', () async {
    await start();
    var head = await repo.head('world');
    const summary = 'The protagonist entered the hall. Ari is present; the bell remains an open thread.';
    while (head.revision < 18) {
      final revision = head.revision + 1;
      final requestId = 'adaptive-$revision';
      final text = 'Ari acknowledges the conversation. Exchange $revision.';
      final calls = gateway.calls.length;
      gateway.scripts.add(_reply(text));
      if (revision % storySummaryInterval == 0) {
        if (revision == 12) {
          gateway.scripts.add((_, _) async* {
            throw const AiFailure(AiFailureKind.quota);
          });
        } else {
          gateway.scripts.add(_reply(revision == 6 ? summary :
            'The bell rang while Ari and the protagonist talked in the hall.'));
        }
      }
      final result = await engine.submit(TurnIntent(
        requestId: requestId, sourceId: head.id, expectedHead: head.revision,
        action: PlayerAction.roleplay('Ari, what do you think?'),
        profile: profile, simulationRulesVersion: adaptiveSimulationRulesVersion));
      final narration = gateway.calls[calls];
      final data = decodeObject(narration.messages.last.text);
      expect(data['narrativeDirection'], isNotNull);
      if (revision == 3) {
        expect(canonicalJson(data['narrativeDirection']), contains('activePublicThreads'));
        expect(canonicalJson(data['narrativeDirection']), contains('The bell'));
      }
      if (revision > 6 && revision <= 18) expect(data['storySoFar'], summary);
      expect(narration.messages.last.text, isNot(contains('PRIVATE_CANONICAL_VALUE')));
      expect(narration.messages.last.text, isNot(contains('PRIVATE_DEVELOPMENT_TEXT')));
      expect(narration.messages.last.text, isNot(contains('PRIVATE_FUTURE_HOOK')));
      expect(result.state.actorLocations['player'], 'hall');
      expect(result.state.actorLocations['ari'], 'hall');
      expect(result.turn.narration, text);
      if (revision % storySummaryInterval == 0) {
        expect(gateway.calls.length, calls + 2);
        final maintenance = gateway.calls.last;
        expect(maintenance.task, AiTask.summary);
        expect(maintenance.profile.toJson(), profile.toJson());
        expect(decodeObject(maintenance.messages.last.text)['acceptedTurns'], isNotEmpty);
        if (revision == 12) {
          expect(latestStorySummary(result.state)?.revision, 6);
        } else {
          expect(latestStorySummary(result.state)?.revision, revision);
          expect(latestStorySummary(result.state)?.sourceMemoryIds,
            contains('episode:$requestId'));
        }
      } else {
        expect(gateway.calls.length, calls + 1);
      }
      head = await repo.head('world');
    }
    expect(head.state.facts['vault_code'], 'PRIVATE_CANONICAL_VALUE');
    expect(head.state.facts['bell_rung'], 'yes');
    expect(head.state.narrative?.arcs['bell']?.status, ArcStatus.resolved);
    expect(latestStorySummary(head.state)?.text, contains('The bell rang'));
    final persisted = canonicalJson(head.state.toJson());
    await reopen();
    expect(canonicalJson((await repo.head('world')).state.toJson()), persisted);
    expect(latestStorySummary(await repo.loadAt('world', 11))?.revision, 6);
    expect(latestStorySummary(await repo.loadAt('world', 5)), isNull);
    expect(gateway.calls, isEmpty);
  });

  test('ordinary roleplay defers automatic timed developments until explicit simulation', () async {
    final started = await start();
    var current = started;
    for (var index = 0; index < 11; index++) {
      gateway.scripts.add(_reply('Ari listens to your question.'));
      current = await engine.submit(TurnIntent(
        requestId: 'chat-$index', sourceId: 'world', expectedHead: current.revision,
        action: PlayerAction.roleplay('Can you tell me more?', targetActorId: 'ari'),
        profile: profile, simulationRulesVersion: narrativeSimulationRulesVersion));
    }
    expect(current.state.minute, 16);
    expect(current.state.facts['bell_rung'], isNull);
    expect(current.state.facts['vault_code'], isNull);
    expect(current.state.scheduled, hasLength(3));
    expect(current.turn.events.where((e) => e.kind == WorldEventKind.resolveScheduled), isEmpty);
    gateway.scripts.add(_reply('The hall bell rings.'));
    final afterWait = await engine.submit(intent('wait-after-chat', current.revision,
      PlayerAction.wait(1)));
    expect(afterWait.state.facts['bell_rung'], 'yes');
    expect(afterWait.state.scheduled.values.single.dueMinute, 60);
  });

  test('failed timed consequences remain a draft; retry commits each due event exactly once', () async {
    final started = await start();
    final snapshot = canonicalJson(started.state.toJson());
    expect(started.state.minute, 5);
    expect(started.state.scheduled, hasLength(3));
    final request = intent('due', 2, PlayerAction.wait(10));
    gateway.scripts.add((_, _) async* {
      yield const AiDelta('An unfinished scene.');
      throw const AiFailure(AiFailureKind.network);
    });
    await expectLater(
      engine.submit(request),
      throwsA(_failure(AiFailureKind.network)),
    );
    expect(canonicalJson((await repo.head('world')).state.toJson()), snapshot);
    expect((await repo.lookup('due'))?.status, TurnStatus.failed);
    expect(await repo.history('world'), hasLength(2));

    gateway.scripts.add(_reply('The hall bell rings.'));
    final committed = await engine.submit(request, retry: true);
    expect(committed.state.minute, 15);
    expect(committed.state.facts['bell_rung'], 'yes');
    expect(committed.state.facts['vault_code'], 'PRIVATE_CANONICAL_VALUE');
    expect(committed.state.scheduled.values.single.dueMinute, 60);
    expect(
      committed.turn.events.where(
        (event) => event.kind == WorldEventKind.resolveScheduled,
      ),
      hasLength(2),
    );
    final calls = gateway.calls.length;
    final duplicate = await engine.submit(request);
    expect(duplicate.alreadyCommitted, isTrue);
    expect(
      canonicalJson(duplicate.state.toJson()),
      canonicalJson(committed.state.toJson()),
    );
    expect(gateway.calls, hasLength(calls));
    expect(calls, 4); // Two setup narrations, one failed draft, one retry.
    expect((await repo.lookup('due'))?.attempt, 2);
  });

  test('cancelled simulation survives restart and forks retain their own pending queue', () async {
    final started = await start();
    final checkpoint = canonicalJson(started.state.toJson());
    final request = intent('cancel-due', 2, PlayerAction.wait(10));
    gateway.scripts.add(_reply('A draft bell.'));
    await expectLater(
      engine.submit(
        request,
        onDraft: (_) {
          engine.cancel('cancel-due');
        },
      ),
      throwsA(_failure(AiFailureKind.cancelled)),
    );
    expect(
      canonicalJson((await repo.head('world')).state.toJson()),
      checkpoint,
    );
    expect((await repo.lookup('cancel-due'))?.status, TurnStatus.cancelled);

    await reopen();
    expect(canonicalJson((await repo.loadAt('world', 2)).toJson()), checkpoint);
    gateway.scripts.add(_reply('The bell rings after the accepted wait.'));
    final accepted = await engine.submit(request, retry: true);
    final acceptedSnapshot = canonicalJson(accepted.state.toJson());
    expect(
      canonicalJson((await repo.loadAt('world', 3)).toJson()),
      acceptedSnapshot,
    );
    final alternate = await repo.fork(
      parentId: 'world',
      revision: 2,
      newTimelineId: 'alternative',
    );
    expect(canonicalJson(alternate.state.toJson()), checkpoint);
    expect(alternate.state.scheduled, hasLength(3));
    gateway.scripts.add(_reply('Four quiet minutes.'));
    final branch = await engine.submit(
      intent('branch-short', 2, PlayerAction.wait(4), timeline: 'alternative'),
    );
    expect(branch.state.minute, 9);
    expect(branch.state.facts.containsKey('bell_rung'), isFalse);
    expect(branch.state.scheduled, hasLength(3));
    expect(
      canonicalJson((await repo.head('world')).state.toJson()),
      acceptedSnapshot,
    );
    expect(gateway.calls, hasLength(2));
    await reopen();
    expect(
      canonicalJson((await repo.loadAt('alternative', 3)).toJson()),
      canonicalJson(branch.state.toJson()),
    );
    expect(
      canonicalJson((await repo.loadAt('world', 3)).toJson()),
      acceptedSnapshot,
    );
    expect(gateway.calls, isEmpty);
  });

  test('reads and storyline preferences leave time, queue and scheduler cursors unchanged', () async {
    final started = await start();
    final simulation = canonicalJson(started.state.simulation!.toJson());
    final queue = canonicalJson(started.state.toJson()['scheduled']);
    final snapshot = canonicalJson(started.state.toJson());
    await repo.head('world');
    await repo.list();
    await repo.history('world');
    await repo.loadAt('world', 1);
    expect(canonicalJson((await repo.head('world')).state.toJson()), snapshot);
    final defer = intent(
      'defer',
      2,
      PlayerAction.chooseArc('bell', ArcChoice.defer),
      extract: true,
    );
    final deferred = await engine.submit(defer);
    expect(deferred.state.narrative?.arcs['bell']?.deferred, isTrue);
    expect(deferred.turn.events.single.kind, WorldEventKind.setNarrative);
    expect((await engine.submit(defer)).alreadyCommitted, isTrue);
    final resumed = await engine.submit(
      intent(
        'resume',
        3,
        PlayerAction.chooseArc('bell', ArcChoice.resume),
        extract: true,
      ),
    );
    expect(resumed.state.narrative?.arcs['bell']?.deferred, isFalse);
    expect(resumed.state.minute, 5);
    expect(canonicalJson(resumed.state.simulation!.toJson()), simulation);
    expect(canonicalJson(resumed.state.toJson()['scheduled']), queue);
    expect(resumed.state.memories, hasLength(started.state.memories.length));
    expect(gateway.calls, hasLength(2));
  });

  test('M8 consumes simulated facts while the same narration sees only observed developments', () async {
    await start();
    gateway.scripts.add(_reply('The hall bell rings.'));
    final result = await engine.submit(
      intent('witness', 2, PlayerAction.wait(10)),
    );
    expect(result.state.narrative?.arcs['bell']?.status, ArcStatus.resolved);
    expect(
      result.state.narrative?.arcs['vault-route']?.status,
      ArcStatus.active,
    );
    final request = gateway.calls.last;
    final prompt = request.messages.map((message) => message.text).join('\n');
    expect(prompt, contains('The hall bell rings.'));
    expect(prompt, contains('The bell has rung.'));
    for (final secret in [
      'PRIVATE_CHARACTER_SECRET',
      'PRIVATE_CANONICAL_VALUE',
      'PRIVATE_DEVELOPMENT_TEXT',
      'PRIVATE_FUTURE_HOOK',
      'PUBLIC_GOAL_ONLY_WHEN_PRESENT',
    ]) {
      expect(prompt, isNot(contains(secret)));
    }
    final context = decodeObject(request.messages.last.text);
    final observed = requireList(
      context['observedWorldDevelopments'],
      'developments',
    ).map(jsonObject).toList();
    expect(
      observed.any((item) => item['claim'] == 'The hall bell rings.'),
      isTrue,
    );
    final profiles = requireList(
      context['narratorCharacterProfiles'],
      'profiles',
    ).map(jsonObject).toList();
    final remote = profiles.singleWhere((item) => item['id'] == 'bo');
    expect(remote['presence'], 'unconfirmed');
    for (final key in [
      'activity',
      'mood',
      'tension',
      'energy',
      'hasOwnActiveGoal',
      'publicGoal',
    ]) {
      expect(
        remote.containsKey(key),
        isFalse,
        reason: 'Remote state leaked through $key',
      );
    }
    final playerKnowledge = result.state.knowledge.values.where(
      (record) => record.holderId == 'player',
    );
    expect(
      playerKnowledge.any((record) => record.claim == 'The hall bell rings.'),
      isTrue,
    );
    expect(
      playerKnowledge.any(
        (record) => record.claim == 'PRIVATE_DEVELOPMENT_TEXT',
      ),
      isFalse,
    );
    expect(gateway.calls, hasLength(3));
    expect(
      result.turn.events.indexWhere(
        (event) => event.kind == WorldEventKind.setSimulation,
      ),
      lessThan(
        result.turn.events.indexWhere(
          (event) => event.kind == WorldEventKind.setNarrative,
        ),
      ),
    );
  });

  test('SQLite rejects missing, forged, reordered and duplicated simulation effects atomically', () async {
    final started = await start();
    final snapshot = canonicalJson(started.state.toJson());
    final action = PlayerAction.wait(10);
    for (final variation in [
      'omitted',
      'altered',
      'reordered',
      'duplicated',
      'late-effect',
      'fake-observation',
    ]) {
      final requestId = 'forged-$variation';
      final local = const LocalTurnPlanner().plan(
        scenario: scenario,
        before: started.state,
        action: action,
        revision: 3,
        requestId: requestId,
      );
      final events = local.events.toList();
      final checkpoint = events.indexWhere(
        (event) => event.kind == WorldEventKind.setSimulation,
      );
      final facts = [
        for (var i = 0; i < events.length; i++)
          if (events[i].kind == WorldEventKind.setFact) i,
      ];
      switch (variation) {
        case 'omitted':
          events.removeAt(checkpoint);
        case 'altered':
          events[facts.first] = WorldEvent.setFact(
            events[facts.first].data['id'] as String,
            'invented',
          );
        case 'reordered':
          final first = events[facts.first];
          events[facts.first] = events[facts.last];
          events[facts.last] = first;
        case 'duplicated':
          events.insert(checkpoint, events[checkpoint]);
        case 'late-effect':
          events.add(WorldEvent.setFact('unplanned', 'yes'));
        case 'fake-observation':
          events.add(
            WorldEvent.recordKnowledge(
              KnowledgeRecord(
                id: 'world:forged-observation',
                holderId: 'player',
                claim: 'Invented news.',
                source: 'turn:$requestId',
                confidence: 100,
                origin: KnowledgeOrigin.witnessed,
              ),
            ),
          );
      }
      await expectLater(
        repo.commit(
          TurnCommit(
            timelineId: 'world',
            requestId: requestId,
            expectedRevision: 2,
            action: action.text,
            playerAction: action,
            narration: 'Untrusted completion.',
            events: events,
          ),
        ),
        throwsFormatException,
        reason: variation,
      );
      expect(
        canonicalJson((await repo.head('world')).state.toJson()),
        snapshot,
      );
      expect(await repo.history('world'), hasLength(2));
    }
    final valid = const LocalTurnPlanner().plan(
      scenario: scenario,
      before: started.state,
      action: action,
      revision: 3,
      requestId: 'valid-local',
    );
    final receipt = await repo.commit(
      TurnCommit(
        timelineId: 'world',
        requestId: 'valid-local',
        expectedRevision: 2,
        action: action.text,
        playerAction: action,
        narration: 'The accepted local plan.',
        events: valid.events,
      ),
    );
    expect(receipt.revision, 3);
    expect(
      canonicalJson(receipt.state.toJson()),
      canonicalJson(valid.state.toJson()),
    );
    expect(gateway.calls, hasLength(2));
  });

  test('invalid world authoring rejects opening before generation or initialization', () async {
    final invalid = ScenarioDefinition(
      id: 'invalid-world',
      revision: 1,
      title: 'Invalid schedule',
      rating: AudienceRating.general,
      rpgEnabled: false,
      actors: scenario.actors,
      locations: scenario.locations,
      source: {
        'worldSimulation': {
          'timedEvents': [
            {
              'id': 'unknown-move',
              'dueMinute': 10,
              'moves': [
                {'actorId': 'missing-npc', 'locationId': 'hall'},
              ],
            },
          ],
        },
      },
    );
    await repo.create(
      timelineId: 'invalid',
      scenario: invalid,
      mode: ExperienceMode.livingWorld,
      playerName: 'Player',
      randomSeed: 11,
    );
    await expectLater(
      engine.submit(
        intent(
          'invalid-opening',
          0,
          PlayerAction.opening(),
          timeline: 'invalid',
        ),
      ),
      throwsFormatException,
    );
    final head = await repo.head('invalid');
    expect(head.revision, 0);
    expect(head.state.minute, 0);
    expect(head.state.characters, isEmpty);
    expect(head.state.simulation, isNull);
    expect(head.state.narrative, isNull);
    expect(head.state.scheduled, isEmpty);
    expect(await repo.history('invalid'), isEmpty);
    expect((await repo.lookup('invalid-opening'))?.status, TurnStatus.failed);
    expect(gateway.calls, isEmpty);
  });

  test('focused character mode advances explicit time without autonomous world execution', () async {
    await repo.create(
      timelineId: 'character',
      scenario: scenario,
      mode: ExperienceMode.character,
      playerName: 'Player',
      randomSeed: 19,
    );
    gateway.scripts.addAll([
      _reply('A quiet conversation.'),
      _reply('A pause in the conversation.'),
    ]);
    await engine.submit(
      intent(
        'character-opening',
        0,
        PlayerAction.opening(),
        timeline: 'character',
      ),
    );
    final result = await engine.submit(
      intent('character-wait', 1, PlayerAction.wait(20), timeline: 'character'),
    );
    expect(result.state.minute, 20);
    expect(result.state.simulation, isNull);
    expect(result.state.scheduled, isEmpty);
    expect(result.state.facts, isEmpty);
    expect(result.state.narrative?.arcs['bell']?.status, ArcStatus.active);
    expect(
      result.turn.events.any(
        (event) => event.kind == WorldEventKind.setSimulation,
      ),
      isFalse,
    );
    expect(gateway.calls, hasLength(2));
  });
}
