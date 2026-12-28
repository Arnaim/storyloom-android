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
  });
  final String label;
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

  String _timelineId;
  TimelineHead? _head;
  ScenarioDefinition? _scenario;
  List<TurnCommit> _history = const [];
  List<TimelineHead> _branches = const [];
  WorldState? _inspectedState;
  int? _inspectedRevision;
  ReaderPhase _phase = ReaderPhase.loading;
  String? _problem;
  StringBuffer _draft = StringBuffer();
  TurnIntent? _retryIntent;
  String? _activeRequestId;
  bool _cancelRequested = false;
  bool _externalPending = false;
  bool _spoilers = false;
  bool _disposed = false;
  int _readEpoch = 0;
  List<ReaderRpgChoice>? _rpgChoices;

  String get timelineId => _timelineId;
  TimelineHead? get head => _head;
  ReaderPhase get phase => _phase;
  String? get problem => _problem;
  String get draftText => _draft.toString();
  String? get activeRequestId => _activeRequestId;
  List<TurnCommit> get history => _history;
  List<TimelineHead> get branches => _branches;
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
      !isHistorical &&
      !_externalPending;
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

  TurnCommit? get visibleTurn => _history
      .where((turn) => turn.expectedRevision + 1 == visibleRevision)
      .firstOrNull;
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

  Set<PlayerActionKind> get allowedActions => _scenario == null
      ? const {}
      : ExperiencePolicy.fromScenario(_scenario!).allowedActions;

  List<ScenarioEntity> get travelDestinations {
    final scenario = _scenario;
    final state = visibleState;
    if (scenario == null ||
        state == null ||
        !allowedActions.contains(PlayerActionKind.move)) {
      return const [];
    }
    final policy = ExperiencePolicy.fromScenario(scenario);
    return List.unmodifiable(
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
    final scenario = _scenario;
    final state = visibleState;
    if (scenario == null || state == null) return const [];
    final policy = ExperiencePolicy.fromScenario(scenario);
    return List.unmodifiable(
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
        final minutes = const RpgEngine().actionMinutes(
          scenario,
          state!,
          action.rpgCommand!,
        );
        choices.add(
          ReaderRpgChoice(label: label, minutes: minutes, action: action),
        );
      } on FormatException {
        // A missing prerequisite is not itself player knowledge.
      }
    }

    for (final check in definition.checks.values) {
      add(check.label, PlayerAction.check(check.id));
    }
    for (final item in definition.items.values) {
      add('Use ${item.label}', PlayerAction.useItem(item.id));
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

  void _resetInspection() {
    _inspectedRevision = null;
    _inspectedState = null;
    _rpgChoices = null;
    _spoilers = false;
  }

  /// No generation, scheduler call or journal recovery is performed here.
  Future<bool> load({String? timelineId}) async {
    if (_disposed || isWorking) return false;
    final selected = timelineId ?? _timelineId;
    final epoch = ++_readEpoch;
    _phase = ReaderPhase.loading;
    _problem = null;
    _retryIntent = null;
    _changed();
    try {
      final head = await timelines.head(selected);
      final loaded = await Future.wait<Object>([
        timelines.scenarioFor(selected),
        timelines.history(selected, throughRevision: head.revision),
        timelines.list(),
        journal.pending(),
        journal.recentRequests(selected),
      ]);
      if (_disposed || epoch != _readEpoch) return false;
      _timelineId = selected;
      _head = head;
      _scenario = loaded[0] as ScenarioDefinition;
      _history = List.unmodifiable(loaded[1] as List<TurnCommit>);
      _branches = List.unmodifiable(
        (loaded[2] as List<TimelineHead>).where(
          (branch) => branch.adventureId == head.adventureId,
        ),
      );
      _externalPending = (loaded[3] as List<JournalEntry>).any(
        (entry) =>
            entry.intent.sourceId == selected ||
            entry.intent.targetId == selected,
      );
      _resetInspection();
      _draft = StringBuffer();
      final interrupted = (loaded[4] as List<JournalEntry>)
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
        _problem = errorMessage(failure);
        _phase = ReaderPhase.failed;
        _changed();
      }
      return false;
    }
  }

  Future<bool> openTimeline(String id) => load(timelineId: id);

  Future<bool> inspectCheckpoint(int revision) async {
    final head = _head;
    if (_disposed ||
        head == null ||
        isWorking ||
        isLoading ||
        revision < 0 ||
        revision > head.revision) {
      return false;
    }
    if (revision == head.revision) {
      _resetInspection();
      _changed();
      return true;
    }
    final epoch = ++_readEpoch;
    try {
      final state = await timelines.loadAt(_timelineId, revision);
      if (_disposed || epoch != _readEpoch || isWorking) return false;
      _inspectedState = state;
      _inspectedRevision = revision;
      _rpgChoices = null;
      _spoilers = false;
      _changed();
      return true;
    } catch (failure) {
      _problem = errorMessage(failure);
      _changed();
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
    _changed();
    return true;
  }

  Future<bool> regenerate({int? revision, PlayerAction? editedAction}) async {
    final head = _head;
    final replace = revision ?? visibleRevision;
    if (_disposed ||
        head == null ||
        isWorking ||
        isLoading ||
        _externalPending ||
        replace < 1 ||
        replace > head.revision) {
      return false;
    }
    final settings = _requestSettings();
    if (settings == null) return false;
    _phase = ReaderPhase.drafting;
    _draft = StringBuffer();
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
    _draft = StringBuffer();
    _retryIntent = null;
    _cancelRequested = false;
    _activeRequestId = intent.requestId;
    _readEpoch++;
    _changed();
    try {
      final outcome = await engine.submit(
        intent,
        retry: retry,
        onDraft: (delta) {
          if (_disposed || _cancelRequested) return;
          _draft.write(delta);
          _changed();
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
      _history = List.unmodifiable([
        ..._history.where(
          (turn) => turn.expectedRevision < intent.baseRevision,
        ),
        outcome.turn,
      ]);
      _branches = List.unmodifiable([
        ..._branches.where((branch) => branch.id != outcome.timelineId),
        _head!,
      ]);
      _resetInspection();
      _draft = StringBuffer();
      _phase = ReaderPhase.ready;
      _externalPending = false;
      _activeRequestId = null;
      _changed();
      await _refreshSession();
      return true;
    } catch (failure) {
      _draft = StringBuffer();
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
    _readEpoch++;
    _cancelRequested = true;
    final request = _activeRequestId;
    if (request != null) engine.cancel(request);
    super.dispose();
  }
}
