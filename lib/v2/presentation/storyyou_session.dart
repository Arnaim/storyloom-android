import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../application/ai_gateway.dart';
import '../application/ai_usage.dart';
import '../application/narration_validator.dart';
import '../application/adventure_backup_store.dart';
import '../application/scenario_authoring_service.dart';
import '../application/scenario_catalog.dart';
import '../application/session_preferences.dart';
import '../application/timeline_repository.dart';
import '../application/turn_journal.dart';
import '../application/turn_orchestrator.dart';
import '../domain/scenario_definition.dart';
import '../domain/scenario_draft.dart';
import '../domain/scenario_validation.dart';
import '../infrastructure/legacy_scenario_importer.dart';

export '../application/session_preferences.dart';

/// The one session owned by the app shell. Screens consume the application
/// ports; they do not open databases or create competing runtime owners.
final class StoryYouSession extends ChangeNotifier {
  StoryYouSession({
    required this.timelines,
    required this.journal,
    required this.catalog,
    required this.drafts,
    required this.gateway,
    required this.secrets,
    required this.preferencesStore,
    required this._preferences,
    TurnOrchestrator? engine,
    this.interruptedRequests = 0,
    this.settingsNotice,
    this.usage,
    this.backups,
    this._onClose,
  }) : engine =
           engine ??
           TurnOrchestrator(
             timelines: timelines,
             journal: journal,
             gateway: gateway,
           ),
       creator = ScenarioCreator(catalog: catalog, drafts: drafts),
       transfers = ScenarioTransferService(catalog: catalog);

  final TimelineRepository timelines;
  final TurnJournal journal;
  final ScenarioCatalog catalog;
  final ScenarioDraftStore drafts;
  final ScenarioCreator creator;
  final ScenarioTransferService transfers;
  final LegacyScenarioImporter legacyImporter = const LegacyScenarioImporter();
  final TurnOrchestrator engine;
  final AiGateway gateway;
  final AiSecretStore secrets;
  final SessionPreferencesStore preferencesStore;
  final int interruptedRequests;
  final String? settingsNotice;
  final AiUsageMonitor? usage;
  final AdventureBackupStore? backups;
  final Future<void> Function()? _onClose;
  final Random _ids = Random.secure();
  SessionPreferences _preferences;
  SessionPreferences get preferences => _preferences;

  List<ScenarioSummary> catalogEntries = const [];
  List<TimelineHead> adventures = const [];
  List<TimelineHead> chats = const [];
  List<ScenarioDraft> savedDrafts = const [];
  bool loading = false;
  String? error;
  bool _disposed = false;
  Future<void>? _closing;
  int _refreshEpoch = 0;

  String newId(String prefix) {
    if (!RegExp(r'^[A-Za-z][A-Za-z0-9-]{0,30}$').hasMatch(prefix)) {
      throw ArgumentError('Invalid identifier prefix');
    }
    final suffix = List.generate(
      16,
      (_) => _ids.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return '$prefix-$suffix';
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  /// Navigation refresh is read-only and never calls a provider or advances time.
  Future<void> refresh() async {
    if (_disposed || _closing != null) return;
    final epoch = ++_refreshEpoch;
    loading = true;
    error = null;
    _changed();
    try {
      final chatIndex = timelines is ChatTimelineIndex ? timelines as ChatTimelineIndex : null;
      final values = await Future.wait<Object>([
        catalog.listScenarios(),
        timelines.list(),
        drafts.listDrafts(),
        if (chatIndex != null) chatIndex.listChats(),
      ]);
      if (_disposed || epoch != _refreshEpoch) return;
      catalogEntries = List.unmodifiable(values[0] as List<ScenarioSummary>);
      adventures = List.unmodifiable(values[1] as List<TimelineHead>);
      savedDrafts = List.unmodifiable(values[2] as List<ScenarioDraft>);
      if (values.length == 4) {
        chats = List.unmodifiable(values[3] as List<TimelineHead>);
      } else {
        final grouped = <String, TimelineHead>{};
        for (final head in adventures) {
          final old = grouped[head.adventureId];
          if (old == null || head.revision >= old.revision) {
            grouped[head.adventureId] = head;
          }
        }
        chats = List.unmodifiable(grouped.values);
      }
    } catch (failure) {
      if (!_disposed && epoch == _refreshEpoch) error = safeUiError(failure);
    } finally {
      if (!_disposed && epoch == _refreshEpoch) {
        loading = false;
        _changed();
      }
    }
  }

  Future<TimelineHead> createAdventure(
    ScenarioDefinition scenario, {
    required ExperienceMode mode,
    required String playerName,
    bool adultOptIn = false,
  }) async {
    if (_disposed || _closing != null) throw StateError('Session is closed');
    final name = playerName.trim();
    if (name.isEmpty || name.length > 80) {
      throw const FormatException(
        'Choose a player name of at most 80 characters',
      );
    }
    // Resolve exactly the revision reviewed on the detail screen. Creation
    // never selects a newer revision or starts generation as a side effect.
    final selected = await catalog.getScenario(
      scenario.id,
      revision: scenario.revision,
    );
    final result = await timelines.create(
      timelineId: newId('adventure'),
      scenario: selected,
      mode: mode,
      playerName: name,
      randomSeed: _ids.nextInt(2147483646) + 1,
      adultOptIn: adultOptIn,
    );
    await refresh();
    return result;
  }

  Future<void> savePreferences(SessionPreferences value) async {
    if (_disposed || _closing != null) throw StateError('Session is closed');
    await preferencesStore.save(value);
    _preferences = value;
    _changed();
  }

  Future<void> close() => _closing ??= () async {
    _refreshEpoch++;
    if (_onClose != null) {
      await _onClose();
    } else {
      await engine.shutdown();
      await timelines.close();
    }
  }();

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    // close() remains awaitable by tests and explicit application owners.
    unawaited(close().catchError((Object _) {}));
    super.dispose();
  }
}

/// No raw provider responses, file contents, secret-store values or stack
/// traces enter product error messages.
String safeUiError(Object failure) {
  if (failure is NarrationRejected) {
    final reason = switch (failure.reason) {
      NarrationRejection.playerSpeech => 'The AI tried to speak for your character.',
      NarrationRejection.absentSpeaker => 'The AI gave dialogue to a character confirmed elsewhere.',
      NarrationRejection.repeatedScene => 'The AI repeated the previous scene instead of continuing.',
      NarrationRejection.metadata => 'The AI returned internal metadata instead of a story reply.',
    };
    return '$reason Your saved chat is unchanged. Retry or revise your message.';
  }
  if (failure is AdventureBackupConflict) {
    return switch (failure.kind) {
      AdventureBackupConflictKind.namespace => 'That restore destination already exists. Choose the backup again to make a fresh copy. Existing adventures were preserved.',
      AdventureBackupConflictKind.scenario => 'A scenario with this identity and revision has different local content. Restore stopped without overwriting it.',
      AdventureBackupConflictKind.asset => 'An artwork identity has different local content. Restore stopped without overwriting it.',
    };
  }
  if (failure is AiFailure) {
    return switch (failure.kind) {
      AiFailureKind.cancelled => 'Generation cancelled. An unfinished draft was not saved. Provider usage already incurred may still count.',
      AiFailureKind.authentication =>
        'The provider rejected the API key. Check your provider settings.',
      AiFailureKind.permission =>
        'The selected provider or model is not available to this key.',
      AiFailureKind.rateLimited =>
        failure.retryAfter == null
            ? 'The provider has reached a rate or quota limit. Retry later when capacity is available.'
            : 'The provider has reached a rate or quota limit. Wait about ${failure.retryAfter!.inSeconds + 1} seconds before retrying.',
      AiFailureKind.quota => 'Your daily app limit has been reached. Wait for the next UTC day or review your limits in Settings. Provider limits are separate.',
      AiFailureKind.usageStore => 'Local usage history could not be accessed safely. Restart the app to try reading it again, or explicitly repair usage history in Settings before another AI request.',
      AiFailureKind.policy => 'The provider declined this request under its content rules. No replacement story text was committed.',
      AiFailureKind.budget => 'This scene exceeds the selected context budget. Adjust the budget in Settings.',
      AiFailureKind.credentialStore => 'Secure settings could not be accessed. Check device security and try again.',
      AiFailureKind.timeout => 'The provider took too long to respond. You can retry this turn explicitly.',
      AiFailureKind.network => 'The provider could not be reached. Check your connection before retrying.',
      AiFailureKind.unavailable =>
        'The selected model is temporarily unavailable.',
      AiFailureKind.unsupported =>
        'The selected provider does not support this operation.',
      AiFailureKind.truncated => 'The provider stopped before completing the scene. Increase the output limit or retry.',
      AiFailureKind.invalidRequest =>
        'Check the provider, model and generation settings.',
      AiFailureKind.protocol || AiFailureKind.empty => 'The provider returned an incomplete or invalid response. You can retry explicitly.',
    };
  }
  if (failure is DraftVersionConflict) {
    return 'This draft has a newer saved version. Reopen it before saving more changes.';
  }
  if (failure is ScenarioRevisionConflict) {
    return 'A newer scenario revision is available. Reopen it or make a separate copy.';
  }
  if (failure is ScenarioContentConflict) {
    return 'This scenario revision already exists with different content. Import it as a new copy.';
  }
  if (failure is RevisionConflict) {
    return 'This adventure changed while you were reading. Reload its latest checkpoint.';
  }
  if (failure is TurnBusy) {
    return 'A turn is already running for this adventure.';
  }
  if (failure is ScenarioValidationException) {
    return 'The scenario needs corrections before publication. Review its validation messages.';
  }
  if (failure is FormatException || failure is ArgumentError) {
    return 'Some fields or action rules are invalid. Review the form and try again.';
  }
  return 'That action could not be completed. Reload to check the latest saved state.';
}
