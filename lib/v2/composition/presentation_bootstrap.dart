import 'package:shared_preferences/shared_preferences.dart';

import '../infrastructure/ai/secure_ai_settings.dart';
import '../infrastructure/session_preferences_store.dart';
import '../presentation/storyloom_session.dart';
import 'storyloom_runtime.dart';

Future<StoryloomSession> openStoryloomSession() async {
  final preferencesStore = SharedSessionPreferencesStore(
    await SharedPreferences.getInstance(),
  );
  SessionPreferences preferences;
  String? notice;
  try {
    preferences = await preferencesStore.load();
  } on FormatException {
    preferences = SessionPreferences();
    notice = 'Saved preferences could not be read. Choose your provider again in Settings; your adventures are preserved.';
  }
  final runtime = await StoryloomRuntime.open();
  final session = StoryloomSession(
    timelines: runtime.timelines,
    journal: runtime.timelines,
    catalog: runtime.scenarios,
    drafts: runtime.timelines.scenarios,
    engine: runtime.engine,
    gateway: runtime.engine.gateway,
    secrets: SecureAiSecretStore(),
    preferencesStore: preferencesStore,
    preferences: preferences,
    interruptedRequests: runtime.interruptedRequests,
    settingsNotice: notice,
    onClose: runtime.close,
  );
  await session.refresh();
  return session;
}
