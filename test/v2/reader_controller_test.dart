import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/presentation/reader_controller.dart';
import 'package:storyyou/v2/presentation/storyyou_session.dart';

import 'presentation_test_support.dart';

AiProfile _profile() => AiProfile(
  id: 'reader-test',
  provider: AiProvider.openRouter,
  model: 'openrouter/free',
  freeOnly: true,
);

Stream<AiStreamEvent> _reply(String text) async* {
  yield AiDelta(text);
  yield AiCompleted(
    text: text,
    usage: const AiUsage(totalTokens: 12),
    attempts: 1,
    estimatedInputTokens: 30,
  );
}

ReaderController _controller(PresentationHarness harness, String id) =>
    ReaderController(
      timelines: harness.repo,
      journal: harness.repo,
      engine: harness.session.engine,
      timelineId: id,
      options: () => ReaderRequestOptions(
        profile: harness.session.preferences.profile,
        extractObservations: harness.session.preferences.extractObservations,
        inputTokenBudget: harness.session.preferences.inputTokenBudget,
        maxOutputTokens: harness.session.preferences.maxOutputTokens,
        temperature: harness.session.preferences.temperature,
      ),
      newId: harness.session.newId,
      errorMessage: safeUiError,
      onCommitted: harness.session.refresh,
    );

void main() {
  late PresentationHarness harness;
  late ReaderController reader;
  late String originalId;

  setUp(() async {
    harness = await createPresentationHarness(
      preferences: SessionPreferences(profile: _profile()),
    );
    final definition = await harness.session.catalog.getScenario('ui:archive');
    final head = await harness.session.createAdventure(
      definition,
      mode: ExperienceMode.story,
      playerName: 'Mina',
    );
    originalId = head.id;
    reader = _controller(harness, head.id);
    expect(await reader.load(), isTrue);
  });

  tearDown(() async {
    reader.dispose();
    await harness.close();
  });

  test(
    'load and checkpoint navigation remain read-only until an explicit opening',
    () async {
      expect(reader.phase, ReaderPhase.ready);
      expect(reader.head!.revision, 0);
      expect(reader.visibleState!.minute, 0);
      expect(reader.acceptedNarration, isEmpty);
      expect(reader.canBegin, isTrue);
      expect(reader.cast.single.name, 'Ari');
      expect(reader.cast.single.presence, 'Presence unconfirmed');
      expect(reader.spoilerDetails, isNull);
      expect(await reader.inspectCheckpoint(0), isTrue);
      expect(await reader.load(), isTrue);
      expect(harness.gateway.calls, isEmpty);
      expect(await harness.repo.history(originalId), isEmpty);
      expect(await harness.repo.pending(), isEmpty);
      expect(await reader.submit(PlayerAction.opening()), isTrue);
      expect(reader.head!.revision, 1);
      expect(reader.visibleState!.minute, 0);
      expect(
        reader.acceptedNarration,
        'The guide waits for your next decision.',
      );
      expect(harness.gateway.calls, hasLength(1));
    },
  );

  test('stream bursts retain every character with bounded draft notifications', () async {
    await reader.submit(PlayerAction.opening());
    final entered = Completer<void>();
    final release = Completer<void>();
    const chunks = 400;
    final text = List.filled(chunks, '🧭').join();
    var notifications = 0;
    reader.addListener(() {
      if (reader.phase == ReaderPhase.drafting) notifications++;
    });
    harness.gateway.onGenerate = (_, token) async* {
      for (var i = 0; i < chunks; i++) {
        token.check();
        yield const AiDelta('🧭');
      }
      entered.complete();
      await release.future;
      yield AiCompleted(text: text, usage: const AiUsage(totalTokens: 20),
        attempts: 1, estimatedInputTokens: 10);
    };
    final pending = reader.submit(PlayerAction.continueStory());
    await entered.future;
    expect(reader.draftText, text);
    // The burst yields through microtasks; it must not cause one listener
    // notification per delta. No host-dependent FPS timing threshold.
    expect(notifications, lessThan(chunks ~/ 4));
    final before = notifications;
    await Future<void>.delayed(ReaderController.draftRefreshInterval * 3);
    expect(notifications - before, lessThanOrEqualTo(2));
    release.complete();
    expect(await pending, isTrue);
    expect(reader.acceptedNarration, text);
    expect(reader.draftText, isEmpty);
    final accepted = notifications;
    await Future<void>.delayed(ReaderController.draftRefreshInterval * 2);
    expect(notifications, accepted);
    expect(harness.gateway.calls, hasLength(2));
  });

  test('cancelling a burst drops any queued draft refresh', () async {
    await reader.submit(PlayerAction.opening());
    final entered = Completer<void>();
    final stopped = Completer<void>();
    var lateDrafts = 0;
    var cancelled = false;
    reader.addListener(() {
      if (cancelled && reader.phase == ReaderPhase.drafting) lateDrafts++;
    });
    harness.gateway.onGenerate = (_, token) async* {
      final remove = token.onCancel(() {
        if (!stopped.isCompleted) stopped.complete();
      });
      try {
        yield const AiDelta('first');
        yield const AiDelta('second');
        entered.complete();
        await stopped.future;
        token.check();
      } finally {
        remove();
      }
    };
    final pending = reader.submit(PlayerAction.continueStory());
    await entered.future;
    expect(reader.draftText, 'firstsecond');
    cancelled = true;
    expect(reader.cancel(), isTrue);
    expect(await pending, isFalse);
    expect(reader.draftText, isEmpty);
    await Future<void>.delayed(ReaderController.draftRefreshInterval * 2);
    expect(lateDrafts, 0);
    expect(reader.head!.revision, 1);
    expect(reader.canRetry, isTrue);
  });

  test('streamed text is provisional, cancellation preserves the scene, and retry reuses the durable request', () async {
    await reader.submit(PlayerAction.opening());
    final before = canonicalJson(reader.head!.state.toJson());
    final accepted = reader.acceptedNarration;
    final entered = Completer<void>();
    final released = Completer<void>();
    harness.gateway.onGenerate = (request, token) async* {
      final remove = token.onCancel(() {
        if (!released.isCompleted) released.complete();
      });
      try {
        yield const AiDelta('UNACCEPTED_DRAFT');
        entered.complete();
        await released.future;
        token.check();
        yield const AiCompleted(
          text: 'UNACCEPTED_DRAFT',
          usage: AiUsage(),
          attempts: 1,
          estimatedInputTokens: 10,
        );
      } finally {
        remove();
      }
    };
    final pending = reader.submit(PlayerAction.say('Hello, Ari.'));
    await entered.future;
    final requestId = reader.activeRequestId!;
    expect(reader.phase, ReaderPhase.drafting);
    expect(reader.draftText, 'UNACCEPTED_DRAFT');
    expect(reader.acceptedNarration, accepted);
    expect(canonicalJson(reader.head!.state.toJson()), before);
    expect(reader.cancel(), isTrue);
    expect(await pending, isFalse);
    expect(reader.phase, ReaderPhase.cancelled);
    expect(reader.draftText, isEmpty);
    expect(reader.acceptedNarration, accepted);
    expect(reader.canRetry, isTrue);
    expect(
      canonicalJson((await harness.repo.head(originalId)).state.toJson()),
      before,
    );
    expect(
      (await harness.repo.lookup(requestId))!.status,
      TurnStatus.cancelled,
    );
    harness.gateway.onGenerate = (_, _) =>
        _reply('Ari listens to your greeting.');
    expect(await reader.retry(), isTrue);
    expect(reader.head!.revision, 2);
    expect(reader.visibleState!.minute, 1);
    expect(reader.acceptedNarration, 'Ari listens to your greeting.');
    expect(harness.gateway.calls.last.id, requestId);
    expect((await harness.repo.lookup(requestId))!.attempt, 2);
    expect(
      (await harness.repo.lookup(requestId))!.status,
      TurnStatus.committed,
    );
    expect(await harness.repo.history(originalId), hasLength(2));
  });

  test('chat transcript resumes accepted exchanges without an AI request', () async {
    expect(await reader.submit(PlayerAction.opening()), isTrue);
    expect(await reader.submitRoleplay('Hello there.'), isTrue);
    expect(reader.chatHistory, hasLength(2));
    expect(reader.chatHistory.last.action, 'Hello there.');
    final count = harness.gateway.calls.length;
    expect(await reader.load(), isTrue);
    expect(reader.chatHistory, hasLength(2));
    expect(reader.chatHistory.last.action, 'Hello there.');
    expect(harness.gateway.calls, hasLength(count));
  });

  test('persistent narrator notes are separate from messages and exact retries', () async {
    expect(await reader.saveStoryNote('Keep the conversation slow.'), isTrue);
    expect(reader.head!.revision, 0);
    expect(harness.gateway.calls, isEmpty);
    expect(await reader.submit(PlayerAction.opening()), isTrue);
    expect(harness.gateway.calls.last.messages.last.text, contains('Keep the conversation slow.'));
    expect(await reader.load(), isTrue);
    expect(reader.storyNote, 'Keep the conversation slow.');
    expect(await reader.saveStoryNote(''), isTrue);
    expect(reader.storyNote, isNull);
    expect(reader.head!.revision, 1);
    expect(await reader.submitRoleplay('Hello.'), isTrue);
    expect(harness.gateway.calls.last.messages.last.text,
      isNot(contains('Keep the conversation slow.')));
  });

  test('edit and correction replace a reply inside one visible chat', () async {
    await reader.submit(PlayerAction.opening());
    expect(await reader.submitRoleplay('Will you help?'), isTrue);
    harness.gateway.onGenerate = (_, _) => _reply('Ari considers your question.');
    expect(await reader.editLatestMessage('May I ask a question?'), isTrue);
    expect(reader.chatHistory.last.action, 'May I ask a question?');
    expect(await reader.regenerate(rewriteDirection: 'Let Ari answer directly.'), isTrue);
    expect(reader.chatHistory.last.action, 'May I ask a question?');
    expect(reader.chatHistory, hasLength(2));
    expect((await harness.repo.listChats()), hasLength(1));
    expect(harness.gateway.calls.last.messages.last.text, contains('Let Ari answer directly.'));
  });

  test('failed turns keep accepted narration and reopening never retries automatically', () async {
    await reader.submit(PlayerAction.opening());
    final before = canonicalJson(reader.head!.state.toJson());
    final accepted = reader.acceptedNarration;
    harness.gateway.onGenerate = (_, _) async* {
      yield const AiDelta('NOT_SAVED');
      throw const AiFailure(AiFailureKind.network, retryable: true);
    };
    expect(
      await reader.submit(PlayerAction.act('Look around the hall.')),
      isFalse,
    );
    expect(reader.phase, ReaderPhase.failed);
    expect(reader.canRetry, isTrue);
    expect(reader.acceptedNarration, accepted);
    expect(reader.draftText, isEmpty);
    expect(canonicalJson(reader.head!.state.toJson()), before);
    final calls = harness.gateway.calls.length;
    reader.dispose();
    reader = _controller(harness, originalId);
    expect(await reader.load(), isTrue);
    expect(reader.phase, ReaderPhase.failed);
    expect(reader.canRetry, isTrue);
    expect(reader.acceptedNarration, accepted);
    expect(harness.gateway.calls, hasLength(calls));
    expect(await harness.repo.history(originalId), hasLength(1));
    await harness.session.savePreferences(
      SessionPreferences(
        profile: AiProfile(
          id: 'changed-settings',
          provider: AiProvider.groq,
          model: 'different-model',
        ),
      ),
    );
    expect(reader.retryModelLabel, 'OpenRouter · openrouter/free');
    expect(reader.retryActionLabel, 'Look around the hall.');
    harness.gateway.onGenerate = (_, _) =>
        _reply('The saved action succeeds this time.');
    expect(await reader.retry(), isTrue);
    expect(harness.gateway.calls.last.profile.provider, AiProvider.openRouter);
    expect(harness.gateway.calls.last.profile.model, 'openrouter/free');
  });

  test('regeneration preserves the original until a complete replacement commits to a new branch', () async {
    harness.gateway.onGenerate = (_, _) => _reply('Original opening.');
    await reader.submit(PlayerAction.opening());
    harness.gateway.onGenerate = (_, _) => _reply('Original continuation.');
    await reader.submit(PlayerAction.act('Examine the desk.'));
    final before = canonicalJson(reader.head!.state.toJson());
    harness.gateway.onGenerate = (_, _) async* {
      yield const AiDelta('FAILED_REPLACEMENT');
      throw const AiFailure(AiFailureKind.network);
    };
    expect(await reader.regenerate(), isFalse);
    expect(reader.timelineId, originalId);
    expect(reader.acceptedNarration, 'Original continuation.');
    expect(await harness.repo.list(), hasLength(1));
    expect(
      canonicalJson((await harness.repo.head(originalId)).state.toJson()),
      before,
    );
    harness.gateway.onGenerate = (_, _) =>
        _reply('A different view of the desk.');
    expect(await reader.retry(), isTrue);
    expect(reader.timelineId, isNot(originalId));
    expect(reader.head!.revision, 2);
    expect(reader.head!.parentId, originalId);
    expect(reader.head!.forkRevision, 1);
    expect(reader.acceptedNarration, 'A different view of the desk.');
    expect(
      canonicalJson((await harness.repo.head(originalId)).state.toJson()),
      before,
    );
    expect(
      (await harness.repo.history(originalId)).last.narration,
      'Original continuation.',
    );
    final branch = await harness.repo.history(reader.timelineId);
    expect(branch.first.narration, 'Original opening.');
    expect(
      branch.last.playerAction!.toJson(),
      PlayerAction.act('Examine the desk.').toJson(),
    );
    expect(await harness.repo.list(), hasLength(2));
  });

  test('historical inspection blocks continuation and an explicit fork copies a checkpoint without AI or time', () async {
    await reader.submit(PlayerAction.opening());
    await reader.submit(PlayerAction.wait(10));
    await reader.submit(PlayerAction.act('Watch the doorway.'));
    final before = canonicalJson(reader.head!.state.toJson());
    final calls = harness.gateway.calls.length;
    expect(await reader.inspectCheckpoint(1), isTrue);
    expect(reader.isHistorical, isTrue);
    expect(reader.visibleState!.minute, 0);
    expect(reader.canAct, isFalse);
    expect(await reader.submit(PlayerAction.wait(5)), isFalse);
    expect(await reader.forkAt(1), isTrue);
    expect(reader.timelineId, isNot(originalId));
    expect(reader.head!.revision, 1);
    expect(reader.head!.state.minute, 0);
    expect(reader.isHistorical, isFalse);
    expect(reader.history, hasLength(1));
    expect(harness.gateway.calls, hasLength(calls));
    expect(
      canonicalJson((await harness.repo.head(originalId)).state.toJson()),
      before,
    );
    expect(await reader.openTimeline(originalId), isTrue);
    expect(reader.head!.revision, 3);
    expect(reader.visibleState!.minute, 15);
    expect(harness.gateway.calls, hasLength(calls));
  });

  test('duplicate submissions are blocked and disposal cooperatively cancels only the active draft', () async {
    final entered = Completer<void>();
    final stopped = Completer<void>();
    harness.gateway.onGenerate = (_, token) async* {
      final remove = token.onCancel(() {
        if (!stopped.isCompleted) stopped.complete();
      });
      try {
        yield const AiDelta('Provisional opening.');
        entered.complete();
        await stopped.future;
        token.check();
      } finally {
        remove();
      }
    };
    final pending = reader.submit(PlayerAction.opening());
    await entered.future;
    final requestId = reader.activeRequestId!;
    expect(await reader.submit(PlayerAction.opening()), isFalse);
    expect(harness.gateway.calls, hasLength(1));
    reader.dispose();
    expect(await pending, isFalse);
    expect(
      (await harness.repo.lookup(requestId))!.status,
      TurnStatus.cancelled,
    );
    expect((await harness.repo.head(originalId)).revision, 0);
    reader = _controller(harness, originalId);
    await reader.load();
    expect(harness.gateway.calls, hasLength(1));
    expect(reader.acceptedNarration, isEmpty);
  });

  test('reader presents only owned eligible equipment and reflects the selected slot', () async {
    final scenario = presentationScenario(id: 'ui:gear', rpgEnabled: true, source: {
      'rpg': {
        'skills': [{'id': 'focus', 'label': 'Focus', 'modifier': 1}],
        'items': [
          {'id': 'lens', 'label': 'Lens', 'initial': 1, 'maxQuantity': 1,
            'equipment': {'slot': 'tool', 'skillBonuses': {'focus': 2}}},
          {'id': 'future', 'label': 'PRIVATE_FUTURE_GEAR', 'initial': 0, 'maxQuantity': 1,
            'equipment': {'slot': 'tool', 'skillBonuses': {'focus': 5}}},
        ],
      },
    });
    await harness.session.catalog.publishScenario(definition: scenario, expectedLatestRevision: 0);
    final head = await harness.session.createAdventure(scenario, mode: ExperienceMode.story, playerName: 'Mina');
    reader.dispose();
    reader = _controller(harness, head.id);
    await reader.load();
    await reader.submit(PlayerAction.opening());
    expect(reader.rpgChoices.map((choice) => choice.label), ['Equip Lens']);
    expect(reader.rpgChoices.single.details, contains('Focus: 1 → 3'));
    await reader.submit(PlayerAction.equip('lens'));
    expect(reader.rpgChoices.map((choice) => choice.label), ['Unequip Lens']);
    expect(canonicalJson(reader.playerStats), contains('"equippedSlot":"tool"'));
    expect(canonicalJson(reader.playerStats), isNot(contains('PRIVATE_FUTURE_GEAR')));
    await reader.submit(PlayerAction.unequip('lens'));
    expect(reader.rpgChoices.map((choice) => choice.label), ['Equip Lens']);
    expect(canonicalJson(reader.playerStats), isNot(contains('equippedSlot')));
  });

  test('player views omit NPC secrets, private canonical facts and unrevealed RPG definitions', () async {
    final scenario = presentationScenario(
      id: 'ui:rpg',
      rpgEnabled: true,
      source: {
        'rpg': {
          'resources': [
            {'id': 'stamina', 'label': 'Stamina', 'initial': 3, 'max': 6},
          ],
          'skills': [
            {'id': 'search', 'label': 'Search', 'modifier': 20},
          ],
          'items': [
            {
              'id': 'tonic',
              'label': 'Tonic',
              'initial': 1,
              'maxQuantity': 2,
              'effects': {'stamina': 2},
            },
            {
              'id': 'future',
              'label': 'PRIVATE_FUTURE_ITEM',
              'initial': 0,
              'maxQuantity': 1,
              'effects': {'stamina': 1},
            },
          ],
          'checks': [
            {
              'id': 'desk',
              'label': 'Search the desk',
              'skill': 'search',
              'dc': 1,
              'minutes': 5,
              'locationId': 'hall',
              'costs': {'stamina': 1},
              'success': {
                'facts': {'PRIVATE_CANONICAL_FACT': 'PRIVATE_VALUE'},
              },
              'failure': {'text': 'PRIVATE_ALTERNATE_OUTCOME'},
            },
            {
              'id': 'hidden',
              'label': 'PRIVATE_FUTURE_CHECK',
              'skill': 'search',
              'dc': 10,
              'minutes': 5,
              'requiresFacts': {'PRIVATE_LOCK': 'yes'},
            },
          ],
        },
      },
    );
    await harness.session.catalog.publishScenario(
      definition: scenario,
      expectedLatestRevision: 0,
    );
    final head = await harness.session.createAdventure(
      scenario,
      mode: ExperienceMode.story,
      playerName: 'Mina',
    );
    reader.dispose();
    reader = _controller(harness, head.id);
    await reader.load();
    await reader.submit(PlayerAction.opening());
    expect(reader.rpgChoices.map((choice) => choice.label), [
      'Search the desk',
      'Use Tonic',
    ]);
    expect(reader.rpgChoices.first.details, contains('20/20 successful roll faces'));
    expect(reader.rpgChoices.first.details, contains('Costs 1 Stamina'));
    expect(reader.rpgChoices.last.details, contains('Restores 2 Stamina'));
    expect(reader.rpgChoices.map((choice) => choice.details).join(), isNot(contains('PRIVATE_')));
    expect(canonicalJson(reader.playerStats), isNot(contains('PRIVATE_')));
    expect(reader.cast.single.description, 'An archive apprentice.');
    expect(reader.playerKnowledge, isEmpty);
    expect(
      reader.playerMemories.every((memory) => memory.ownerId == 'player'),
      isTrue,
    );
    expect(reader.spoilerDetails, isNull);
    await reader.submit(PlayerAction.check('desk'));
    expect(
      reader.visibleState!.facts['PRIVATE_CANONICAL_FACT'],
      'PRIVATE_VALUE',
    );
    expect(reader.visibleState!.rpg!.resources['stamina'], 2);
    expect(reader.rpgChoices.map((choice) => choice.label), ['Use Tonic']);
    expect(reader.playerKnowledge, isEmpty);
    reader.revealSpoilers();
    expect(reader.spoilerDetails, contains('PRIVATE_ACTOR_SECRET'));
    expect(reader.spoilerDetails, contains('PRIVATE_FUTURE_CHECK'));
    reader.hideSpoilers();
    expect(reader.spoilerDetails, isNull);
    await reader.submit(PlayerAction.useItem('tonic'));
    expect(reader.visibleState!.rpg!.inventory['tonic'], 0);
    expect(reader.visibleState!.rpg!.resources['stamina'], 4);
    expect(reader.rpgChoices, isEmpty);
  });

  test(
    'missing profile blocks generation without blocking saved-state reads',
    () async {
      await harness.session.savePreferences(SessionPreferences());
      expect(reader.hasProfile, isFalse);
      expect(await reader.submit(PlayerAction.opening()), isFalse);
      expect(reader.problem, contains('Choose an AI model'));
      expect(harness.gateway.calls, isEmpty);
      expect(await harness.repo.pending(), isEmpty);
      expect(await reader.load(), isTrue);
      expect(reader.head!.revision, 0);
      await harness.session.savePreferences(
        SessionPreferences(profile: _profile()),
      );
      expect(await reader.submit(PlayerAction.opening()), isTrue);
      expect(harness.gateway.calls, hasLength(1));
    },
  );

  test('oversized composed Unicode input fails locally without escaping the controller lifecycle', () async {
    final oversized = List.filled(5000, '🙂').join();
    expect(
      await reader.submitText(oversized, kind: PlayerActionKind.say),
      isFalse,
    );
    expect(reader.phase, ReaderPhase.failed);
    expect(reader.problem, isNot(contains('🙂')));
    expect(reader.head!.revision, 0);
    expect(reader.canRetry, isFalse);
    expect(harness.gateway.calls, isEmpty);
    expect(await harness.repo.recentRequests(originalId), isEmpty);
  });

  test('startup-recovered interrupted intents are offered exactly and never resubmitted by load', () async {
    await reader.submit(PlayerAction.opening());
    final action = PlayerAction.wait(15);
    final intent = TurnIntent(
      requestId: 'interrupted-reader-request',
      sourceId: originalId,
      expectedHead: 1,
      action: action,
      profile: _profile(),
    );
    await harness.repo.stage(intent);
    reader.dispose();
    expect(await harness.repo.recoverInterrupted(), 1);
    await harness.session.savePreferences(
      SessionPreferences(
        profile: AiProfile(
          id: 'new-model',
          provider: AiProvider.groq,
          model: 'other-model',
        ),
      ),
    );
    final calls = harness.gateway.calls.length;
    reader = _controller(harness, originalId);
    expect(await reader.load(), isTrue);
    expect(reader.canRetry, isTrue);
    expect(reader.problem, contains('has not been restarted'));
    expect(reader.retryModelLabel, 'OpenRouter · openrouter/free');
    expect(reader.retryActionLabel, action.text);
    expect(harness.gateway.calls, hasLength(calls));
    expect(reader.head!.state.minute, 0);
    expect(await reader.retry(), isTrue);
    expect(harness.gateway.calls.last.id, intent.requestId);
    expect(
      harness.gateway.calls.last.profile.toJson(),
      intent.profile.toJson(),
    );
    expect(reader.head!.state.minute, 15);
    expect((await harness.repo.lookup(intent.requestId))!.attempt, 2);
  });

  test('a pending request blocks mutations without being recovered by reader navigation', () async {
    final intent = TurnIntent(
      requestId: 'other-reader-request',
      sourceId: originalId,
      expectedHead: 0,
      action: PlayerAction.opening(),
      profile: _profile(),
    );
    await harness.repo.stage(intent);
    await reader.load();
    expect(reader.hasExternalPending, isTrue);
    expect(reader.canAct, isFalse);
    expect(await reader.submit(PlayerAction.opening()), isFalse);
    expect(await reader.forkAt(0), isFalse);
    expect(
      (await harness.repo.lookup(intent.requestId))!.status,
      TurnStatus.pending,
    );
    expect(harness.gateway.calls, isEmpty);
  });
}
