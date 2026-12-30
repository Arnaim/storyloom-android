import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/application/turn_orchestrator.dart';
import 'package:storyyou/v2/domain/experience_policy.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';
import 'package:storyyou/v2/infrastructure/sqlite_timeline_repository.dart';
import 'package:storyyou/v2/presentation/built_in_story_art.dart';

import 'presentation_test_support.dart';

void main() {
  sqfliteFfiInit();
  final scenarios = BuiltInScenarioCatalog.load()
      .where((scenario) => !BuiltInScenarioCatalog.isRetired(scenario.id)).toList();
  final profile = AiProfile(id: 'release-audit', provider: AiProvider.openRouter,
    model: 'openrouter/free', freeOnly: true);
  late Directory temp;
  late SqliteTimelineRepository repo;
  late PresentationGateway gateway;
  late TurnOrchestrator engine;

  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('storyloom-m14-release-');
    repo = await SqliteTimelineRepository.open(
      factory: databaseFactoryFfi, path: p.join(temp.path, SqliteTimelineRepository.databaseName));
    await repo.scenarios.installBuiltIns();
    gateway = PresentationGateway();
    engine = TurnOrchestrator(timelines: repo, journal: repo, gateway: gateway);
  });
  tearDownAll(() async {
    await engine.shutdown();
    await repo.close();
    await temp.delete(recursive: true);
  });

  test('launch discovery and art fallback are independent of the asset packs', () async {
    final cards = await repo.scenarios.listScenarios();
    expect(cards, hasLength(14));
    expect(cards.every((card) => card.revision == 3), isTrue);
    for (final scenario in scenarios) {
      expect(BuiltInStoryArt.hasSceneArt(scenario.id, const {}), isFalse);
      expect(BuiltInStoryArt.cover(scenario.id, const {}), isNull);
    }
    expect(gateway.calls, isEmpty);
  });

  for (final scenario in scenarios) {
    for (final mode in ExperiencePolicy.fromScenario(scenario).allowedModes) {
      test('${scenario.id} ${mode.name}: accepted turns, replay, retry identity and portable restore', () async {
        final id = '${scenario.id}:${mode.name}';
        final head = await repo.create(timelineId: id, scenario: scenario, mode: mode,
          playerName: 'Audit player', randomSeed: 13,
          adultOptIn: scenario.rating == AudienceRating.mature);
        expect(head.revision, 0);
        final callCount = gateway.calls.length;
        TurnIntent intent(int revision, PlayerAction action) => TurnIntent(
          requestId: '$id-$revision', sourceId: id, expectedHead: revision,
          action: action, profile: profile,
          simulationRulesVersion: currentSimulationRulesVersion,
        );
        final opened = await engine.submit(intent(0, PlayerAction.opening()));
        final waiting = intent(1, PlayerAction.wait(15));
        final advanced = await engine.submit(waiting);
        expect(advanced.revision, 2);
        expect(advanced.state.minute, opened.state.minute + 15);
        expect(advanced.state.actorLocations['player'], opened.state.actorLocations['player']);
        expect(advanced.state.scenarioRevision, scenario.revision);
        expect(advanced.state.memories.containsKey('episode:${waiting.requestId}'), isTrue);
        expect(gateway.calls.length, callCount + 2);
        for (final request in gateway.calls.skip(callCount)) {
          expect(request.task, AiTask.narration);
          expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
        }
        final retry = await engine.submit(waiting);
        expect(retry.alreadyCommitted, isTrue);
        expect(gateway.calls.length, callCount + 2);
        final snapshot = canonicalJson(advanced.state.toJson());
        expect(canonicalJson((await repo.loadAt(id, 2)).toJson()), snapshot);
        final branch = await repo.fork(parentId: id, revision: 1, newTimelineId: '$id-branch');
        expect(canonicalJson(branch.state.toJson()), canonicalJson(opened.state.toJson()));
        final backup = await repo.backups.exportAdventure(id);
        final restored = await repo.backups.restore(backup, newAdventureId: '$id-restored');
        final restoredHead = await repo.head(restored.selectedTimelineId);
        expect(restoredHead.state.scenarioRevision, scenario.revision);
        expect(canonicalJson(restoredHead.state.toJson()), snapshot);
        expect(canonicalJson((await repo.head(id)).state.toJson()), snapshot);
        expect(gateway.calls.length, callCount + 2);
      });
    }
  }
}
