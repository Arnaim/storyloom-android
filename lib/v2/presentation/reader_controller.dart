import 'dart:async';
import 'dart:convert';

import '../application/ai_gateway.dart';
import '../application/character_engine.dart';
import '../application/timeline_repository.dart';
import '../application/turn_journal.dart';
import '../application/turn_orchestrator.dart';
import '../domain/character_profile.dart';
import '../domain/experience_policy.dart';
import '../domain/json_value.dart';
import '../domain/player_action.dart';
import '../domain/rpg_engine.dart';
import '../domain/rpg_models.dart';
import '../domain/scenario_definition.dart';
import '../domain/simulation_models.dart';
import '../domain/story_guidance.dart';
import '../domain/world_records.dart';
import '../domain/world_state.dart';
import 'material_compat.dart';

enum ReaderPhase { loading, ready, drafting, cancelling, failed, cancelled }

final class ReaderRequestOptions {
  const ReaderRequestOptions({
    this.profile,
    this.extractObservations = false,
    this.inputTokenBudget = 8000,
    this.maxOutputTokens = 1024,
    this.temperature = 0.8,
  });
  final AiProfile? profile;
  final bool extractObservations;
  final int inputTokenBudget;
  final int maxOutputTokens;
  final double temperature;
}

final class ReaderCastEntry {
  const ReaderCastEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.presence,
  });
  final String id, name, description, presence;
}

final class ReaderRpgChoice {
  const ReaderRpgChoice({
    required this.label,
    required this.minutes,
    required this.action,
    this.details = '',
  });
  final String label, details;
  final int minutes;
  final PlayerAction action;
}

/// Reading and inspecting checkpoints is separate from submitting a turn.
/// Streamed text is a temporary draft; only a committed outcome can replace
/// accepted narration or switch the reader to a regenerated branch.
final class ReaderController extends ChangeNotifier {
  ReaderController({
    required this.timelines,
    required this.journal,
    required this.engine,
    required String timelineId,
    required this.options,
    required this.newId,
    required this.errorMessage,
    this.onCommitted,
  }) : _timelineId = requireText(timelineId, 'timeline ID');

  final TimelineRepository timelines;
  final TurnJournal journal;
  final TurnOrchestrator engine;
  final ReaderRequestOptions Function() options;
  final String Function(String prefix) newId;
  final String Function(Object failure) errorMessage;
  final Future<void> Function()? onCommitted;

  static const historyPageSize = 40;
  static const chatPageSize = 20;
  static const draftRefreshInterval = Duration(milliseconds: 50);

  String _timelineId;
  TimelineHead? _head;
  ScenarioDefinition? _scenario;
  List<TurnCommit> _history = const [];
  List<TurnCommit> _chatHistory = const [];
  List<TimelineReference> _branches = const [];
  TurnCommit? _headTurn;
  TurnCommit? _inspectedTurn;
  WorldState? _inspectedState;
  int? _inspectedRevision;
  ReaderPhase _phase = ReaderPhase.loading;
  String? _problem;
  StringBuffer _draft = StringBuffer();
  Timer? _draftRefresh;
  bool _draftDirty = false;
  TurnIntent? _retryIntent;
  String? _activeRequestId;
  bool _cancelRequested = false;
  bool _externalPending = false;
  bool _spoilers = false;
  bool _disposed = false;
  int _readEpoch = 0;
  int _historyEpoch = 0;
  bool _historyLoading = false;
  bool _staleHead = false;
  String? _historyProblem;
  String? _storyNote;
  bool _savingStoryNote = false;
  List<ReaderRpgChoice>? _rpgChoices;
  ExperiencePolicy? _experiencePolicy;
  List<ScenarioEntity>? _dialogueTargets;
  List<ScenarioEntity>? _travelDestinations;

  ExperiencePolicy? get _policy => _scenario == null
      ? null : _experiencePolicy ??= ExperiencePolicy.fromScenario(_scenario!);

  void _clearSceneChoices() {
    _rpgChoices = null;
    _dialogueTargets = null;
    _travelDestinations = null;
  }

  String get timelineId => _timelineId;
  String? get storyNote => _storyNote;
  bool get supportsStoryNotes => timelines is ChatNotesStore;
  bool get canEditStoryNote => supportsStoryNotes && canAct && !_savingStoryNote;
  TimelineHead? get head => _head;
  ReaderPhase get phase => _phase;
  String? get problem => _problem;
  String get draftText => _draft.toString();
  String? get activeRequestId => _activeRequestId;

  /// A single bounded window, independent of the scene currently being read.
  List<TurnCommit> get history => _history;
  List<TurnCommit> get chatHistory => _chatHistory;
  bool get hasEarlierChat => _chatHistory.isNotEmpty &&
      _chatHistory.first.expectedRevision > 0;
  List<TimelineReference> get branches => _branches;
  bool get isHistoryLoading => _historyLoading;
  String? get historyProblem => _historyProblem;
  bool get hasStaleHead => _staleHead;
  int get historyFirstRevision =>
      _history.isEmpty ? 0 : _history.first.expectedRevision + 1;
  int get historyLastRevision =>
      _history.isEmpty ? 0 : _history.last.expectedRevision + 1;
  bool get hasOlderHistory => historyFirstRevision > 1;
  bool get hasNewerHistory => historyLastRevision < (_head?.revision ?? 0);
  bool get isWorking =>
      _phase == ReaderPhase.drafting || _phase == ReaderPhase.cancelling;
  bool get isLoading => _phase == ReaderPhase.loading;
  bool get isHistorical =>
      _inspectedRevision != null && _inspectedRevision != _head?.revision;
  bool get hasProfile => options().profile != null;
  bool get hasExternalPending => _externalPending;
  bool get canAct =>
      _head != null &&
      !isLoading &&
      !isWorking &&
      !isHistoryLoading &&
      !hasStaleHead &&
      !isHistorical &&
      !_externalPending && !_savingStoryNote;
  bool get canBegin => canAct && _head!.revision == 0;
  bool get canRetry =>
      canAct &&
      _retryIntent != null &&
      _retryIntent!.sourceId == _timelineId &&
      _retryIntent!.expectedHead == _head!.revision;
  String? get retryModelLabel {
    final profile = _retryIntent?.profile;
    if (profile == null) return null;
    final provider = switch (profile.provider) {
      AiProvider.gemini => 'Gemini',
      AiProvider.openRouter => 'OpenRouter',
      AiProvider.groq => 'Groq',
      AiProvider.deepSeek => 'DeepSeek',
      AiProvider.custom => 'Custom provider',
    };
    return '$provider · ${profile.model}';
  }

  String? get retryActionLabel {
    final intent = _retryIntent;
    if (intent == null) return null;
    final text = String.fromCharCodes(intent.action.text.runes.take(180));
    return '${intent.branchId == null ? '' : 'New branch: '}$text${intent.action.text.runes.length > 180 ? '…' : ''}';
  }

  int get visibleRevision => _inspectedRevision ?? _head?.revision ?? 0;
  WorldState? get visibleState => _inspectedState ?? _head?.state;
  String get title => _scenario?.title ?? 'Your story';
  String get playerName => visibleState?.playerName ?? 'Player';
  String get modeLabel => switch (visibleState?.mode) {
    ExperienceMode.character => 'Character',
    ExperienceMode.story => 'Story',
    ExperienceMode.livingWorld => 'Living world',
    null => 'Story',
  };

  TurnCommit? get visibleTurn => isHistorical ? _inspectedTurn : _headTurn;
  String get acceptedNarration => visibleTurn?.narration ?? '';
  String get locationName {
    final id = visibleState?.actorLocations['player'];
    return _scenario?.locations
            .where((location) => location.id == id)
            .firstOrNull
            ?.name ??
        'Location not established';
  }

  String get elapsedTime {
    final minutes = visibleState?.minute ?? 0;
    final days = minutes ~/ 1440;
    final hours = minutes % 1440 ~/ 60;
    final rest = minutes % 60;
    return [
      if (days > 0) '${days}d',
      if (hours > 0) '${hours}h',
      '${rest}m',
    ].join(' ');
  }

  Set<PlayerActionKind> get allowedActions => _policy?.allowedActions ?? const {};

  List<ScenarioEntity> get travelDestinations {
    if (_travelDestinations != null) return _travelDestinations!;
    final scenario = _scenario;
    final state = visibleState;
    if (scenario == null ||
        state == null ||
        !allowedActions.contains(PlayerActionKind.move)) {
      return const [];
    }
    final policy = _policy!;
    return _travelDestinations = List.unmodifiable(
      scenario.locations.where((location) {
        try {
          policy.validateAction(state, PlayerAction.move(location.id));
          return true;
        } on FormatException {
          return false;
        }
      }),
    );
  }

  List<ScenarioEntity> get dialogueTargets {
    if (_dialogueTargets != null) return _dialogueTargets!;
    final scenario = _scenario;
    final state = visibleState;
    if (scenario == null || state == null) return const [];
    final policy = _policy!;
    return _dialogueTargets = List.unmodifiable(
      scenario.actors.where((actor) {
        if (!const CharacterEngine().canConverse(state, 'player', actor.id)) {
          return false;
        }
        try {
          policy.validateAction(state, PlayerAction.sayTo(actor.id, 'Hello.'));
          return true;
        } on FormatException {
          return false;
        }
      }),
    );
  }

  /// Public descriptions are explicitly authored. Legacy biographies,
  /// private portrayal guidance and remote dynamic state are not cast cards.
  List<ReaderCastEntry> get cast {
    final scenario = _scenario;
    final state = visibleState;
    if (scenario == null || state == null) return const [];
    final place = state.actorLocations['player'];
    return List.unmodifiable(
      scenarioCharacters(scenario).map((profile) {
        final nearby =
            place != null && state.actorLocations[profile.id] == place;
        final abstractPair =
            place == null &&
            state.actorLocations.length == 2 &&
            state.mode == ExperienceMode.character &&
            state.actorLocations[profile.id] == null;
        return ReaderCastEntry(
          id: profile.id,
          name: profile.name,
          description: profile.publicDescription,
          presence: nearby
              ? 'Here with you'
              : abstractPair
              ? 'Conversation partner'
              : 'Presence unconfirmed',
        );
      }),
    );
  }

  List<MemoryRecord> get playerMemories {
    final records =
        visibleState?.memories.values
            .where((memory) => memory.ownerId == 'player')
            .toList() ??
        [];
    records.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final revision = b.revision.compareTo(a.revision);
      return revision != 0 ? revision : a.id.compareTo(b.id);
    });
    return List.unmodifiable(records);
  }

  List<KnowledgeRecord> get playerKnowledge => List.unmodifiable(
    visibleState?.knowledge.values.where(
          (record) => record.holderId == 'player',
        ) ??
        const <KnowledgeRecord>[],
  );

  /// Immutable authored names only, safe to resolve in accepted or draft text.
  Map<String, String> get dialogueNames => Map.unmodifiable({
    for (final actor in _scenario?.actors ?? const <ScenarioEntity>[]) actor.id: actor.name,
  });

  String actorName(String id) => id == 'player'
      ? playerName
      : _scenario?.actors.where((actor) => actor.id == id).firstOrNull?.name ??
            'An unknown source';

  Map<String, Object?> get playerStats {
    final scenario = _scenario;
    final state = visibleState;
    if (scenario == null || state == null || state.rpg == null) return const {};
    return const RpgEngine().narratorView(
      scenario,
      state,
      includeOutcome: false,
    );
  }

  /// Only commands legal at this checkpoint become choices. No unavailable
  /// check, hidden prerequisite, future reward or alternate result is exposed.
  List<ReaderRpgChoice> get rpgChoices {
    if (_rpgChoices != null) return _rpgChoices!;
    final scenario = _scenario;
    final state = visibleState;
    if (scenario == null ||
        state?.rpg == null ||
        !allowedActions.contains(PlayerActionKind.rpg)) {
      return const [];
    }
    final definition = RpgDefinition.fromScenario(scenario);
    if (definition == null) return const [];
    final choices = <ReaderRpgChoice>[];
    void add(String label, PlayerAction action) {
      try {
        final preview = const RpgEngine().previewAction(
          scenario,
          state!,
          action.rpgCommand!,
        );
        choices.add(
          ReaderRpgChoice(label: label, minutes: preview.minutes,
            details: preview.details, action: action),
        );
      } on FormatException {
        // A missing prerequisite is not itself player knowledge.
      }
    }

    for (final check in definition.checks.values) {
      add(check.label, PlayerAction.check(check.id));
      if (check.allowSupport) {
        for (final actorId in state!.rpg!.party) {
          add('${check.label} · with ${definition.companions[actorId]!.name}',
            PlayerAction.check(check.id, assistantId: actorId));
        }
      }
    }
    for (final item in definition.items.values) {
      if (item.consumable) {
        add('Use ${item.label}', PlayerAction.useItem(item.id));
      } else if (item.equipment != null) {
        if (state!.rpg!.equipped.containsValue(item.id)) {
          add('Unequip ${item.label}', PlayerAction.unequip(item.id));
        } else {
          add('Equip ${item.label}', PlayerAction.equip(item.id));
        }
      }
    }
    for (final recipe in definition.recipes.values) {
      add(recipe.label, PlayerAction.craft(recipe.id));
    }
    for (final companion in definition.companions.values) {
      if (state!.rpg!.party.contains(companion.actorId)) {
        add('Remove ${companion.name} from party', PlayerAction.dismiss(companion.actorId));
      } else {
        add('Confirm party agreement with ${companion.name}', PlayerAction.recruit(companion.actorId));
      }
    }
    return _rpgChoices = List.unmodifiable(choices);
  }

  bool get spoilersRevealed => _spoilers;
  void revealSpoilers() {
    _spoilers = true;
    _changed();
  }

  void hideSpoilers() {
    _spoilers = false;
    _changed();
  }

  String? get spoilerDetails {
    if (!_spoilers || _scenario == null || visibleState == null) return null;
    final text = const JsonEncoder.withIndent('  ').convert({
      'checkpoint': visibleRevision,
      'world': visibleState!.toJson(),
      'scenario': _scenario!.toJson(),
    });
    const limit = 24000;
    return text.length <= limit
        ? text
        : '${text.substring(0, limit)}\n… Showing the first $limit characters.';
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  void _stopDraftRefresh() {
    _draftRefresh?.cancel();
    _draftRefresh = null;
    _draftDirty = false;
  }

  void _clearDraft() {
    _stopDraftRefresh();
    _draft = StringBuffer();
  }

  // The first text appears immediately. Later bursts notify at most once
  // per refresh interval, with a trailing update when the stream pauses.
  // All actual deltas are still buffered; this changes only presentation.
  void _appendDraft(String delta) {
    if (delta.isEmpty || _disposed || _cancelRequested ||
        _phase != ReaderPhase.drafting) {
      return;
    }
    _draft.write(delta);
    if (_draftRefresh != null) {
      _draftDirty = true;
      return;
    }
    _scheduleDraftRefresh();
    _changed();
  }

  void _scheduleDraftRefresh() {
    _draftRefresh = Timer(draftRefreshInterval, () {
      _draftRefresh = null;
      if (_disposed || _cancelRequested || _phase != ReaderPhase.drafting ||
          !_draftDirty) {
        _draftDirty = false;
        return;
      }
      _draftDirty = false;
      _scheduleDraftRefresh();
      _changed();
    });
  }

  void _resetInspection() {
    _inspectedRevision = null;
    _inspectedState = null;
    _inspectedTurn = null;
    _clearSceneChoices();
    _spoilers = false;
  }

  /// No generation, scheduler call or journal recovery is performed here.
  Future<bool> load({String? timelineId}) async {
    if (_disposed || isWorking || _savingStoryNote) return false;
    final selected = timelineId ?? _timelineId;
    final epoch = ++_readEpoch;
    _historyEpoch++;
    _historyLoading = false;
    _historyProblem = null;
    _phase = ReaderPhase.loading;
    _problem = null;
    _retryIntent = null;
    _changed();
    try {
      final head = await timelines.head(selected);
      final loaded = await Future.wait<Object>([
        timelines.scenarioFor(selected),
        timelines.history(
          selected,
          throughRevision: head.revision,
          limit: historyPageSize,
        ),
        journal.pending(),
        journal.recentRequests(selected),
      ]);
      final references = await timelines.related(head.adventureId);
      final store = timelines;
      final note = store is ChatNotesStore
          ? await (store as ChatNotesStore).readStoryNote(selected) : null;
      if (_disposed || epoch != _readEpoch) return false;
      _checkReferences(head, references);
      final history = loaded[1] as List<TurnCommit>;
      _checkHistory(history, head.revision, historyPageSize);
      _timelineId = selected;
      _head = head;
      _storyNote = note;
      _scenario = loaded[0] as ScenarioDefinition;
      _experiencePolicy = null;
      _history = List.unmodifiable(history);
      _chatHistory = List.unmodifiable(history.reversed.take(chatPageSize).toList().reversed);
      _headTurn = history.lastOrNull;
      _branches = List.unmodifiable(references);
      _staleHead = false;
      _externalPending = (loaded[2] as List<JournalEntry>).any(
        (entry) =>
            entry.intent.sourceId == selected ||
            entry.intent.targetId == selected,
      );
      _resetInspection();
      _clearDraft();
      final interrupted = (loaded[3] as List<JournalEntry>)
          .where(
            (entry) =>
                entry.intent.sourceId == selected &&
                entry.intent.expectedHead == head.revision &&
                const {
                  TurnStatus.failed,
                  TurnStatus.cancelled,
                  TurnStatus.interrupted,
                }.contains(entry.status),
          )
          .firstOrNull;
      _retryIntent = interrupted?.intent;
      _phase = interrupted == null
          ? ReaderPhase.ready
          : interrupted.status == TurnStatus.cancelled
          ? ReaderPhase.cancelled
          : ReaderPhase.failed;
      _problem = switch (interrupted?.status) {
        TurnStatus.failed =>
          'The last request failed. Your saved scene is unchanged.',
        TurnStatus.cancelled =>
          'An unfinished draft was cancelled. Your saved scene is unchanged.',
        TurnStatus.interrupted =>
          'An earlier request was interrupted. It has not been restarted.',
        _ => null,
      };
      _changed();
      return true;
    } catch (failure) {
      if (!_disposed && epoch == _readEpoch) {
        if (failure is RevisionConflict) _staleHead = true;
        _problem = errorMessage(failure);
        _phase = ReaderPhase.failed;
        _changed();
      }
      return false;
    }
  }

  Future<bool> openTimeline(String id) => load(timelineId: id);

  void _checkReferences(TimelineHead head, List<TimelineReference> references) {
    if (references.any(
      (entry) =>
          entry.adventureId != head.adventureId ||
          entry.scenarioId != head.state.scenarioId ||
          entry.scenarioRevision != head.state.scenarioRevision,
    )) {
      throw StateError('Related timeline metadata differs from its adventure');
    }
    final current = references
        .where((entry) => entry.id == head.id)
        .firstOrNull;
    if (current == null) throw StateError('Selected timeline was not found');
    if (current.revision != head.revision) {
      throw RevisionConflict(head.revision, current.revision);
    }
    if (current.parentId != head.parentId ||
        current.forkRevision != head.forkRevision) {
      throw StateError('Selected timeline ancestry changed');
    }
  }

  void _checkHistory(List<TurnCommit> turns, int through, int limit) {
    if (turns.length != (through < limit ? through : limit)) {
      throw StateError('Incomplete checkpoint page');
    }
    var expected = through - turns.length;
    for (final turn in turns) {
      if (turn.expectedRevision != expected++) {
        throw StateError('Checkpoint page contains a revision gap');
      }
    }
  }

  /// Expand the same transcript without changing the active world checkpoint.
  Future<bool> loadEarlierChat() async {
    final head = _head;
    if (head == null || !hasEarlierChat || !canAct || _disposed) return false;
    final through = _chatHistory.first.expectedRevision;
    final epoch = ++_historyEpoch;
    final readEpoch = _readEpoch;
    _historyLoading = true;
    _historyProblem = null;
    _changed();
    try {
      final turns = await timelines.history(head.id, throughRevision: through,
        limit: chatPageSize);
      final references = await timelines.related(head.adventureId);
      if (_disposed || epoch != _historyEpoch || readEpoch != _readEpoch) return false;
      _checkReferences(head, references);
      _checkHistory(turns, through, chatPageSize);
      _chatHistory = List.unmodifiable([...turns, ..._chatHistory]);
      return true;
    } catch (failure) {
      if (!_disposed && epoch == _historyEpoch && readEpoch == _readEpoch) {
        _historyProblem = errorMessage(failure);
        if (failure is RevisionConflict) {
          _staleHead = true;
          _retryIntent = null;
          _problem = _historyProblem;
          _phase = ReaderPhase.failed;
        }
      }
      return false;
    } finally {
      if (!_disposed && epoch == _historyEpoch && readEpoch == _readEpoch) {
        _historyLoading = false;
        _changed();
      }
    }
  }

  Future<bool> loadOlderHistory() => hasOlderHistory
      ? _loadHistoryWindow(historyFirstRevision - 1)
      : Future.value(false);

  Future<bool> loadNewerHistory() {
    if (!hasNewerHistory) return Future.value(false);
    final through = historyLastRevision + historyPageSize;
    return _loadHistoryWindow(
      through < _head!.revision ? through : _head!.revision,
    );
  }

  Future<bool> loadLatestHistory() => _loadHistoryWindow(_head?.revision ?? 0);

  Future<bool> _loadHistoryWindow(int through) async {
    final head = _head;
    if (_disposed ||
        head == null ||
        isLoading ||
        isWorking ||
        isHistoryLoading ||
        hasStaleHead ||
        through < 1 ||
        through > head.revision) {
      return false;
    }
    final epoch = ++_historyEpoch;
    final readEpoch = _readEpoch;
    _historyLoading = true;
    _historyProblem = null;
    _changed();
    try {
      final turns = await timelines.history(
        head.id,
        throughRevision: through,
        limit: historyPageSize,
      );
      // Check metadata after the page read so another accepted turn cannot
      // silently mix a newer head into this checkpoint window.
      final references = await timelines.related(head.adventureId);
      if (_disposed || epoch != _historyEpoch || readEpoch != _readEpoch) {
        return false;
      }
      _checkReferences(head, references);
      _checkHistory(turns, through, historyPageSize);
      _history = List.unmodifiable(turns);
      _branches = List.unmodifiable(references);
      return true;
    } catch (failure) {
      if (!_disposed && epoch == _historyEpoch && readEpoch == _readEpoch) {
        _historyProblem = errorMessage(failure);
        if (failure is RevisionConflict) {
          _staleHead = true;
          _retryIntent = null;
          _problem = _historyProblem;
          _phase = ReaderPhase.failed;
        }
      }
      return false;
    } finally {
      if (!_disposed && epoch == _historyEpoch && readEpoch == _readEpoch) {
        _historyLoading = false;
        _changed();
      }
    }
  }

  Future<bool> inspectCheckpoint(int revision) async {
    final head = _head;
    if (_disposed ||
        head == null ||
        isWorking ||
        isLoading ||
        isHistoryLoading ||
        hasStaleHead ||
        revision < 0 ||
        revision > head.revision) {
      return false;
    }
    if (revision == head.revision) {
      // Returning to latest invalidates an outstanding historical read.
      _readEpoch++;
      _resetInspection();
      _changed();
      return true;
    }
    final epoch = ++_readEpoch;
    try {
      final loaded = await Future.wait<Object>([
        timelines.loadAt(_timelineId, revision),
        timelines.history(_timelineId, throughRevision: revision, limit: 1),
      ]);
      if (_disposed || epoch != _readEpoch || isWorking) return false;
      final turns = loaded[1] as List<TurnCommit>;
      _checkHistory(turns, revision, 1);
      _inspectedState = loaded[0] as WorldState;
      _inspectedTurn = turns.lastOrNull;
      _inspectedRevision = revision;
      _clearSceneChoices();
      _spoilers = false;
      _changed();
      return true;
    } catch (failure) {
      if (!_disposed && epoch == _readEpoch) {
        _problem = errorMessage(failure);
        _changed();
      }
      return false;
    }
  }

  void dismissProblem() {
    if (isWorking || isLoading) return;
    _problem = null;
    _retryIntent = null;
    _phase = ReaderPhase.ready;
    _changed();
  }

  ReaderRequestOptions? _requestSettings() {
    final settings = options();
    if (settings.profile != null) return settings;
    _problem = 'Choose an AI model in Settings before starting a turn.';
    _phase = ReaderPhase.failed;
    _changed();
    return null;
  }

  /// Notes save independently of accepted story turns and use no provider.
  Future<bool> saveStoryNote(String? text) async {
    if (_disposed || !canEditStoryNote) return false;
    final store = timelines as ChatNotesStore;
    _savingStoryNote = true;
    _changed();
    try {
      final note = normalizeStoryGuidance(text);
      await store.saveStoryNote(_timelineId, note);
      if (_disposed) return false;
      _storyNote = note;
      return true;
    } catch (failure) {
      if (!_disposed) _problem = errorMessage(failure);
      return false;
    } finally {
      _savingStoryNote = false;
      if (!_disposed) _changed();
    }
  }

  Future<bool> submit(PlayerAction action) async {
    if (!canAct || _disposed) return false;
    final settings = _requestSettings();
    if (settings == null) return false;
    try {
      final intent = TurnIntent(
        requestId: newId('turn'),
        sourceId: _timelineId,
        expectedHead: _head!.revision,
        action: action,
        profile: settings.profile!,
        storyNote: _storyNote,
        simulationRulesVersion: action.isRoleplay
            ? narrativeSimulationRulesVersion : currentSimulationRulesVersion,
        extractObservations: settings.extractObservations,
        inputTokenBudget: settings.inputTokenBudget,
        maxOutputTokens: settings.maxOutputTokens,
        temperature: settings.temperature,
      );
      return await _run(intent);
    } catch (failure) {
      return _inputFailure(failure);
    }
  }

  /// Text fields count grapheme clusters while the command envelope bounds
  /// code units. Keep malformed or oversized input in a safe local error state.
  /// The normal composer accepts speech and *narrated prose* in one message.
  /// Retain the typed API for explicit legacy and mechanical actions.
  Future<bool> submitRoleplay(String text, {String? targetActorId}) async {
    if (!canAct || _disposed) return false;
    try {
      final action = PlayerAction.roleplay(text, targetActorId: targetActorId);
      if (!allowedActions.contains(action.kind)) {
        throw const FormatException('This story does not allow that action');
      }
      return await submit(action);
    } catch (failure) {
      return _inputFailure(failure);
    }
  }

  Future<bool> submitText(
    String text, {
    required PlayerActionKind kind,
    String? targetActorId,
  }) async {
    if (!canAct || _disposed) return false;
    try {
      final action = switch (kind) {
        PlayerActionKind.say =>
          targetActorId == null
              ? PlayerAction.say(text)
              : PlayerAction.sayTo(targetActorId, text),
        PlayerActionKind.act => PlayerAction.act(text),
        _ => throw const FormatException('Text requires a Say or Do action'),
      };
      return await submit(action);
    } catch (failure) {
      return _inputFailure(failure);
    }
  }

  bool _inputFailure(Object failure) {
    _problem = errorMessage(failure);
    _retryIntent = null;
    _phase = ReaderPhase.failed;
    _changed();
    return false;
  }

  Future<bool> retry() async {
    if (!canRetry || _disposed) return false;
    return _run(_retryIntent!, retry: true);
  }

  bool cancel() {
    if (!isWorking || _disposed) return false;
    _cancelRequested = true;
    final request = _activeRequestId;
    if (request != null) engine.cancel(request);
    _phase = ReaderPhase.cancelling;
    _stopDraftRefresh();
    _changed();
    return true;
  }

  bool get canEditLatestMessage {
    final action = _headTurn?.playerAction;
    return canAct && action != null && action.arcChoice == null &&
      action.socialGesture == null &&
      (action.kind == PlayerActionKind.say || action.kind == PlayerActionKind.act);
  }

  Future<bool> editLatestMessage(String text) async {
    if (!canEditLatestMessage || _disposed) return false;
    try {
      final previous = _headTurn!.playerAction!;
      final edited = PlayerAction.roleplay(text, targetActorId: previous.targetActorId);
      return await regenerate(editedAction: edited);
    } catch (failure) {
      return _inputFailure(failure);
    }
  }

  Future<bool> regenerate({int? revision, PlayerAction? editedAction,
      String? rewriteDirection}) async {
    final head = _head;
    final replace = revision ?? visibleRevision;
    if (_disposed ||
        head == null ||
        isWorking ||
        isLoading ||
        isHistoryLoading ||
        _savingStoryNote ||
        hasStaleHead ||
        _externalPending ||
        replace < 1 ||
        replace > head.revision) {
      return false;
    }
    final settings = _requestSettings();
    if (settings == null) return false;
    _phase = ReaderPhase.drafting;
    _clearDraft();
    _problem = null;
    _retryIntent = null;
    _cancelRequested = false;
    _activeRequestId = newId('turn');
    _changed();
    try {
      final intent = await engine.regeneration(
        requestId: _activeRequestId!,
        sourceId: _timelineId,
        expectedHead: head.revision,
        replaceRevision: replace,
        branchId: newId('branch'),
        profile: settings.profile!,
        editedAction: editedAction,
        rewriteDirection: rewriteDirection,
        storyNote: _storyNote,
        extractObservations: settings.extractObservations,
        inputTokenBudget: settings.inputTokenBudget,
        maxOutputTokens: settings.maxOutputTokens,
        temperature: settings.temperature,
      );
      if (_disposed || _cancelRequested) {
        _phase = ReaderPhase.cancelled;
        _activeRequestId = null;
        _changed();
        return false;
      }
      return await _run(intent);
    } catch (failure) {
      _activeRequestId = null;
      _problem = errorMessage(failure);
      _phase = ReaderPhase.failed;
      _changed();
      return false;
    }
  }

  Future<bool> forkAt(int revision) async {
    final head = _head;
    if (_disposed ||
        head == null ||
        isWorking ||
        isLoading ||
        isHistoryLoading ||
        _savingStoryNote ||
        hasStaleHead ||
        _externalPending ||
        revision < 0 ||
        revision > head.revision) {
      return false;
    }
    _phase = ReaderPhase.loading;
    _problem = null;
    _changed();
    try {
      final branch = await timelines.fork(
        parentId: _timelineId,
        revision: revision,
        newTimelineId: newId('branch'),
      );
      final loaded = await load(timelineId: branch.id);
      await _refreshSession();
      return loaded;
    } catch (failure) {
      _problem = errorMessage(failure);
      _phase = ReaderPhase.failed;
      _changed();
      return false;
    }
  }

  Future<bool> _run(TurnIntent intent, {bool retry = false}) async {
    _phase = ReaderPhase.drafting;
    _problem = null;
    _clearDraft();
    _retryIntent = null;
    _cancelRequested = false;
    _activeRequestId = intent.requestId;
    _readEpoch++;
    _historyEpoch++;
    _historyLoading = false;
    _historyProblem = null;
    _changed();
    try {
      final outcome = await engine.submit(
        intent,
        retry: retry,
        onDraft: (delta) {
          if (_activeRequestId == intent.requestId) _appendDraft(delta);
        },
      );
      // Commit success wins even when cancellation arrived too late. Install
      // the known outcome before optional list refreshes, which may fail.
      final source = _head!;
      _head = TimelineHead(
        id: outcome.timelineId,
        adventureId: source.adventureId,
        parentId: intent.branchId == null ? source.parentId : intent.sourceId,
        forkRevision: intent.branchRevision ?? source.forkRevision,
        revision: outcome.revision,
        state: outcome.state,
      );
      _timelineId = outcome.timelineId;
      _headTurn = outcome.turn;
      final chatPrefix = _chatHistory
          .where((turn) => turn.expectedRevision < intent.baseRevision).toList();
      if (chatPrefix.isNotEmpty &&
          chatPrefix.last.expectedRevision + 1 != intent.baseRevision) {
        chatPrefix.clear();
      }
      _chatHistory = List.unmodifiable([...chatPrefix, outcome.turn]);
      final inherited = _history
          .where((turn) => turn.expectedRevision < intent.baseRevision)
          .toList();
      if (inherited.isNotEmpty &&
          inherited.last.expectedRevision + 1 != intent.baseRevision) {
        inherited.clear();
      }
      _history = List.unmodifiable(
        [
          ...inherited,
          outcome.turn,
        ].reversed.take(historyPageSize).toList().reversed,
      );
      final references = [
        ..._branches.where((branch) => branch.id != outcome.timelineId),
        TimelineReference.fromHead(_head!),
      ]..sort((a, b) => a.id.compareTo(b.id));
      _branches = List.unmodifiable(references);
      _resetInspection();
      _clearDraft();
      _phase = ReaderPhase.ready;
      _externalPending = false;
      _staleHead = false;
      _activeRequestId = null;
      _changed();
      final expectedPageLength = outcome.revision < historyPageSize
          ? outcome.revision
          : historyPageSize;
      if (_history.length < expectedPageLength) {
        // Install accepted narration first. A paging read failure cannot turn
        // a successful commit into a failed generation or erase its scene.
        await _loadHistoryWindow(outcome.revision);
      }
      final expectedChat = outcome.revision < chatPageSize
          ? outcome.revision : chatPageSize;
      if (_chatHistory.length < expectedChat &&
          _history.isNotEmpty &&
          _history.last.expectedRevision + 1 == outcome.revision) {
        _chatHistory = List.unmodifiable(
          _history.reversed.take(chatPageSize).toList().reversed);
        _changed();
      }
      await _refreshSession();
      return true;
    } catch (failure) {
      _clearDraft();
      _activeRequestId = null;
      final cancelled =
          _cancelRequested ||
          failure is AiFailure && failure.kind == AiFailureKind.cancelled;
      _phase = cancelled ? ReaderPhase.cancelled : ReaderPhase.failed;
      _problem = errorMessage(
        cancelled ? const AiFailure(AiFailureKind.cancelled) : failure,
      );
      try {
        final entry = await journal.lookup(intent.requestId);
        if (entry != null &&
            const {
              TurnStatus.failed,
              TurnStatus.cancelled,
              TurnStatus.interrupted,
            }.contains(entry.status)) {
          _retryIntent = entry.intent;
        } else if (entry?.status == TurnStatus.pending) {
          _externalPending = true;
        }
      } catch (_) {
        // An uncertain journal state must not invite an automatic resubmit.
        _externalPending = true;
      }
      _changed();
      return false;
    }
  }

  Future<void> _refreshSession() async {
    try {
      await onCommitted?.call();
    } catch (_) {
      // The turn is already committed; a list-refresh failure cannot undo it.
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _stopDraftRefresh();
    _readEpoch++;
    _cancelRequested = true;
    final request = _activeRequestId;
    if (request != null) engine.cancel(request);
    super.dispose();
  }
}
