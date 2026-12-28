import 'package:shared_preferences/shared_preferences.dart';

import '../application/ai_usage.dart';
import '../infrastructure/ai/budgeted_ai_gateway.dart';
import '../infrastructure/ai/provider_gateway.dart';
import '../infrastructure/ai/secure_ai_settings.dart';
import '../infrastructure/ai/shared_ai_usage_store.dart';
import '../infrastructure/session_preferences_store.dart';
import '../presentation/storyloom_session.dart';
import 'storyloom_runtime.dart';

Future<StoryloomSession> openStoryloomSession() async {
  final shared = await SharedPreferences.getInstance();
  final preferencesStore = SharedSessionPreferencesStore(shared);
  SessionPreferences preferences;
  String? notice;
  try {
    preferences = await preferencesStore.load();
  } on FormatException {
    preferences = SessionPreferences();
    notice = 'Saved preferences could not be read. Choose your provider again in Settings; your adventures are preserved.';
  }
  StoryloomSession? activeSession;
  final secrets = SecureAiSecretStore();
  final gateway = BudgetedAiGateway(
    delegate: ProviderGateway(secrets: secrets),
    store: SharedAiUsageStore(shared),
    policy: () {
      final current = activeSession?.preferences ?? preferences;
      return AiBudgetPolicy(
        dailyCallLimit: current.dailyCallLimit,
        dailyTokenLimit: current.dailyTokenLimit,
      );
    },
  );
  final runtime = await StoryloomRuntime.open(gateway: gateway);
  final session = activeSession = StoryloomSession(
    timelines: runtime.timelines,
    journal: runtime.timelines,
    catalog: runtime.scenarios,
    drafts: runtime.timelines.scenarios,
    engine: runtime.engine,
    gateway: runtime.engine.gateway,
    secrets: secrets,
    usage: gateway,
    backups: runtime.timelines.backups,
    preferencesStore: preferencesStore,
    preferences: preferences,
    interruptedRequests: runtime.interruptedRequests,
    settingsNotice: notice,
    onClose: runtime.close,
  );
  await session.refresh();
  return session;
}
