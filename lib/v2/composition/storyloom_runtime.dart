import '../application/ai_gateway.dart';
import '../application/scenario_authoring_service.dart';
import '../application/scenario_catalog.dart';
import '../application/turn_orchestrator.dart';
import '../infrastructure/ai/provider_gateway.dart';
import '../infrastructure/ai/secure_ai_settings.dart';
import '../infrastructure/legacy_scenario_importer.dart';
import '../infrastructure/sqlite_timeline_repository.dart';

/// Production composition root for a single Android main-isolate owner.
/// The default v2 UI shares this runtime. Startup recovery is performed exactly
/// once, before work is exposed. Never instantiate another runtime against
/// this database while one is active (including from another isolate).
final class StoryloomRuntime {
  StoryloomRuntime._(this.timelines, this.engine, this.interruptedRequests)
    : creator = ScenarioCreator(
        catalog: timelines.scenarios,
        drafts: timelines.scenarios,
      ),
      transfers = ScenarioTransferService(catalog: timelines.scenarios);

  static bool _claimed = false;
  final SqliteTimelineRepository timelines;
  final TurnOrchestrator engine;
  final int interruptedRequests;
  final ScenarioCreator creator;
  final ScenarioTransferService transfers;
  final LegacyScenarioImporter legacyImporter = const LegacyScenarioImporter();
  ScenarioCatalog get scenarios => timelines.scenarios;
  bool _closed = false;

  static Future<StoryloomRuntime> open({AiGateway? gateway}) async {
    if (_claimed) throw StateError('Storyloom runtime already active');
    _claimed = true;
    SqliteTimelineRepository? opened;
    try {
      final repository = await SqliteTimelineRepository.open();
      opened = repository;
      await repository.scenarios.installBuiltIns();
      final interrupted = await repository.recoverInterrupted();
      return StoryloomRuntime._(
        repository,
        TurnOrchestrator(
          timelines: repository,
          journal: repository,
          gateway: gateway ?? ProviderGateway(secrets: SecureAiSecretStore()),
        ),
        interrupted,
      );
    } catch (_) {
      try {
        await opened?.close();
      } finally {
        _claimed = false;
      }
      rethrow;
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await engine.shutdown();
      await timelines.close();
    } finally {
      _claimed = false;
    }
  }
}
