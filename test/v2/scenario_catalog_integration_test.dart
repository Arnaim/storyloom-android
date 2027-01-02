import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/local_turn_planner.dart';
import 'package:storyyou/v2/application/scenario_authoring_service.dart';
import 'package:storyyou/v2/application/scenario_catalog.dart';
import 'package:storyyou/v2/application/timeline_repository.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/application/turn_context.dart';
import 'package:storyyou/v2/domain/character_profile.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_assets.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/scenario_package.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/domain/social_policy.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';
import 'package:storyyou/v2/infrastructure/legacy_scenario_catalog.dart';
import 'package:storyyou/v2/infrastructure/sqlite_timeline_repository.dart';

ScenarioDefinition _scenario({
  String id = 'custom:archive',
  int revision = 1,
  String title = 'The archive',
  bool artwork = false,
  bool experience = true,
  AudienceRating rating = AudienceRating.general,
}) => ScenarioDefinition(
  id: id,
  revision: revision,
  title: title,
  rating: rating,
  rpgEnabled: false,
  actors: [
    ScenarioEntity(
      id: 'guide',
      name: 'Ari',
      source: {
        'character': {
          'ageYears': 17,
          'initialLocationId': 'hall',
          'public': {'description': 'An archive apprentice.'},
          'secrets': ['AUTHORED_NPC_SECRET'],
        },
      },
    ),
  ],
  locations: [
    ScenarioEntity(id: 'hall', name: 'Hall', source: {}),
    ScenarioEntity(id: 'garden', name: 'Garden', source: {}),
  ],
  source: {
    'description': 'Explore a quiet archive.',
    'genre': 'Mystery',
    'tags': ['Exploration'],
    'rules': 'Respect the player’s decisions.',
    if (experience)
      'experience': {
        'entryLocationId': 'hall',
        'focusActorId': 'guide',
        'travelLinks': [
          {'from': 'hall', 'to': 'garden'},
        ],
      },
    if (artwork) 'cover_art': 'scenario-asset:cover',
  },
);

ScenarioAsset _asset({String id = 'cover', bool alternate = false}) =>
    ScenarioAsset(
      id: id,
      mimeType: 'image/png',
      bytes: base64Decode(
        alternate
            ? 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII='
            : 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO7peWQAAAAASUVORK5CYII=',
      ),
    );

void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfi;
  late Directory temp;
  late String databasePath;
  late SqliteTimelineRepository repo;
  late ScenarioCreator creator;
  late ScenarioTransferService transfers;

  void configure() {
    creator = ScenarioCreator(catalog: repo.scenarios, drafts: repo.scenarios);
    transfers = ScenarioTransferService(catalog: repo.scenarios);
  }

  Future<void> reopen() async {
    await repo.close();
    repo = await SqliteTimelineRepository.open(
      factory: factory,
      path: databasePath,
    );
    configure();
  }

  Future<TimelineHead> adventure(
    String id,
    ScenarioDefinition scenario, {
    bool adultOptIn = false,
  }) => repo.create(
    timelineId: id,
    scenario: scenario,
    mode: ExperienceMode.story,
    playerName: 'Player',
    randomSeed: 11,
    adultOptIn: adultOptIn,
  );

  Future<CommitReceipt> planned(
    String id,
    String request,
    PlayerAction action,
  ) async {
    final head = await repo.head(id);
    final definition = await repo.scenarioFor(id);
    final plan = const LocalTurnPlanner().plan(
      scenario: definition,
      before: head.state,
      action: action,
      revision: head.revision + 1,
      requestId: request,
    );
    return repo.commit(
      TurnCommit(
        timelineId: id,
        requestId: request,
        expectedRevision: head.revision,
        action: action.text,
        playerAction: action,
        narration: 'PRIVATE_PLAY_NARRATION',
        events: plan.events,
      ),
    );
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('storyloom-m10-');
    databasePath = p.join(temp.path, SqliteTimelineRepository.databaseName);
    repo = await SqliteTimelineRepository.open(
      factory: factory,
      path: databasePath,
    );
    configure();
  });

  tearDown(() async {
    await repo.close();
    await temp.delete(recursive: true);
  });

  test('legacy definitions remain exact; rebuilt stories replace their discovery cards', () async {
    await repo.scenarios.installBuiltIns();
    await repo.scenarios.installBuiltIns();
    final summaries = await repo.scenarios.listScenarios();
    expect(summaries, hasLength(14));
    expect(
      summaries.every((entry) => entry.origin == ScenarioOrigin.builtIn),
      isTrue,
    );
    for (final original in LegacyScenarioCatalog().load()) {
      final stored = await repo.scenarios.getScenario(original.id);
      expect(canonicalJson(stored.toJson()), canonicalJson(original.toJson()));
      expect(await repo.scenarios.listScenarioRevisions(original.id), [1]);
      expect(await repo.scenarios.assetsForScenario(original.id, 1), isEmpty);
      expect(summaries.any((entry) => entry.id == original.id), isFalse);
    }
    const originalStoryIds = {
      'legacy:adventurers-under-one-roof',
      'legacy:ones-they-cast-aside',
      'legacy:only-human-beyond-border',
    };
    for (final card in summaries) {
      if (originalStoryIds.contains(card.id)) {
        // Original artwork is intentionally deferred to M14C.
        expect(card.coverArt, isNull);
      } else {
        expect(ScenarioArtwork.resolveBundled(card.coverArt!), isNotNull);
      }
    }
    final newCard = summaries.singleWhere(
      (entry) => entry.id == 'legacy:unhurried-road',
    );
    expect(newCard.title, 'A Second Life, Unhurried');
    expect(newCard.actorCount, 10);
    expect(newCard.rpgConfigured, isTrue);
    expect(summaries.any((entry) =>
        entry.id == 'legacy:second-life-unhurried'), isFalse);
    final academyCard = summaries.singleWhere(
      (entry) => entry.id == 'legacy:arcanum-rebuilt',
    );
    expect(academyCard.title, 'Arcanum Academy');
    expect(academyCard.actorCount, 13);
    expect(academyCard.rpgConfigured, isTrue);
    final classCard = summaries.singleWhere(
      (entry) => entry.id == 'legacy:summoned-together',
    );
    expect(classCard.title, "Summoned Together: Another World's Class");
    expect(classCard.actorCount, 37);
    expect(classCard.rpgConfigured, isTrue);
    final villainessCard = summaries.singleWhere(
      (entry) => entry.id == 'legacy:villainess-rebuilt',
    );
    expect(villainessCard.title, 'The Extra in the Villainess Story');
    expect(villainessCard.actorCount, 16);
    expect(villainessCard.rpgConfigured, isTrue);
    final bulliesCard = summaries.singleWhere(
      (entry) => entry.id == 'legacy:bullies-rebuilt',
    );
    expect(bulliesCard.title, 'My Bullies Got Isekaied Too!');
    expect(bulliesCard.actorCount, 5);
    expect(bulliesCard.rpgConfigured, isTrue);
    final towerCard = summaries.singleWhere(
      (entry) => entry.id == 'legacy:tower-rebuilt',
    );
    expect(towerCard.title, 'Tower of Ascension');
    expect(towerCard.actorCount, 15);
    expect(towerCard.rpgConfigured, isTrue);
    final crownCard = summaries.singleWhere(
      (entry) => entry.id == 'legacy:hollow-crown-rebuilt',
    );
    expect(crownCard.title, 'The Hollow Crown');
    expect(crownCard.actorCount, 16);
    expect(crownCard.rpgConfigured, isTrue);
    for (final expected in const [
      ('legacy:ninth-hour-rebuilt', 'The Ninth Hour', 13),
      ('legacy:ellen-rebuilt', 'Low Orbit: ELLEN', 13),
      ('legacy:analog-heart-rebuilt', 'Analog Heart', 14),
      ('legacy:last-light-rebuilt', 'Zombie Apocalypse: Last Light', 11),
      ('legacy:adventurers-under-one-roof', 'The Adventurers Under One Roof', 10),
      ('legacy:ones-they-cast-aside', 'The Ones They Cast Aside', 11),
      ('legacy:only-human-beyond-border', 'The Only Human Beyond the Border', 11),
    ]) {
      final card = summaries.singleWhere((entry) => entry.id == expected.$1);
      expect(card.title, expected.$2);
      expect(card.actorCount, expected.$3);
      expect(card.rpgConfigured, isTrue);
    }
    expect(await repo.list(), isEmpty);
    expect(await repo.pending(), isEmpty);
    await reopen();
    expect(await repo.scenarios.listScenarios(), hasLength(14));
  });


  test('M14F editions install without rewriting an existing revision-one adventure', () async {
    final original = BuiltInScenarioCatalog.allRevisions().firstWhere(
      (definition) => definition.id == 'legacy:unhurried-road' && definition.revision == 1);
    await adventure('old-gameplay', original);
    await planned('old-gameplay', 'old-opening', PlayerAction.opening());
    final snapshot = canonicalJson((await repo.head('old-gameplay')).state.toJson());
    final oldBackup = await repo.backups.exportAdventure('old-gameplay');
    await repo.scenarios.installBuiltIns();
    await repo.scenarios.installBuiltIns();
    final summaries = await repo.scenarios.listScenarios();
    expect(summaries, hasLength(14));
    for (final card in summaries) {
      expect((await repo.scenarios.getScenario(card.id)).revision, 2);
      expect(await repo.scenarios.listScenarioRevisions(card.id), [1, 2]);
    }
    expect((await repo.scenarioFor('old-gameplay')).revision, 1);
    expect(canonicalJson((await repo.head('old-gameplay')).state.toJson()), snapshot);
    expect(canonicalJson((await repo.scenarios.getScenario(original.id, revision: 1)).toJson()),
      canonicalJson(original.toJson()));
    final restored = await repo.backups.restore(oldBackup, newAdventureId: 'old-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()), snapshot);
    final latest = await repo.scenarios.getScenario(original.id);
    await adventure('new-gameplay', latest);
    await planned('new-gameplay', 'new-opening', PlayerAction.opening());
    expect((await repo.scenarioFor('new-gameplay')).revision, 2);
    expect((await repo.head('new-gameplay')).state.rpg!.inventory['m14f-provisions'], 1);
    await reopen();
    expect((await repo.scenarioFor('old-gameplay')).revision, 1);
    expect((await repo.scenarioFor('new-gameplay')).revision, 2);
  });

  test('installer backfills canonical historical edition when revision two arrived first', () async {
    final latest = BuiltInScenarioCatalog.load().firstWhere(
      (definition) => definition.id == 'legacy:unhurried-road');
    // A trusted backup/create path can register revision two before install.
    await adventure('new-before-install', latest);
    expect(await repo.scenarios.listScenarioRevisions(latest.id), [2]);
    await repo.scenarios.installBuiltIns();
    expect(await repo.scenarios.listScenarioRevisions(latest.id), [1, 2]);
    expect((await repo.scenarios.getScenario(latest.id)).revision, 2);
    expect((await repo.scenarioFor('new-before-install')).revision, 2);
  });

  test('M14 Unhurried edition has playable placements, routines, age boundaries and backup', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:second-life-unhurried', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 25);
    expect(scenario.actors, hasLength(10));
    final profiles = scenarioCharacters(scenario);
    expect(profiles.every((p) => p.ageYears != null &&
        p.initialLocationId != null && p.goals.isNotEmpty &&
        p.publicDescription.isNotEmpty), isTrue);
    expect(WorldSimulationDefinition.fromScenario(scenario).routines,
        hasLength(10));
    final social = SocialPolicyResolver(scenario);
    for (final child in ['npc:hana', 'npc:chiyo']) {
      expect(social.forPair('player', child).romanceEligible, isFalse);
    }
    expect(social.forPair('player', 'npc:kobayashi').romanceEligible, isTrue);
    await adventure('unhurried', scenario);
    await planned('unhurried', 'open-unhurried', PlayerAction.opening());
    final start = (await repo.head('unhurried')).state;
    expect(start.actorLocations['player'], 'loc:meadow');
    expect(start.actorLocations['npc:kobayashi'], 'loc:meadow');
    await planned('unhurried', 'greet-guardian',
        PlayerAction.sayTo('npc:kobayashi', 'Where am I?'));
    await planned('unhurried', 'travel-path', PlayerAction.move('loc:path'));
    await planned('unhurried', 'travel-crossing', PlayerAction.move('loc:crossing'));
    await planned('unhurried', 'wait-crossing', PlayerAction.wait(200));
    final checkpoint = (await repo.head('unhurried')).state;
    expect(checkpoint.actorLocations['player'], 'loc:crossing');
    expect(checkpoint.facts['crossing-report'], 'posted');
    expect(checkpoint.knowledge.values.any((k) =>
        k.holderId == 'player' && k.claim.contains('preliminary crossing notice')),
        isTrue);
    final exported = await repo.backups.exportAdventure('unhurried');
    final restored = await repo.backups.restore(exported, newAdventureId: 'unhurried-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
    final forged = ScenarioDefinition.fromJson({
      ...scenario.toJson(), 'title': 'Untrusted replacement',
    });
    await expectLater(repo.scenarios.publishScenario(
      definition: forged, expectedLatestRevision: 1,
    ), throwsStateError);
  });


  test('M14 traveling edition has a coherent cast and playable guild opening', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:unhurried-road', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 25);
    final profiles = scenarioCharacters(scenario);
    expect(profiles, hasLength(10));
    expect(profiles.every((p) => p.ageYears != null &&
        p.initialLocationId != null && p.goals.isNotEmpty &&
        p.publicDescription.isNotEmpty), isTrue);
    expect(WorldSimulationDefinition.fromScenario(scenario).routines,
        hasLength(10));
    await adventure('road', scenario);
    await planned('road', 'open-road', PlayerAction.opening());
    final start = (await repo.head('road')).state;
    expect(start.actorLocations['player'], 'loc:waystation');
    expect(start.actorLocations['npc:lyra'], 'loc:waystation');
    await planned('road', 'greet-lyra', PlayerAction.sayTo('npc:lyra', 'Where is the guild?'));
    await planned('road', 'walk-guild', PlayerAction.move('loc:guild'));
    await planned('road', 'read-bulletin', PlayerAction.wait(150));
    final guild = (await repo.head('road')).state;
    expect(guild.facts['route-bulletin'], 'posted');
    expect(guild.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('route bulletin')), isTrue);
    await planned('road', 'back-waystation', PlayerAction.move('loc:waystation'));
    await planned('road', 'walk-causeway', PlayerAction.move('loc:causeway'));
    await planned('road', 'study-markers', PlayerAction.check('read-waymark'));
    final checkpoint = (await repo.head('road')).state;
    expect(checkpoint.rpg!.attempts['read-waymark'], 1);
    expect(checkpoint.facts['waymark-study'], isIn(['success', 'attempted']));
    final exported = await repo.backups.exportAdventure('road');
    final restored = await repo.backups.restore(exported, newAdventureId: 'road-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  });

  test('M14 Arcanum rebuild has safe junior profiles and authored assessment checks', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:arcanum-rebuilt', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 19);
    final profiles = scenarioCharacters(scenario);
    expect(profiles, hasLength(13));
    expect(profiles.every((p) => p.ageYears != null &&
        p.initialLocationId != null && p.goals.isNotEmpty &&
        p.publicDescription.isNotEmpty), isTrue);
    expect(WorldSimulationDefinition.fromScenario(scenario).routines, hasLength(13));
    final social = SocialPolicyResolver(scenario);
    for (final junior in ['npc:valeria', 'npc:flynn']) {
      expect(social.forPair('player', junior).romanceEligible, isFalse);
    }
    expect(social.forPair('player', 'npc:elena').romanceEligible, isTrue);
    await adventure('academy', scenario, adultOptIn: true);
    await planned('academy', 'academy-opening', PlayerAction.opening());
    final start = (await repo.head('academy')).state;
    expect(start.actorLocations['player'], 'loc:arrival');
    expect(start.actorLocations['npc:elena'], 'loc:arrival');
    await planned('academy', 'academy-greeting',
        PlayerAction.sayTo('npc:elena', 'Where is registration?'));
    await planned('academy', 'academy-courtyard', PlayerAction.move('loc:courtyard'));
    await planned('academy', 'academy-arena', PlayerAction.move('loc:arena'));
    await planned('academy', 'academy-check', PlayerAction.check('barrier-pattern'));
    final assessed = (await repo.head('academy')).state;
    expect(assessed.rpg!.attempts['barrier-pattern'], 1);
    expect(assessed.facts['barrier-assessment'], isIn(['success', 'attempted']));
    await planned('academy', 'academy-return', PlayerAction.move('loc:courtyard'));
    await planned('academy', 'academy-library', PlayerAction.move('loc:library'));
    await planned('academy', 'academy-records', PlayerAction.move('loc:archive-desk'));
    await planned('academy', 'academy-bulletin', PlayerAction.wait(160));
    final checkpoint = (await repo.head('academy')).state;
    expect(checkpoint.facts['orientation-bulletin'], 'posted');
    expect(checkpoint.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('orientation bulletin')), isTrue);
    final exported = await repo.backups.exportAdventure('academy');
    final restored = await repo.backups.restore(exported, newAdventureId: 'academy-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  });


  test('M14 Summoned Together boots all 32 students with bounded opening context and independent choices', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:summoned-together', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 18);
    final profiles = scenarioCharacters(scenario);
    expect(profiles, hasLength(37));
    final classmates = profiles.where((p) => p.profession.startsWith('Classmate /')).toList();
    expect(classmates, hasLength(31));
    expect(classmates.every((p) => (p.ageYears == 18 || p.ageYears == 19) &&
        p.initialLocationId == 'loc:temple' &&
        p.goals.length == 2 && p.publicDescription.isNotEmpty &&
        p.publicPersonality.isNotEmpty && p.secrets.isNotEmpty), isTrue);
    expect(classmates.map((p) => p.name).toSet(), hasLength(31));
    final world = WorldSimulationDefinition.fromScenario(scenario);
    expect(world.routines, hasLength(32));
    expect(world.tasks, hasLength(12));
    expect(world.timedEvents, hasLength(5));
    final social = SocialPolicyResolver(scenario);
    expect(social.forPair('player', 'npc:arakawa').romanceEligible, isFalse);
    expect(social.forPair('player', 'npc:airi').romanceEligible, isTrue);
    await adventure('class', scenario, adultOptIn: true);
    final genesis = await repo.head('class');
    final opening = PlayerAction.opening();
    final plan = const LocalTurnPlanner().plan(
      scenario: scenario, before: genesis.state, action: opening,
      revision: 1, requestId: 'class-opening',
    );
    expect(plan.state.characters, hasLength(37));
    expect(plan.state.actorLocations['player'], 'loc:temple');
    for (final student in classmates) {
      expect(plan.state.actorLocations[student.id], 'loc:temple');
    }
    final intent = TurnIntent(
      requestId: 'class-opening', sourceId: 'class', expectedHead: 0,
      action: opening, profile: AiProfile(
        id: 'test-profile', provider: AiProvider.gemini, model: 'gemini-test',
      ),
    );
    final request = const TurnContextBuilder().narration(
      intent: intent, scenario: scenario, before: genesis.state,
      planned: plan.state, history: const [],
    );
    expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
    final prompt = jsonDecode(request.messages.last.text) as Map<String, dynamic>;
    final views = prompt['narratorCharacterProfiles'] as List;
    expect(views.map((v) => (v as Map)['id']).toSet(),
        {'npc:airi', 'npc:arakawa', 'npc:aurelia', 'npc:haruto'});
    expect(request.messages.last.text, isNot(contains(
        'He doubts that he wants to be a leader at all')));
    await planned('class', 'class-start', opening);
    await planned('class', 'ask-haruto', PlayerAction.sayTo('npc:haruto', 'What do we know?'));
    await planned('class', 'walk-guest', PlayerAction.move('loc:guest-hall'));
    await planned('class', 'wait-civil-offer', PlayerAction.wait(50));
    final civil = (await repo.head('class')).state;
    expect(civil.facts['civil-offer'], 'posted');
    expect(civil.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('temporary lodging')), isTrue);
    await planned('class', 'compare-terms', PlayerAction.check('compare-contracts'));
    await planned('class', 'walk-capital', PlayerAction.move('loc:capital'));
    await planned('class', 'walk-guild', PlayerAction.move('loc:guild'));
    await planned('class', 'wait-guild-offer', PlayerAction.wait(80));
    final checkpoint = (await repo.head('class')).state;
    expect(checkpoint.facts['guild-offer'], 'posted');
    expect(checkpoint.actorLocations['player'], 'loc:guild');
    expect(checkpoint.rpg!.attempts['compare-contracts'], 1);
    expect(checkpoint.actorLocations.entries.where((e) =>
        e.key != 'player' && e.value != 'loc:temple'), isNotEmpty);
    final exported = await repo.backups.exportAdventure('class');
    final restored = await repo.backups.restore(exported, newAdventureId: 'class-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  });


  test('M14 Villainess rebuild gives an ordinary noble bounded independent work and public evidence', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:villainess-rebuilt', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 19);
    final profiles = scenarioCharacters(scenario);
    expect(profiles, hasLength(16));
    expect(profiles.every((p) => (p.ageYears ?? 0) >= 18 &&
        p.initialLocationId != null && p.goals.length == 2 &&
        p.publicDescription.isNotEmpty && p.secrets.isNotEmpty), isTrue);
    expect(scenario.locations, hasLength(11));
    final world = WorldSimulationDefinition.fromScenario(scenario);
    expect(world.routines, hasLength(16));
    expect(world.tasks, hasLength(9));
    expect(world.timedEvents, hasLength(5));
    final social = SocialPolicyResolver(scenario);
    expect(social.forPair('player', 'npc:seraphina').romanceEligible, isTrue);
    expect(social.forPair('player', 'npc:elena').romanceEligible, isTrue);
    for (final protected in ['npc:beatrice', 'npc:elias', 'npc:celeste',
      'npc:vincent', 'npc:masked', 'npc:merrick']) {
      expect(social.forPair('player', protected).romanceEligible, isFalse);
    }
    await adventure('villainess', scenario, adultOptIn: true);
    final genesis = await repo.head('villainess');
    final opening = PlayerAction.opening();
    final plan = const LocalTurnPlanner().plan(
      scenario: scenario, before: genesis.state, action: opening,
      revision: 1, requestId: 'villainess-opening',
    );
    expect(plan.state.actorLocations['player'], 'loc:reception');
    expect(plan.state.actorLocations['npc:seraphina'], 'loc:reception');
    expect(plan.state.actorLocations['npc:elena'], 'loc:reception');
    expect(plan.state.rpg!.resources['credits'], 4);
    final request = const TurnContextBuilder().narration(
      intent: TurnIntent(
        requestId: 'villainess-opening', sourceId: 'villainess',
        expectedHead: 0, action: opening,
        profile: AiProfile(id: 'test-profile', provider: AiProvider.gemini,
          model: 'gemini-test'),
      ),
      scenario: scenario, before: genesis.state, planned: plan.state,
      history: const [],
    );
    expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
    expect(request.messages.last.text, isNot(contains(
        'He approved a replacement-sensor certificate')));
    expect(request.messages.last.text, isNot(contains(
        "The conservator's legal name is Iona Pell")));
    await planned('villainess', 'villainess-start', opening);
    await planned('villainess', 'ask-factor',
        PlayerAction.sayTo('npc:beatrice', 'What is the allowance?'));
    await planned('villainess', 'walk-workshop', PlayerAction.move('loc:workshop'));
    await planned('villainess', 'wait-repair-board', PlayerAction.wait(65));
    final board = (await repo.head('villainess')).state;
    expect(board.facts['repair-board'], 'posted');
    expect(board.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('paid lamp-repair commission')), isTrue);
    await planned('villainess', 'repair-lamp', PlayerAction.check('repair-lamp'));
    final earned = (await repo.head('villainess')).state;
    expect(earned.rpg!.attempts['repair-lamp'], 1);
    final success = earned.facts['lamp-repair'] == 'success';
    expect(earned.facts['lamp-repair'], isIn(['success', 'attempted']));
    expect(earned.rpg!.resources['credits'], success ? 6 : 3);
    expect(earned.rpg!.resources['focus'], 7);
    await planned('villainess', 'back-reception', PlayerAction.move('loc:reception'));
    await planned('villainess', 'walk-archive', PlayerAction.move('loc:archive'));
    await planned('villainess', 'wait-record-notice', PlayerAction.wait(90));
    final record = (await repo.head('villainess')).state;
    expect(record.facts['relay-bulletin'], 'posted');
    expect(record.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('No culprit has been established')), isTrue);
    await planned('villainess', 'read-record', PlayerAction.check('compare-catalog'));
    final checkpoint = (await repo.head('villainess')).state;
    expect(checkpoint.facts['catalog-result'], isIn(['success', 'attempted']));
    expect(checkpoint.actorLocations['player'], 'loc:archive');
    final exported = await repo.backups.exportAdventure('villainess');
    final restored = await repo.backups.restore(exported, newAdventureId: 'villainess-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  });


  test('M14 Bullies rebuild supports adult independent survival and bounded relay clues', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:bullies-rebuilt', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 21);
    final profiles = scenarioCharacters(scenario);
    expect(profiles, hasLength(5));
    expect(profiles.every((p) => (p.ageYears ?? 0) >= 20 &&
        p.initialLocationId == 'loc:arrival' && p.goals.length == 2 &&
        p.publicDescription.isNotEmpty && p.secrets.isNotEmpty), isTrue);
    expect(scenario.locations, hasLength(9));
    final world = WorldSimulationDefinition.fromScenario(scenario);
    expect(world.routines, hasLength(5));
    expect(world.tasks, hasLength(5));
    expect(world.timedEvents, hasLength(5));
    await adventure('bullies', scenario, adultOptIn: true);
    final genesis = await repo.head('bullies');
    final opening = PlayerAction.opening();
    final plan = const LocalTurnPlanner().plan(
      scenario: scenario, before: genesis.state, action: opening,
      revision: 1, requestId: 'bullies-opening',
    );
    expect(plan.state.actorLocations['player'], 'loc:arrival');
    for (final actor in profiles) {
      expect(plan.state.actorLocations[actor.id], 'loc:arrival');
    }
    expect(plan.state.rpg!.resources['stamina'], 8);
    expect(plan.state.rpg!.resources['focus'], 6);
    expect(plan.state.rpg!.inventory['ration'], 2);
    final request = const TurnContextBuilder().narration(
      intent: TurnIntent(
        requestId: 'bullies-opening', sourceId: 'bullies',
        expectedHead: 0, action: opening,
        profile: AiProfile(id: 'test-profile', provider: AiProvider.gemini,
          model: 'gemini-test'),
      ),
      scenario: scenario, before: genesis.state, planned: plan.state,
      history: const [],
    );
    expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
    expect(request.messages.last.text, isNot(contains(
        'She considered messaging the player after graduation')));
    await planned('bullies', 'bullies-start', opening);
    await planned('bullies', 'speak-riko',
        PlayerAction.sayTo('npc:riko', 'I need some space.'));
    await planned('bullies', 'walk-gallery', PlayerAction.move('loc:gallery'));
    await planned('bullies', 'walk-refuge', PlayerAction.move('loc:refuge'));
    await planned('bullies', 'wait-shelter', PlayerAction.wait(25));
    final shelter = (await repo.head('bullies')).state;
    expect(shelter.facts['shelter-panel'], 'ready');
    expect(shelter.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('bunks are separate')), isTrue);
    await planned('bullies', 'refuge-gallery', PlayerAction.move('loc:gallery'));
    await planned('bullies', 'walk-service', PlayerAction.move('loc:passage'));
    await planned('bullies', 'walk-vault', PlayerAction.move('loc:vault'));
    await planned('bullies', 'wait-locker', PlayerAction.wait(25));
    final locker = (await repo.head('bullies')).state;
    expect(locker.facts['reserve-panel'], 'ready');
    await planned('bullies', 'dispense-ration', PlayerAction.check('dispense-ration'));
    final supplied = (await repo.head('bullies')).state;
    expect(supplied.facts['ration-dispense'], isIn(['success', 'attempted']));
    expect(supplied.rpg!.attempts['dispense-ration'], 1);
    expect(supplied.rpg!.resources['focus'], 5);
    expect(supplied.rpg!.inventory['ration'],
        supplied.facts['ration-dispense'] == 'success' ? 3 : 2);
    await planned('bullies', 'vault-service', PlayerAction.move('loc:passage'));
    await planned('bullies', 'walk-relay', PlayerAction.move('loc:relay'));
    await planned('bullies', 'wait-beacon', PlayerAction.wait(60));
    final landing = (await repo.head('bullies')).state;
    expect(landing.facts['relay-panel'], 'ready');
    expect(landing.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('No return route has been established')), isTrue);
    await planned('bullies', 'beacon-test', PlayerAction.check('beacon-test'));
    final checkpoint = (await repo.head('bullies')).state;
    expect(checkpoint.actorLocations['player'], 'loc:relay');
    expect(checkpoint.facts['beacon-result'], isIn(['success', 'attempted']));
    expect(checkpoint.rpg!.resources['stamina'], 7);
    expect(checkpoint.rpg!.resources['focus'], 3);
    final exported = await repo.backups.exportAdventure('bullies');
    final restored = await repo.backups.restore(exported, newAdventureId: 'bullies-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  });


  test('M14 Tower has three settled floors, exclusive sponsorship and gated grade assessment', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:tower-rebuilt', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 22);
    final profiles = scenarioCharacters(scenario);
    expect(profiles, hasLength(15));
    expect(profiles.every((p) => p.initialLocationId != null &&
        p.goals.length == 2 && p.publicDescription.isNotEmpty &&
        p.secrets.isNotEmpty), isTrue);
    final social = SocialPolicyResolver(scenario);
    for (final id in ['npc:guide', 'npc:guardian', 'npc:whisperer',
      'npc:masked', 'npc:han', 'npc:hollow']) {
      expect(social.forPair('player', id).romanceEligible, isFalse);
    }
    expect(social.forPair('player', 'npc:sera').romanceEligible, isTrue);
    final world = WorldSimulationDefinition.fromScenario(scenario);
    expect(scenario.locations, hasLength(16));
    expect(world.routines, hasLength(15));
    expect(world.tasks, hasLength(10));
    expect(world.timedEvents, hasLength(8));
    await adventure('tower', scenario, adultOptIn: true);
    final genesis = await repo.head('tower');
    final opening = PlayerAction.opening();
    final plan = const LocalTurnPlanner().plan(
      scenario: scenario, before: genesis.state, action: opening,
      revision: 1, requestId: 'tower-opening',
    );
    expect(plan.state.actorLocations['player'], 'loc:arrival');
    expect(plan.state.actorLocations['npc:sera'], 'loc:arrival');
    expect(plan.state.rpg!.resources['scrip'], 4);
    final request = const TurnContextBuilder().narration(
      intent: TurnIntent(
        requestId: 'tower-opening', sourceId: 'tower', expectedHead: 0,
        action: opening,
        profile: AiProfile(id: 'test-profile', provider: AiProvider.gemini,
          model: 'gemini-test'),
      ), scenario: scenario, before: genesis.state, planned: plan.state,
      history: const [],
    );
    expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
    expect(request.messages.last.text, isNot(contains(
        "His missing partner's last name was Havel")));
    await planned('tower', 'tower-start', opening);
    await planned('tower', 'ask-sera',
        PlayerAction.sayTo('npc:sera', 'Shall we check the public notices?'));
    await planned('tower', 'go-hall', PlayerAction.move('loc:hall'));
    await planned('tower', 'wait-intake', PlayerAction.wait(20));
    await planned('tower', 'register', PlayerAction.check('register-e'));
    expect((await repo.head('tower')).state.facts['grade'], 'E');
    await planned('tower', 'go-embassy', PlayerAction.move('loc:embassy'));
    await planned('tower', 'wait-offers', PlayerAction.wait(30));
    await planned('tower', 'take-contract', PlayerAction.check('cartographer-contract'));
    final sponsored = (await repo.head('tower')).state;
    expect(sponsored.facts['sponsor'], 'cartographer');
    expect(sponsored.facts['sponsor-duty'], 'survey');
    expect(sponsored.rpg!.resources['scrip'], 7);
    await expectLater(planned('tower', 'second-contract',
        PlayerAction.check('waywarden-contract')), throwsFormatException);
    await planned('tower', 'lift-one', PlayerAction.move('loc:lift-one'));
    await planned('tower', 'visit-winter', PlayerAction.move('loc:wintergate'));
    await planned('tower', 'visit-bridge', PlayerAction.move('loc:thermal'));
    await planned('tower', 'wait-bridge', PlayerAction.wait(50));
    await expectLater(planned('tower', 'skip-threshold',
        PlayerAction.check('winter-trial')), throwsFormatException);
    await planned('tower', 'return-wintergate', PlayerAction.move('loc:wintergate'));
    await planned('tower', 'visit-hinge', PlayerAction.move('loc:hingegate'));
    await planned('tower', 'visit-archive', PlayerAction.move('loc:archive'));
    await planned('tower', 'map-duty', PlayerAction.check('cartographer-duty'));
    final duty = (await repo.head('tower')).state;
    expect(duty.facts['sponsor-duty'], isIn(['survey', 'fulfilled']));
    expect(duty.rpg!.resources['scrip'],
        duty.facts['sponsor-duty'] == 'fulfilled' ? 9 : 7);
    await planned('tower', 'visit-council', PlayerAction.move('loc:council'));
    await planned('tower', 'wait-review', PlayerAction.wait(100));
    await expectLater(planned('tower', 'skip-assessments',
        PlayerAction.check('certify-d')), throwsFormatException);
    final checkpoint = (await repo.head('tower')).state;
    expect(checkpoint.facts['grade'], 'E');
    expect(checkpoint.actorLocations['player'], 'loc:council');
    final exported = await repo.backups.exportAdventure('tower');
    final restored = await repo.backups.restore(exported, newAdventureId: 'tower-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  });


  test('M14 Hollow Crown has coherent adult succession, independent preferences and evidence-gated referral', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:hollow-crown-rebuilt', revision: 1);
    expect(jsonObject(scenario.source['playerSocial'])['ageYears'], 24);
    final profiles = scenarioCharacters(scenario);
    expect(profiles, hasLength(16));
    expect(profiles.every((p) => (p.ageYears ?? 0) >= 18 &&
        p.initialLocationId != null && p.goals.length == 2 &&
        p.publicDescription.isNotEmpty && p.secrets.isNotEmpty), isTrue);
    final ages = {for (final actor in profiles) actor.id: actor.ageYears};
    expect(ages['npc:elara'], 28);
    expect(ages['npc:lucien'], 26);
    expect(ages['npc:mirelle'], 19);
    expect(scenario.locations, hasLength(12));
    final world = WorldSimulationDefinition.fromScenario(scenario);
    expect(world.routines, hasLength(16));
    expect(world.tasks, hasLength(12));
    expect(world.timedEvents, hasLength(8));
    final social = SocialPolicyResolver(scenario);
    expect(social.forPair('player', 'npc:elara').romanceEligible, isTrue);
    expect(social.forPair('player', 'npc:edric').romanceEligible, isFalse);
    expect(social.forPair('player', 'npc:voss').romanceEligible, isFalse);
    await adventure('crown', scenario, adultOptIn: true);
    final genesis = await repo.head('crown');
    final opening = PlayerAction.opening();
    final plan = const LocalTurnPlanner().plan(
      scenario: scenario, before: genesis.state, action: opening,
      revision: 1, requestId: 'crown-opening',
    );
    expect(plan.state.actorLocations['player'], 'loc:council');
    expect(plan.state.actorLocations['npc:elara'], 'loc:council');
    expect(plan.state.actorLocations['npc:lucien'], 'loc:council');
    expect(plan.state.actorLocations['npc:mirelle'], 'loc:council');
    expect(plan.state.rpg!.resources['crowns'], 6);
    final request = const TurnContextBuilder().narration(
      intent: TurnIntent(
        requestId: 'crown-opening', sourceId: 'crown', expectedHead: 0,
        action: opening,
        profile: AiProfile(id: 'test-profile', provider: AiProvider.gemini,
          model: 'gemini-test'),
      ), scenario: scenario, before: genesis.state, planned: plan.state,
      history: const [],
    );
    expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
    expect(request.messages.last.text, isNot(contains(
        'Voss knowingly caused the king')));
    await planned('crown', 'crown-start', opening);
    await planned('crown', 'testimony', PlayerAction.sayTo('npc:edric',
        'I delivered the accounts and left before the final watch.'));
    await planned('crown', 'wait-hearing', PlayerAction.wait(30));
    await planned('crown', 'independent-preference', PlayerAction.check('endorse-civic'));
    expect((await repo.head('crown')).state.facts['preference'], 'civic-compact');
    await expectLater(planned('crown', 'conflicting-preference',
        PlayerAction.check('endorse-elara')), throwsFormatException);
    await expectLater(planned('crown', 'premature-referral',
        PlayerAction.check('refer-case')), throwsFormatException);
    await planned('crown', 'go-palace', PlayerAction.move('loc:palace'));
    await planned('crown', 'go-guard', PlayerAction.move('loc:guard'));
    await planned('crown', 'wait-guard', PlayerAction.wait(60));
    await planned('crown', 'obtain-guard', PlayerAction.check('guard-extract'));
    expect((await repo.head('crown')).state.facts['guard-evidence'], 'verified');
    await planned('crown', 'back-court', PlayerAction.move('loc:palace'));
    await planned('crown', 'go-temple', PlayerAction.move('loc:temple'));
    await planned('crown', 'wait-temple', PlayerAction.wait(30));
    await planned('crown', 'obtain-temple', PlayerAction.check('temple-extract'));
    await planned('crown', 'go-relief', PlayerAction.move('loc:relief'));
    await planned('crown', 'wait-relief', PlayerAction.wait(30));
    await planned('crown', 'fund-kitchen', PlayerAction.check('fund-relief'));
    final funded = (await repo.head('crown')).state;
    expect(funded.facts['relief-contribution'], 'funded');
    expect(funded.rpg!.resources['crowns'], 4);
    expect(funded.facts['preference'], 'civic-compact');
    await expectLater(planned('crown', 'repeat-donation',
        PlayerAction.check('fund-relief')), throwsFormatException);
    await planned('crown', 'relief-temple', PlayerAction.move('loc:temple'));
    await planned('crown', 'temple-palace', PlayerAction.move('loc:palace'));
    await planned('crown', 'go-records', PlayerAction.move('loc:records'));
    await planned('crown', 'obtain-warrants', PlayerAction.check('warrant-extract'));
    await planned('crown', 'records-archive', PlayerAction.move('loc:archive'));
    await planned('crown', 'return-council', PlayerAction.move('loc:council'));
    await planned('crown', 'wait-panel', PlayerAction.wait(60));
    await planned('crown', 'submit-dossier', PlayerAction.check('refer-case'));
    final checkpoint = (await repo.head('crown')).state;
    expect(checkpoint.facts['guard-evidence'], 'verified');
    expect(checkpoint.facts['temple-evidence'], 'verified');
    expect(checkpoint.facts['warrant-evidence'], 'verified');
    expect(checkpoint.facts['case-review'], 'referred');
    expect(checkpoint.facts['case-finding'], 'keeper-referred');
    expect(checkpoint.rpg!.resources['focus'], 4);
    expect(checkpoint.rpg!.resources['crowns'], 4);
    final exported = await repo.backups.exportAdventure('crown');
    final restored = await repo.backups.restore(exported, newAdventureId: 'crown-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  });


  Future<void> advanceTo(String id, int minute) async {
    var head = await repo.head(id);
    while (head.state.minute < minute) {
      final amount = (minute - head.state.minute).clamp(1, 1440).toInt();
      await planned(id, 'advance-$minute-${head.revision}', PlayerAction.wait(amount));
      head = await repo.head(id);
    }
  }

  Future<void> walk(String id, List<String> places) async {
    for (final place in places) {
      final head = await repo.head(id);
      await planned(id, 'walk-${head.revision}', PlayerAction.move('loc:$place'));
    }
  }

  Future<void> recordedCheck(String id, String check) async {
    final head = await repo.head(id);
    await planned(id, '$check-${head.revision}', PlayerAction.check(check));
  }

  Future<void> retryUntil(String id, String check, String key, String value,
      {int attempts = 3}) async {
    for (var i = 0; i < attempts; i++) {
      await recordedCheck(id, check);
      if ((await repo.head(id)).state.facts[key] == value) return;
    }
    expect((await repo.head(id)).state.facts[key], value);
  }

  Future<void> verifyRoundTrip(String id) async {
    final checkpoint = (await repo.head(id)).state;
    final exported = await repo.backups.exportAdventure(id);
    final restored = await repo.backups.restore(exported, newAdventureId: '$id-restored');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()),
        canonicalJson(checkpoint.toJson()));
  }

  test('M14 final four scenarios have authored adult boundaries, placements and bounded opening context', () async {
    await repo.scenarios.installBuiltIns();
    for (final expected in const [
      ('legacy:ninth-hour-rebuilt', 21, 13, 10, 8, 6, 'loc:corner'),
      ('legacy:ellen-rebuilt', 26, 13, 10, 8, 7, 'loc:ops'),
      ('legacy:analog-heart-rebuilt', 24, 14, 11, 10, 8, 'loc:station'),
      ('legacy:last-light-rebuilt', 23, 11, 13, 9, 9, 'loc:entrance'),
    ]) {
      final scenario = await repo.scenarios.getScenario(expected.$1, revision: 1);
      expect(jsonObject(scenario.source['playerSocial'])['ageYears'], expected.$2);
      final profiles = scenarioCharacters(scenario);
      expect(profiles, hasLength(expected.$3));
      expect(profiles.every((p) => p.initialLocationId != null &&
          p.goals.length == 2 && p.publicDescription.isNotEmpty &&
          p.publicPersonality.isNotEmpty && p.secrets.isNotEmpty), isTrue);
      expect(scenario.locations, hasLength(expected.$4));
      final world = WorldSimulationDefinition.fromScenario(scenario);
      expect(world.routines, hasLength(expected.$3));
      expect(world.tasks, hasLength(expected.$5));
      expect(world.timedEvents, hasLength(expected.$6));
      final social = SocialPolicyResolver(scenario);
      for (final actor in profiles.where((p) => (p.ageYears ?? 0) < 18)) {
        expect(social.forPair('player', actor.id).romanceEligible, isFalse);
      }
      final id = 'profile-${expected.$2}';
      await adventure(id, scenario, adultOptIn: true);
      final genesis = await repo.head(id);
      final opening = PlayerAction.opening();
      final plan = const LocalTurnPlanner().plan(
        scenario: scenario, before: genesis.state, action: opening,
        revision: 1, requestId: '$id-open',
      );
      expect(plan.state.actorLocations['player'], expected.$7);
      expect(plan.state.characters, hasLength(expected.$3));
      final request = const TurnContextBuilder().narration(
        intent: TurnIntent(
          requestId: '$id-open', sourceId: id, expectedHead: 0,
          action: opening, profile: AiProfile(
            id: 'test-profile', provider: AiProvider.gemini, model: 'gemini-test',
          ),
        ),
        scenario: scenario, before: genesis.state, planned: plan.state,
        history: const [],
      );
      expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
      for (final actor in profiles) {
        for (final secret in actor.secrets) {
          expect(request.messages.last.text, isNot(contains(secret)));
        }
      }
    }
  });

  test('M14 Ninth Hour records three separate nights and mutually exclusive archival requests', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:ninth-hour-rebuilt', revision: 1);
    await adventure('ninth', scenario, adultOptIn: true);
    await planned('ninth', 'open-ninth', PlayerAction.opening());
    await advanceTo('ninth', 2);
    final first = (await repo.head('ninth')).state;
    expect(first.facts['night-one'], 'changed');
    expect(first.facts['night-two'], isNull);
    expect(first.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('first 21:00 transition')), isTrue);
    await recordedCheck('ninth', 'record-shop');
    await walk('ninth', ['library']);
    await advanceTo('ninth', 1441);
    final second = (await repo.head('ninth')).state;
    expect(second.facts['night-two'], 'changed');
    expect(second.facts['night-three'], isNull);
    expect(second.knowledge.values.any((k) => k.holderId == 'player' &&
        k.claim.contains('second recorded 21:00')), isTrue);
    await recordedCheck('ninth', 'record-second');
    await walk('ninth', ['archive', 'station']);
    await advanceTo('ninth', 2881);
    expect((await repo.head('ninth')).state.facts['night-three'], 'changed');
    await recordedCheck('ninth', 'record-third');
    await walk('ninth', ['white-room']);
    await advanceTo('ninth', 2910);
    await recordedCheck('ninth', 'preserve-records');
    final checkpoint = (await repo.head('ninth')).state;
    expect(checkpoint.facts['request-status'], 'filed');
    expect(checkpoint.facts['archive-choice'], 'preserve');
    await expectLater(recordedCheck('ninth', 'review-records'), throwsFormatException);
    expect(SocialPolicyResolver(scenario).forPair('player', 'npc:child').romanceEligible, isFalse);
    await verifyRoundTrip('ninth');
  });

  test('M14 ELLEN verifies bounded recovery, local communication and independent authority', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:ellen-rebuilt', revision: 1);
    await adventure('ellen', scenario, adultOptIn: true);
    await planned('ellen', 'open-ellen', PlayerAction.opening());
    final social = SocialPolicyResolver(scenario);
    expect(social.forPair('player', 'npc:ellen').romanceEligible, isTrue);
    expect(social.forPair('player', 'npc:signal').romanceEligible, isFalse);
    await planned('ellen', 'speak-ellen', PlayerAction.sayTo('npc:ellen', 'What is the local status?'));
    await expectLater(planned('ellen', 'unreachable-remote',
        PlayerAction.sayTo('npc:victor', 'Can you hear me?')), throwsFormatException);
    await walk('ellen', ['junction', 'engineering']);
    await advanceTo('ellen', 20);
    await recordedCheck('ellen', 'inspect-bus');
    await retryUntil('ellen', 'restore-bus', 'bus-status', 'stable');
    await walk('ellen', ['life-support']);
    await advanceTo('ellen', 45);
    await recordedCheck('ellen', 'verify-air');
    expect((await repo.head('ellen')).state.facts['air-status'], 'verified');
    await walk('ellen', ['junction', 'infirmary']);
    await advanceTo('ellen', 65);
    await recordedCheck('ellen', 'check-crew');
    await walk('ellen', ['junction', 'comms']);
    await advanceTo('ellen', 90);
    await planned('ellen', 'speak-remote', PlayerAction.sayTo('npc:victor', 'What are your public terms?'));
    await recordedCheck('ellen', 'send-distress');
    expect((await repo.head('ellen')).state.facts['distress'], 'sent');
    await walk('ellen', ['junction', 'ops']);
    await advanceTo('ellen', 135);
    await recordedCheck('ellen', 'file-consent-review');
    final checkpoint = (await repo.head('ellen')).state;
    expect(checkpoint.facts['authority-choice'], 'independent-review');
    expect(checkpoint.facts['authority-review-filed'], 'yes');
    expect(checkpoint.rpg!.resources['air'], inInclusiveRange(0, 8));
    expect(checkpoint.rpg!.resources['power'], inInclusiveRange(0, 10));
    await expectLater(recordedCheck('ellen', 'file-command-review'), throwsFormatException);
    await verifyRoundTrip('ellen');
  });

  test('M14 Analog Heart records voluntary public evidence and relief independently of relationships', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:analog-heart-rebuilt', revision: 1);
    await adventure('analog', scenario, adultOptIn: true);
    await planned('analog', 'open-analog', PlayerAction.opening());
    await planned('analog', 'ask-mira', PlayerAction.sayTo('npc:mira', 'What information do you want?'));
    final social = SocialPolicyResolver(scenario);
    expect(social.forPair('player', 'npc:mira').romanceEligible, isTrue);
    expect(social.forPair('player', 'npc:architect').romanceEligible, isFalse);
    await walk('analog', ['arcade', 'advocacy']);
    await advanceTo('analog', 130);
    await recordedCheck('analog', 'copy-statement');
    await recordedCheck('analog', 'fund-community');
    expect((await repo.head('analog')).state.rpg!.resources['credits'], 4);
    await walk('analog', ['arcade', 'market', 'university']);
    await advanceTo('analog', 150);
    await recordedCheck('analog', 'copy-registry');
    await walk('analog', ['market', 'helix']);
    await advanceTo('analog', 155);
    await recordedCheck('analog', 'copy-response');
    await walk('analog', ['civic']);
    await advanceTo('analog', 220);
    await expectLater(recordedCheck('analog', 'file-review'), throwsFormatException);
    await walk('analog', ['records']);
    await retryUntil('analog', 'compare-classification', 'comparison', 'verified');
    await walk('analog', ['civic']);
    await recordedCheck('analog', 'file-review');
    final checkpoint = (await repo.head('analog')).state;
    expect(checkpoint.facts['dossier'], 'filed');
    expect(checkpoint.facts['review-choice'], 'independent');
    await expectLater(recordedCheck('analog', 'file-mediation'), throwsFormatException);
    await verifyRoundTrip('analog');
  });

  test('M14 Last Light supports independent supplies, bounded danger and a verified local relay', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:last-light-rebuilt', revision: 1);
    final social = SocialPolicyResolver(scenario);
    expect(social.forPair('player', 'npc:mika').romanceEligible, isFalse);
    await adventure('last-light', scenario, adultOptIn: true);
    await planned('last-light', 'open-last-light', PlayerAction.opening());
    await planned('last-light', 'ask-june',
        PlayerAction.sayTo('npc:june', 'What is the public shelter policy?'));
    await walk('last-light', ['shelter', 'stores']);
    await advanceTo('last-light', 25);
    await recordedCheck('last-light', 'claim-reserve');
    expect((await repo.head('last-light')).state.rpg!.resources['supplies'], 6);
    await walk('last-light', ['garage']);
    await advanceTo('last-light', 45);
    await retryUntil('last-light', 'module-test', 'module-status', 'verified');
    await walk('last-light', ['walkway', 'radio', 'checkpoint']);
    await advanceTo('last-light', 90);
    await recordedCheck('last-light', 'review-contact');
    await walk('last-light', ['radio']);
    await advanceTo('last-light', 115);
    await retryUntil('last-light', 'relay-test', 'relay-status', 'verified');
    await advanceTo('last-light', 200);
    final relay = (await repo.head('last-light')).state;
    if (relay.rpg!.resources['power']! < 1) {
      await planned('last-light', 'spare-cell', PlayerAction.useItem('cell'));
    }
    await recordedCheck('last-light', 'send-status');
    expect((await repo.head('last-light')).state.facts['status-packet'], 'sent');
    await walk('last-light', ['walkway', 'garage', 'courtyard']);
    final before = (await repo.head('last-light')).state.rpg!;
    if (before.resources['effort']! < 2) {
      await planned('last-light', 'rest-before-yard', PlayerAction.useItem('ration'));
    }
    final starting = (await repo.head('last-light')).state.rpg!;
    await recordedCheck('last-light', 'courtyard-encounter');
    final checkpoint = (await repo.head('last-light')).state;
    expect(checkpoint.facts['yard-encounter'], 'resolved');
    final recovered = checkpoint.facts['yard-result'] == 'recovered';
    expect(checkpoint.facts['yard-result'], isIn(['recovered', 'withdrawn']));
    expect(checkpoint.rpg!.resources['effort'],
        (starting.resources['effort']! - (recovered ? 2 : 3)).clamp(0, 8));
    expect(checkpoint.rpg!.resources['supplies'],
        (starting.resources['supplies']! + (recovered ? 2 : 0)).clamp(0, 10));
    await expectLater(recordedCheck('last-light', 'courtyard-encounter'), throwsFormatException);
    await verifyRoundTrip('last-light');
  });


  test('M14B original stories install with complete adult profiles and bounded opening context', () async {
    await repo.scenarios.installBuiltIns();
    for (final expected in const [
      ('legacy:adventurers-under-one-roof', 23, 10, 11, 9, 8, 'loc:common'),
      ('legacy:ones-they-cast-aside', 25, 11, 12, 10, 9, 'loc:hearth'),
      ('legacy:only-human-beyond-border', 24, 11, 12, 10, 9, 'loc:gate'),
    ]) {
      final scenario = await repo.scenarios.getScenario(expected.$1, revision: 1);
      expect(jsonObject(scenario.source['playerSocial'])['ageYears'], expected.$2);
      final profiles = scenarioCharacters(scenario);
      expect(profiles, hasLength(expected.$3));
      expect(profiles.every((p) => (p.ageYears ?? 0) >= 18 &&
          p.initialLocationId != null && p.goals.length == 2 &&
          p.publicDescription.isNotEmpty && p.publicPersonality.isNotEmpty &&
          p.secrets.isNotEmpty), isTrue);
      expect(scenario.locations, hasLength(expected.$4));
      final world = WorldSimulationDefinition.fromScenario(scenario);
      expect(world.routines, hasLength(expected.$3));
      expect(world.tasks, hasLength(expected.$5));
      expect(world.timedEvents, hasLength(expected.$6));
      final id = 'original-${expected.$2}';
      await adventure(id, scenario, adultOptIn: true);
      final genesis = await repo.head(id);
      final opening = PlayerAction.opening();
      final plan = const LocalTurnPlanner().plan(
        scenario: scenario, before: genesis.state, action: opening,
        revision: 1, requestId: '$id-open',
      );
      expect(plan.state.actorLocations['player'], expected.$7);
      expect(plan.state.characters, hasLength(expected.$3));
      final request = const TurnContextBuilder().narration(
        intent: TurnIntent(
          requestId: '$id-open', sourceId: id, expectedHead: 0,
          action: opening, profile: AiProfile(
            id: 'test-profile', provider: AiProvider.gemini, model: 'gemini-test',
          ),
        ),
        scenario: scenario, before: genesis.state, planned: plan.state,
        history: const [],
      );
      expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
      for (final actor in profiles) {
        for (final secret in actor.secrets) {
          expect(request.messages.last.text, isNot(contains(secret)));
        }
      }
    }
  });

  test('M14B boarding house supports optional rent, paid work and bounded guild progress', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:adventurers-under-one-roof', revision: 1);
    await adventure('house', scenario, adultOptIn: true);
    await planned('house', 'open-house', PlayerAction.opening());
    await planned('house', 'ask-marit', PlayerAction.sayTo('npc:marit', 'What are the room terms?'));
    await advanceTo('house', 15);
    await recordedCheck('house', 'rent-room');
    expect((await repo.head('house')).state.rpg!.resources['coins'], 4);
    await walk('house', ['market', 'inn']);
    await expectLater(recordedCheck('house', 'rent-inn'), throwsFormatException);
    await walk('house', ['market', 'guild']);
    await advanceTo('house', 30);
    await recordedCheck('house', 'register');
    await walk('house', ['bridge', 'marsh']);
    await advanceTo('house', 100);
    await expectLater(recordedCheck('house', 'marsh-encounter'), throwsFormatException);
    await walk('house', ['bridge']);
    await retryUntil('house', 'bridge-test', 'bridge-job', 'passed');
    await walk('house', ['marsh']);
    // Exercise both possible outcomes without making a test depend on victory.
    await recordedCheck('house', 'marsh-encounter');
    final encounter = (await repo.head('house')).state;
    expect(encounter.facts['marsh-job'], isIn(['open', 'complete']));
    expect(encounter.rpg!.resources['coins'],
        encounter.facts['marsh-job'] == 'complete' ? 9 : 4);
    await walk('house', ['bridge', 'guild', 'market', 'common', 'workshop']);
    // Restore finite resources before the independent house repair route.
    await planned('house', 'rest-house', PlayerAction.useItem('meal'));
    await retryUntil('house', 'roof-inspect', 'roof-inspected', 'yes');
    await walk('house', ['common']);
    await advanceTo('house', 160);
    final coins = (await repo.head('house')).state.rpg!.resources['coins']!;
    await recordedCheck('house', 'fund-roof');
    final checkpoint = (await repo.head('house')).state;
    expect(checkpoint.facts['roof-fund'], 'committed');
    expect(checkpoint.facts['lodging'], 'kettle');
    expect(checkpoint.rpg!.resources['coins'], coins - 3);
    await expectLater(recordedCheck('house', 'fund-roof'), throwsFormatException);
    await verifyRoundTrip('house');
  });

  test('M14B revenge evidence route restores local standing without compulsory company membership', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:ones-they-cast-aside', revision: 1);
    await adventure('cast-aside', scenario, adultOptIn: true);
    await planned('cast-aside', 'open-cast-aside', PlayerAction.opening());
    await planned('cast-aside', 'speak-isara', PlayerAction.sayTo('npc:isara', 'What work is available?'));
    await walk('cast-aside', ['market', 'oathcourt']);
    await advanceTo('cast-aside', 150);
    await expectLater(recordedCheck('cast-aside', 'expose-order'), throwsFormatException);
    await walk('cast-aside', ['market']);
    await recordedCheck('cast-aside', 'copy-receipt');
    await walk('cast-aside', ['archive']);
    await recordedCheck('cast-aside', 'copy-draft');
    await walk('cast-aside', ['market', 'gate', 'ashwood', 'relay']);
    await expectLater(recordedCheck('cast-aside', 'recover-tally'), throwsFormatException);
    await walk('cast-aside', ['ashwood']);
    await retryUntil('cast-aside', 'wraith-encounter', 'wraith', 'cleared');
    await walk('cast-aside', ['relay']);
    await recordedCheck('cast-aside', 'recover-tally');
    await walk('cast-aside', ['ashwood', 'gate', 'market', 'oathcourt']);
    await recordedCheck('cast-aside', 'expose-order');
    final reviewed = (await repo.head('cast-aside')).state;
    expect(reviewed.facts['choice'], 'expose');
    expect(reviewed.facts['local-standing'], 'restored');
    expect(reviewed.facts['marshal-review'], 'referred');
    expect(reviewed.facts['company'], isNull);
    await expectLater(recordedCheck('cast-aside', 'leave-feud'), throwsFormatException);
    await advanceTo('cast-aside', 210);
    final coins = (await repo.head('cast-aside')).state.rpg!.resources['coins']!;
    await recordedCheck('cast-aside', 'free-company');
    expect((await repo.head('cast-aside')).state.facts['company'], 'registered');
    expect((await repo.head('cast-aside')).state.rpg!.resources['coins'], coins - 3);
    await verifyRoundTrip('cast-aside');
  });

  test('M14B revenge challenge and independent routes have distinct canonical outcomes', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:ones-they-cast-aside', revision: 1);
    await adventure('challenge', scenario, adultOptIn: true);
    await planned('challenge', 'open-challenge', PlayerAction.opening());
    await walk('challenge', ['yard']);
    await advanceTo('challenge', 35);
    await retryUntil('challenge', 'practice', 'practice', 'passed');
    await walk('challenge', ['oathcourt']);
    await advanceTo('challenge', 150);
    await recordedCheck('challenge', 'choose-challenge');
    await walk('challenge', ['yard']);
    await advanceTo('challenge', 170);
    await recordedCheck('challenge', 'oath-duel');
    final duel = (await repo.head('challenge')).state;
    expect(duel.facts['duel-result'], isIn(['won', 'lost']));
    expect(duel.facts['challenge-resolved'], 'yes');
    expect(duel.facts['marshal-review'], isNull);
    await adventure('independent', scenario, adultOptIn: true);
    await planned('independent', 'open-independent', PlayerAction.opening());
    await walk('independent', ['market', 'oathcourt']);
    await advanceTo('independent', 150);
    await recordedCheck('independent', 'leave-feud');
    final independent = (await repo.head('independent')).state;
    expect(independent.facts['choice'], 'independent');
    expect(independent.facts['route-resolved'], 'yes');
    expect(independent.facts['challenge-resolved'], isNull);
    expect(independent.facts['local-standing'], isNull);
  });

  test('M14B border story records independent guest life, local residence and gate evidence', () async {
    await repo.scenarios.installBuiltIns();
    final scenario = await repo.scenarios.getScenario('legacy:only-human-beyond-border', revision: 1);
    final social = SocialPolicyResolver(scenario);
    expect(social.forPair('player', 'npc:sylune').romanceEligible, isTrue);
    expect(social.forPair('player', 'npc:dharan').romanceEligible, isFalse);
    await adventure('border', scenario, adultOptIn: true);
    await planned('border', 'open-border', PlayerAction.opening());
    await planned('border', 'ask-vespera', PlayerAction.sayTo('npc:vespera', 'How do guest terms work?'));
    await advanceTo('border', 15);
    await recordedCheck('border', 'register-guest');
    await walk('border', ['market', 'council']);
    await advanceTo('border', 150);
    await expectLater(recordedCheck('border', 'settle'), throwsFormatException);
    await walk('border', ['market', 'workshop']);
    await retryUntil('border', 'lens-assess', 'lens-status', 'verified');
    await walk('border', ['market', 'council']);
    await recordedCheck('border', 'settle');
    expect((await repo.head('border')).state.facts['status'], 'resident');
    expect((await repo.head('border')).state.rpg!.resources['tokens'], 1);
    await expectLater(recordedCheck('border', 'travel-permit'), throwsFormatException);
    await walk('border', ['archive', 'lanterns', 'grove']);
    await recordedCheck('border', 'copy-inscription');
    await walk('border', ['lanterns', 'archive']);
    await recordedCheck('border', 'copy-truce');
    await walk('border', ['old-gate']);
    await advanceTo('border', 185);
    // The study may be inconclusive without ever opening a new route.
    await recordedCheck('border', 'gate-compare');
    final checkpoint = (await repo.head('border')).state;
    expect(checkpoint.facts['gate-result'], isIn(['verified', 'inconclusive']));
    expect(checkpoint.facts['guest-registered'], 'yes');
    expect(checkpoint.facts['settlement-recorded'], 'yes');
    expect(checkpoint.actorLocations['player'], 'loc:old-gate');
    await verifyRoundTrip('border');
  });

  test(
    'incomplete drafts persist, require repair, then become immutable receipts',
    () async {
      var draft = await creator.create(
        draftId: 'draft',
        scenarioId: 'new-story',
      );
      expect(draft.version, 1);
      expect((await creator.validate('draft')).isValid, isFalse);
      await expectLater(
        creator.publish('draft', expectedVersion: 1),
        throwsFormatException,
      );
      expect(await repo.scenarios.listScenarios(), isEmpty);
      await reopen();
      draft = await creator.reopen('draft');
      draft = await creator.save(
        draft.update(title: 'An authored beginning'),
        expectedVersion: 1,
      );
      expect(draft.version, 2);
      expect((await creator.validate('draft')).isValid, isTrue);
      final publication = await creator.publish('draft', expectedVersion: 2);
      expect(publication.alreadyStored, isFalse);
      expect(publication.definition.revision, 1);
      expect(
        (await creator.publish('draft', expectedVersion: 2)).alreadyStored,
        isTrue,
      );
      final receipt = await creator.reopen('draft');
      expect(receipt.version, 2);
      expect(receipt.publishedRevision, 1);
      expect(() => receipt.update(title: 'Changed'), throwsStateError);
      await expectLater(
        creator.save(draft.update(title: 'Stale'), expectedVersion: 2),
        throwsStateError,
      );
      expect(await repo.scenarios.listDrafts(), isEmpty);
      expect(
        await repo.scenarios.listDrafts(includePublished: true),
        hasLength(1),
      );
      expect(await repo.list(), isEmpty);
    },
  );

  test('draft saves and deletion reject stale versions without losing current content', () async {
    final first = await creator.create(
      draftId: 'draft',
      scenarioId: 'new-story',
      title: 'First',
    );
    final second = await creator.save(
      first.update(title: 'Second'),
      expectedVersion: first.version,
    );
    await expectLater(
      creator.save(first.update(title: 'Lost edit'), expectedVersion: 1),
      throwsA(isA<DraftVersionConflict>()),
    );
    await expectLater(
      repo.scenarios.deleteDraft('draft', expectedVersion: 1),
      throwsA(isA<DraftVersionConflict>()),
    );
    expect((await creator.reopen('draft')).document['title'], 'Second');
    await repo.scenarios.deleteDraft('draft', expectedVersion: second.version);
    expect(await repo.scenarios.listDrafts(), isEmpty);
  });

  test(
    'competing publications cannot replace the same immutable revision',
    () async {
      final original = _scenario();
      await repo.scenarios.publishScenario(
        definition: original,
        expectedLatestRevision: 0,
      );
      final first = await creator.edit(
        draftId: 'first',
        scenarioId: original.id,
      );
      final second = await creator.edit(
        draftId: 'second',
        scenarioId: original.id,
      );
      final firstSaved = await creator.save(
        first.update(title: 'First edit'),
        expectedVersion: 1,
      );
      final secondSaved = await creator.save(
        second.update(title: 'Second edit'),
        expectedVersion: 1,
      );
      Future<bool> publish(String id, int version) async {
        try {
          await creator.publish(id, expectedVersion: version);
          return true;
        } on ScenarioContentConflict {
          return false;
        } on ScenarioRevisionConflict {
          return false;
        }
      }

      final results = await Future.wait([
        publish('first', firstSaved.version),
        publish('second', secondSaved.version),
      ]);
      expect(results.where((result) => result), hasLength(1));
      expect(await repo.scenarios.listScenarioRevisions(original.id), [1, 2]);
      expect(await repo.scenarios.listDrafts(), hasLength(1));
      expect(
        canonicalJson(
          (await repo.scenarios.getScenario(original.id, revision: 1)).toJson(),
        ),
        canonicalJson(original.toJson()),
      );
    },
  );

  test('publishing rules leaves existing adventures and their future turns on the selected revision', () async {
    final original = _scenario();
    await repo.scenarios.publishScenario(
      definition: original,
      expectedLatestRevision: 0,
    );
    await adventure('old', original);
    final opening = await planned('old', 'open', PlayerAction.opening());
    final before = canonicalJson(opening.state.toJson());
    var draft = await creator.edit(draftId: 'edit', scenarioId: original.id);
    draft = await creator.save(
      draft.update(title: 'Revised archive').withSourceField('experience', {
        'entryLocationId': 'garden',
        'allowedActions': ['wait'],
      }),
      expectedVersion: draft.version,
    );
    final revised = (await creator.publish(
      'edit',
      expectedVersion: draft.version,
    )).definition;
    expect(revised.revision, 2);
    expect(canonicalJson((await repo.head('old')).state.toJson()), before);
    expect((await repo.scenarioFor('old')).revision, 1);
    expect(
      (await planned(
        'old',
        'move',
        PlayerAction.move('garden'),
      )).state.actorLocations['player'],
      'garden',
    );
    await adventure('new', revised);
    expect(
      (await planned(
        'new',
        'new-open',
        PlayerAction.opening(),
      )).state.actorLocations['player'],
      'garden',
    );
    await expectLater(
      planned('new', 'new-move', PlayerAction.move('hall')),
      throwsFormatException,
    );
    await repo.fork(parentId: 'old', revision: 1, newTimelineId: 'old-fork');
    await reopen();
    expect((await repo.scenarioFor('old-fork')).revision, 1);
    expect(canonicalJson((await repo.loadAt('old', 1)).toJson()), before);
    expect((await repo.scenarios.getScenario(original.id)).revision, 2);
  });

  test('publication failure rolls back definition, catalog head and draft receipt together', () async {
    var draft = await creator.create(
      draftId: 'draft',
      scenarioId: 'with-art',
      title: 'Artwork',
    );
    draft = await creator.save(
      draft.withSourceField('cover_art', 'scenario-asset:cover'),
      expectedVersion: draft.version,
      assets: [_asset()],
    );
    final db = await factory.openDatabase(databasePath);
    await db.execute('''
CREATE TRIGGER fail_draft_receipt BEFORE UPDATE OF published_revision ON scenario_drafts
WHEN NEW.published_revision IS NOT NULL
BEGIN SELECT RAISE(ABORT, 'injected receipt failure'); END
''');
    await expectLater(
      creator.publish('draft', expectedVersion: draft.version),
      throwsA(isA<DatabaseException>()),
    );
    expect(await repo.scenarios.listScenarios(), isEmpty);
    expect(await repo.scenarios.listScenarioRevisions('with-art'), isEmpty);
    expect((await creator.reopen('draft')).publishedRevision, isNull);
    expect(await repo.scenarios.assetsForDraft('draft'), hasLength(1));
    expect(await db.query('scenario_revision_assets'), isEmpty);
    await db.execute('DROP TRIGGER fail_draft_receipt');
    expect(
      (await creator.publish(
        'draft',
        expectedVersion: draft.version,
      )).alreadyStored,
      isFalse,
    );
  });

  test(
    'failed import removes newly inserted artwork and definition rows',
    () async {
      final db = await factory.openDatabase(databasePath);
      await db.execute('''
CREATE TRIGGER fail_catalog_head BEFORE INSERT ON scenario_catalog
BEGIN SELECT RAISE(ABORT, 'injected catalog failure'); END
''');
      final package = ScenarioPackage(
        scenario: _scenario(artwork: true),
        assets: [_asset()],
      );
      await expectLater(
        transfers.importPackage(package, expectedLatestRevision: 0),
        throwsA(isA<DatabaseException>()),
      );
      for (final table in [
        'scenario_catalog',
        'scenario_revisions',
        'scenario_assets',
        'scenario_revision_assets',
      ]) {
        expect(await db.query(table), isEmpty);
      }
      await db.execute('DROP TRIGGER fail_catalog_head');
      expect(
        (await transfers.importPackage(
          package,
          expectedLatestRevision: 0,
        )).alreadyStored,
        isFalse,
      );
    },
  );

  test('import preserves supplied revisions, exact retries, conflicts and explicit copy identity', () async {
    final package = ScenarioPackage(scenario: _scenario(revision: 4));
    expect(
      (await transfers.importPackage(
        package,
        expectedLatestRevision: 0,
      )).alreadyStored,
      isFalse,
    );
    expect(
      (await transfers.importPackage(
        package,
        expectedLatestRevision: 0,
      )).alreadyStored,
      isTrue,
    );
    final conflicting = ScenarioPackage(
      scenario: _scenario(revision: 4, title: 'A conflicting title'),
    );
    await expectLater(
      transfers.importPackage(conflicting, expectedLatestRevision: 4),
      throwsA(isA<ScenarioContentConflict>()),
    );
    final newer = ScenarioPackage(scenario: _scenario(revision: 9));
    await expectLater(
      transfers.importPackage(newer, expectedLatestRevision: 3),
      throwsA(isA<ScenarioRevisionConflict>()),
    );
    await transfers.importPackage(newer, expectedLatestRevision: 4);
    await expectLater(
      transfers.importPackage(
        ScenarioPackage(scenario: _scenario(revision: 7)),
        expectedLatestRevision: 9,
      ),
      throwsFormatException,
    );
    expect(
      (await transfers.importPackage(
        package,
        expectedLatestRevision: 0,
      )).alreadyStored,
      isTrue,
    );
    expect(await repo.scenarios.listScenarioRevisions(package.scenario.id), [
      4,
      9,
    ]);
    final copied = await transfers.importPackage(
      package,
      expectedLatestRevision: 0,
      copyToScenarioId: 'custom:copy',
    );
    expect(copied.definition.revision, 1);
    expect(copied.definition.actors.first.id, package.scenario.actors.first.id);
    expect(
      canonicalJson(copied.definition.source),
      canonicalJson(package.scenario.source),
    );
    expect(await repo.list(), isEmpty);
  });

  test('artwork identities are scoped per scenario and historical bytes cannot be overwritten', () async {
    final first = ScenarioPackage(
      scenario: _scenario(artwork: true),
      assets: [_asset()],
    );
    final other = ScenarioPackage(
      scenario: _scenario(id: 'custom:other', artwork: true),
      assets: [_asset(alternate: true)],
    );
    await transfers.importPackage(first, expectedLatestRevision: 0);
    await transfers.importPackage(other, expectedLatestRevision: 0);
    final replacement = ScenarioPackage(
      scenario: _scenario(revision: 2, artwork: true),
      assets: [_asset(alternate: true)],
    );
    await expectLater(
      transfers.importPackage(replacement, expectedLatestRevision: 1),
      throwsStateError,
    );
    await reopen();
    final firstOut = transfers.preview(
      await transfers.export(first.scenario.id, revision: 1),
    );
    final otherOut = transfers.preview(
      await transfers.export(other.scenario.id, revision: 1),
    );
    expect(
      firstOut.assets.single.bytes,
      orderedEquals(first.assets.single.bytes),
    );
    expect(
      otherOut.assets.single.bytes,
      orderedEquals(other.assets.single.bytes),
    );
    final copy = await transfers.importPackage(
      first,
      expectedLatestRevision: 0,
      copyToScenarioId: 'custom:art-copy',
    );
    expect(
      (await repo.scenarios.assetsForScenario(
        copy.definition.id,
        1,
      )).single.bytes,
      orderedEquals(first.assets.single.bytes),
    );
  });

  test('draft attachment previews and publication both reject missing or unused artwork', () async {
    var draft = await creator.create(
      draftId: 'draft',
      scenarioId: 'art-draft',
      title: 'Artwork',
    );
    draft = await creator.save(
      draft.withSourceField('cover_art', 'scenario-asset:cover'),
      expectedVersion: 1,
    );
    expect((await creator.validate('draft')).isValid, isFalse);
    await expectLater(
      creator.publish('draft', expectedVersion: draft.version),
      throwsFormatException,
    );
    draft = await creator.save(
      draft,
      expectedVersion: draft.version,
      assets: [
        _asset(),
        _asset(id: 'unused'),
      ],
    );
    expect((await creator.validate('draft')).isValid, isFalse);
    await expectLater(
      creator.publish('draft', expectedVersion: draft.version),
      throwsFormatException,
    );
    draft = await creator.save(
      draft,
      expectedVersion: draft.version,
      assets: [_asset()],
    );
    draft = await creator.save(
      draft.update(title: 'Renamed'),
      expectedVersion: draft.version,
    );
    expect(await repo.scenarios.assetsForDraft('draft'), hasLength(1));
    expect((await creator.validate('draft')).isValid, isTrue);
    await creator.publish('draft', expectedVersion: draft.version);
    await repo.scenarios.deleteDraft('draft', expectedVersion: draft.version);
    final db = await factory.openDatabase(databasePath);
    expect((await db.query('scenario_assets')).single['asset_id'], 'cover');
    expect(
      await repo.scenarios.assetsForScenario(draft.scenarioId, 1),
      hasLength(1),
    );
    var unused = await creator.create(
      draftId: 'discard',
      scenarioId: 'discarded',
      title: 'Discard',
    );
    unused = await creator.save(
      unused,
      expectedVersion: 1,
      assets: [_asset(id: 'temporary')],
    );
    await repo.scenarios.deleteDraft(
      'discard',
      expectedVersion: unused.version,
    );
    expect(await db.query('scenario_assets'), hasLength(1));
  });

  test('built-in namespaces stay frozen while copies preserve original source and entity IDs', () async {
    await repo.scenarios.installBuiltIns();
    final original = LegacyScenarioCatalog().load().first;
    await expectLater(
      creator.edit(draftId: 'bad', scenarioId: original.id),
      throwsFormatException,
    );
    final altered = ScenarioDefinition.fromJson({
      ...original.toJson(),
      'title': 'Modified built-in',
    });
    await expectLater(
      repo.scenarios.publishScenario(
        definition: altered,
        expectedLatestRevision: 1,
      ),
      throwsStateError,
    );
    final invented = _scenario(id: 'legacy:invented');
    await expectLater(
      repo.scenarios.publishScenario(
        definition: invented,
        expectedLatestRevision: 0,
      ),
      throwsStateError,
    );
    await expectLater(
      repo.scenarios.publishScenario(
        definition: _scenario(),
        expectedLatestRevision: 0,
        origin: ScenarioOrigin.builtIn,
      ),
      throwsStateError,
    );
    var draft = await creator.copy(
      draftId: 'copy',
      scenarioId: original.id,
      newScenarioId: 'custom:legacy-copy',
    );
    draft = await creator.save(
      draft
          .update(title: 'My adaptation')
          .renameActor(original.actors.first.id, 'New display name'),
      expectedVersion: draft.version,
    );
    final published = (await creator.publish(
      'copy',
      expectedVersion: draft.version,
    )).definition;
    expect(published.actors.first.id, original.actors.first.id);
    expect(published.actors.first.name, 'New display name');
    expect(canonicalJson(published.source), canonicalJson(original.source));
    expect(
      canonicalJson((await repo.scenarios.getScenario(original.id)).toJson()),
      canonicalJson(original.toJson()),
    );
  });

  test('exports contain scenario authoring but no adventure state, narration or provider profile', () async {
    final scenario = _scenario(experience: false);
    await repo.scenarios.publishScenario(
      definition: scenario,
      expectedLatestRevision: 0,
    );
    await adventure('PRIVATE_ADVENTURE_ID', scenario);
    await repo.commit(
      TurnCommit(
        timelineId: 'PRIVATE_ADVENTURE_ID',
        requestId: 'PRIVATE_REQUEST_ID',
        expectedRevision: 0,
        action: 'PRIVATE_PLAYER_ACTION',
        narration: 'PRIVATE_PLAY_NARRATION',
        events: [WorldEvent.setFact('PRIVATE_PLAY_FACT', 'PRIVATE_PLAY_VALUE')],
      ),
    );
    await repo.stage(
      TurnIntent(
        requestId: 'PENDING_PRIVATE_REQUEST',
        sourceId: 'PRIVATE_ADVENTURE_ID',
        expectedHead: 1,
        action: PlayerAction.continueStory(),
        profile: AiProfile(
          id: 'PRIVATE_PROVIDER_PROFILE',
          provider: AiProvider.openRouter,
          model: 'PRIVATE_MODEL',
          freeOnly: false,
          supportsJson: true,
        ),
      ),
    );
    final encoded = await transfers.export(scenario.id, revision: 1);
    for (final marker in [
      'PRIVATE_ADVENTURE_ID',
      'PRIVATE_REQUEST_ID',
      'PRIVATE_PLAYER_ACTION',
      'PRIVATE_PLAY_NARRATION',
      'PRIVATE_PLAY_FACT',
      'PRIVATE_PLAY_VALUE',
      'PRIVATE_PROVIDER_PROFILE',
      'PRIVATE_MODEL',
      'PENDING_PRIVATE_REQUEST',
    ]) {
      expect(encoded.contains(marker), isFalse);
    }
    expect(encoded, contains('AUTHORED_NPC_SECRET'));
    final package = transfers.preview(encoded);
    expect(
      canonicalJson(package.scenario.toJson()),
      canonicalJson(scenario.toJson()),
    );
    expect((await repo.history('PRIVATE_ADVENTURE_ID')), hasLength(1));
    expect(await repo.pending(), hasLength(1));
  });

  test(
    'mature imports retain individual ages and still require adventure opt-in',
    () async {
      final package = ScenarioPackage(
        scenario: _scenario(rating: AudienceRating.mature),
      );
      await transfers.importPackage(package, expectedLatestRevision: 0);
      final imported = await repo.scenarios.getScenario(package.scenario.id);
      expect(scenarioCharacters(imported).single.ageYears, 17);
      expect(
        (await repo.scenarios.listScenarios()).single.requiresAdultOptIn,
        isTrue,
      );
      await expectLater(
        adventure('no-opt-in', imported),
        throwsFormatException,
      );
      await adventure('opted-in', imported, adultOptIn: true);
      expect(
        (await repo.scenarioFor('opted-in')).rating,
        AudienceRating.mature,
      );
      expect(
        scenarioCharacters(await repo.scenarioFor('opted-in')).single.ageYears,
        17,
      );
    },
  );

  test('schema two upgrades preserve definitions, committed history and pending requests', () async {
    final original = _scenario(experience: false);
    await adventure('old', original);
    await adventure(
      'newer',
      _scenario(revision: 2, experience: false, title: 'Stored revision two'),
    );
    await repo.commit(
      TurnCommit(
        timelineId: 'old',
        requestId: 'old-turn',
        expectedRevision: 0,
        action: 'Wait',
        narration: 'Existing narration.',
        events: [WorldEvent.advanceTime(7)],
      ),
    );
    await repo.stage(
      TurnIntent(
        requestId: 'old-pending',
        sourceId: 'old',
        expectedHead: 1,
        action: PlayerAction.continueStory(),
        profile: AiProfile(
          id: 'local-profile',
          provider: AiProvider.openRouter,
          model: 'openrouter/free',
          freeOnly: true,
          supportsJson: true,
        ),
      ),
    );
    final before = canonicalJson((await repo.head('old')).state.toJson());
    final db = await factory.openDatabase(databasePath);
    for (final table in [
      'scenario_draft_assets',
      'scenario_revision_assets',
      'scenario_drafts',
      'scenario_assets',
      'scenario_catalog',
    ]) {
      await db.execute('DROP TABLE $table');
    }
    await db.execute('PRAGMA user_version = 2');
    await reopen();
    expect(canonicalJson((await repo.head('old')).state.toJson()), before);
    expect(canonicalJson((await repo.loadAt('old', 1)).toJson()), before);
    expect((await repo.history('old')).single.narration, 'Existing narration.');
    expect((await repo.lookup('old-pending'))?.status, TurnStatus.pending);
    expect((await repo.scenarioFor('old')).revision, 1);
    expect((await repo.scenarios.getScenario(original.id)).revision, 2);
    expect(await repo.scenarios.listScenarioRevisions(original.id), [1, 2]);
    expect(await repo.scenarios.listDrafts(), isEmpty);
    final reopened = await factory.openDatabase(databasePath);
    expect(
      (await reopened.rawQuery('PRAGMA user_version')).single.values.single,
      SqliteTimelineRepository.databaseVersion,
    );
    expect(await reopened.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });
}
