import 'dart:async';

import '../application/timeline_repository.dart';
import '../domain/player_action.dart';
import '../domain/story_guidance.dart';
import 'material_compat.dart';
import 'reader_controller.dart';
import 'reader_views.dart';
import 'reader_message_text.dart';
import 'reader_scene_artwork.dart';
import 'settings_page.dart';
import 'storyyou_session.dart';

final class V2ReaderPage extends StatefulWidget {
  const V2ReaderPage({
    super.key,
    required this.session,
    required this.timelineId,
  });
  final StoryYouSession session;
  final String timelineId;

  @override
  State<V2ReaderPage> createState() => _V2ReaderPageState();
}

final class _V2ReaderPageState extends State<V2ReaderPage> {
  late ReaderController _reader;
  late Listenable _changes;
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _composerKey = GlobalKey();
  final _latestBeatKey = GlobalKey();
  int? _lastSceneRevision;
  String? _lastSceneTimeline;
  bool _navigating = false;
  bool _savingAppearance = false;
  bool get _focusReading => widget.session.preferences.focusReading;
  String? _listener;

  @override
  void initState() {
    super.initState();
    _createReader();
  }

  void _createReader() {
    _reader = ReaderController(
      timelines: widget.session.timelines,
      journal: widget.session.journal,
      engine: widget.session.engine,
      timelineId: widget.timelineId,
      options: () {
        final preferences = widget.session.preferences;
        return ReaderRequestOptions(
          profile: preferences.profile,
          extractObservations: preferences.extractObservations,
          inputTokenBudget: preferences.inputTokenBudget,
          maxOutputTokens: preferences.maxOutputTokens,
          temperature: preferences.temperature,
        );
      },
      newId: widget.session.newId,
      errorMessage: safeUiError,
      onCommitted: widget.session.refresh,
    );
    _lastSceneRevision = null;
    _lastSceneTimeline = null;
    _reader.addListener(_sceneChanged);
    _changes = Listenable.merge([_reader, widget.session]);
    unawaited(_reader.load());
  }

  @override
  void didUpdateWidget(V2ReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session ||
        oldWidget.timelineId != widget.timelineId) {
      _reader.removeListener(_sceneChanged);
      _reader.dispose();
      _navigating = false;
      _listener = null;
      _input.clear();
      _createReader();
    }
  }

  /// Move to the beginning of a newly accepted or deliberately inspected
  /// scene, never on streaming deltas, typing, or preference changes.
  void _sceneChanged() {
    if (_reader.head == null || _reader.isLoading) return;
    final timeline = _reader.timelineId;
    final revision = _reader.visibleRevision;
    if (timeline == _lastSceneTimeline && revision == _lastSceneRevision) return;
    _lastSceneTimeline = timeline;
    _lastSceneRevision = revision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients ||
          timeline != _reader.timelineId || revision != _reader.visibleRevision) {
        return;
      }
      final latest = _latestBeatKey.currentContext;
      if (!_reader.isHistorical && latest != null && _reader.chatHistory.length > 1) {
        unawaited(Scrollable.ensureVisible(latest, alignment: 0));
      } else {
        _scroll.jumpTo(0);
      }
    });
  }

  Future<void> _goToScene(int revision) async {
    if (_navigating) return;
    final reader = _reader;
    setState(() => _navigating = true);
    try {
      await reader.inspectCheckpoint(revision);
    } finally {
      if (mounted && identical(reader, _reader)) {
        setState(() => _navigating = false);
      }
    }
  }

  void _jumpToActions() {
    final target = _composerKey.currentContext;
    if (target != null) {
      unawaited(Scrollable.ensureVisible(target, alignment: 0,
        duration: MediaQuery.of(context).disableAnimations
            ? Duration.zero : const Duration(milliseconds: 180)));
    }
  }

  TextStyle? _proseStyle(BuildContext context) {
    final preferences = widget.session.preferences;
    return Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontSize: preferences.readerFontSize.toDouble(),
      height: preferences.readerLineSpacing,
    );
  }

  Future<void> _saveAppearance(SessionPreferences preferences) async {
    if (_savingAppearance) return;
    final session = widget.session;
    setState(() => _savingAppearance = true);
    try {
      await session.savePreferences(preferences);
    } catch (_) {
      if (mounted && identical(session, widget.session)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reading preferences could not be saved.')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingAppearance = false);
    }
  }

  Future<void> _readingPreferences() async {
    if (_savingAppearance) return;
    final session = widget.session;
    final initial = session.preferences;
    final choice = await showDialog<({int size, double spacing, double opacity, bool artwork, bool focus})>(
      context: context,
      builder: (_) => _ReadingPreferencesDialog(initial: initial),
    );
    if (choice == null || !mounted || !identical(session, widget.session)) return;
    await _saveAppearance(session.preferences.copyWith(
      readerFontSize: choice.size,
      readerLineSpacing: choice.spacing,
      readerBubbleOpacity: choice.opacity,
      showSceneArt: choice.artwork,
      focusReading: choice.focus,
    ));
  }

  /// Icons occupy a small visual footprint but keep full-size touch targets.
  /// The metadata and navigation share a row instead of stacking several chips.
  Widget _sceneNavigation() {
    final revision = _reader.visibleRevision;
    final latest = _reader.head!.revision;
    final enabled = !_navigating && !_reader.isWorking && !_reader.isLoading &&
        !_reader.isHistoryLoading && !_reader.hasStaleHead;
    final theme = Theme.of(context);
    return Row(
      key: const ValueKey('reader-compact-navigation'),
      children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_reader.isHistorical ? 'Checkpoint $revision' : 'Conversation', style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600)),
            if (!_focusReading)
              Text('${_reader.modeLabel} · ${_reader.elapsedTime} elapsed',
                style: theme.textTheme.bodySmall),
          ],
        )),
        if (_reader.isHistorical && revision > 1)
          IconButton(
            key: const ValueKey('reader-previous-scene'),
            tooltip: 'Previous scene',
            iconSize: 20,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: enabled ? () => _goToScene(revision - 1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
        if (revision < latest)
          IconButton(
            key: const ValueKey('reader-next-scene'),
            tooltip: 'Next scene',
            iconSize: 20,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: enabled ? () => _goToScene(revision + 1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        if (!_reader.isHistorical && revision > 0)
          IconButton(
            key: const ValueKey('reader-jump-actions'),
            tooltip: 'Jump to actions',
            iconSize: 20,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: _jumpToActions,
            icon: const Icon(Icons.vertical_align_bottom),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _reader.removeListener(_sceneChanged);
    _reader.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _settings() => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => V2SettingsPage(session: widget.session)),
  );

  Future<void> _inspect(ReaderPanel panel) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.88,
        child: ReaderInspectionPanel(
          controller: _reader,
          initialPanel: panel,
          onCheckpoint: (revision) {
            Navigator.of(sheetContext).pop();
            unawaited(_reader.inspectCheckpoint(revision));
          },
          onOpenBranch: (id) {
            Navigator.of(sheetContext).pop();
            unawaited(_reader.openTimeline(id));
          },
          onFork: (revision) {
            Navigator.of(sheetContext).pop();
            unawaited(_reader.forkAt(revision));
          },
          onRegenerate: (revision) {
            Navigator.of(sheetContext).pop();
            unawaited(_reader.regenerate(revision: revision));
          },
        ),
      ),
    );
  }

  Future<void> _diagnostics() async {
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reveal story spoilers?'),
        scrollable: true,
        content: const Text(
          'Diagnostics include hidden character knowledge, offscreen facts and authored future events. These details are separate from what your character knows.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep hidden'),
          ),
          FilledButton(
            key: const ValueKey('reader-spoiler-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reveal spoilers'),
          ),
        ],
      ),
    );
    if (agreed != true || !mounted) return;
    _reader.revealSpoilers();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.88,
        child: ReaderDiagnosticsView(controller: _reader),
      ),
    );
    _reader.hideSpoilers();
  }

  Future<void> _actions() async {
    final action = await showModalBottomSheet<PlayerAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.82,
        child: _ActionSheet(controller: _reader),
      ),
    );
    if (action != null && mounted) await _reader.submit(action);
  }

  PlayerActionKind? get _effectiveKind {
    final allowed = _reader.allowedActions;
    if (allowed.contains(PlayerActionKind.say)) return PlayerActionKind.say;
    if (allowed.contains(PlayerActionKind.act)) return PlayerActionKind.act;
    return null;
  }

  String? get _sceneSpeaker {
    final state = _reader.visibleState;
    if (state == null) return null;
    final candidate = !_reader.isHistorical &&
            _effectiveKind == PlayerActionKind.say &&
            _reader.dialogueTargets.any((actor) => actor.id == _listener)
        ? _listener
        : _reader.visibleTurn?.playerAction?.targetActorId;
    final location = state.actorLocations['player'];
    return candidate != null &&
            location != null &&
            state.actorLocations[candidate] == location
        ? candidate
        : null;
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || !_reader.canAct || !_reader.hasProfile) return;
    final kind = _effectiveKind;
    if (kind == null) return;
    final target = _reader.dialogueTargets.any((actor) => actor.id == _listener)
        ? _listener
        : null;
    final accepted = kind == PlayerActionKind.act &&
            !_reader.allowedActions.contains(PlayerActionKind.say)
        ? await _reader.submitText(text, kind: PlayerActionKind.act)
        : await _reader.submitRoleplay(text, targetActorId: target);
    if (accepted && mounted) _input.clear();
  }

  Widget? _quickActions(BuildContext context) {
    if (_reader.head == null || _reader.isHistorical || _reader.isLoading ||
        MediaQuery.of(context).viewInsets.bottom > 0 ||
        (_focusReading && !_reader.isWorking) ||
        (_reader.visibleRevision == 0 && !_reader.isWorking)) {
      return null;
    }
    final colors = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('reader-quick-actions'),
      color: colors.surfaceContainerHighest,
      child: SafeArea(top: false, child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(children: [
          if (!_focusReading) ...[
            IconButton(
              key: const ValueKey('reader-quick-journal'),
              tooltip: 'Open story journal',
              iconSize: 20,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: () => _inspect(ReaderPanel.world),
              icon: const Icon(Icons.menu_book_outlined),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(child: FilledButton.icon(
            key: const ValueKey('reader-quick-respond'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _reader.isWorking
                ? (_reader.phase == ReaderPhase.cancelling ? null : _reader.cancel)
                : _jumpToActions,
            icon: Icon(_reader.isWorking ? Icons.stop_circle_outlined : Icons.edit_outlined, size: 18),
            label: Text(_reader.isWorking ? 'Cancel' : 'Respond'),
          )),
        ]),
      )),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _changes,
    builder: (context, _) {
      final color = Theme.of(context).colorScheme;
      return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop && _reader.isWorking) _reader.cancel();
        },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 52,
            leadingWidth: 48,
            iconTheme: IconThemeData(size: 20, color: color.onSurface),
            actionsIconTheme: IconThemeData(size: 20, color: color.onSurface),
            titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color.onSurface, fontWeight: FontWeight.w700),
            title: Text(
              _reader.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              PopupMenuButton<String>(
                key: const ValueKey('reader-menu'),
                tooltip: 'Reader menu',
                onSelected: (value) {
                  if (value == 'settings') {
                    unawaited(_settings());
                  } else if (value == 'focus') {
                    unawaited(_saveAppearance(widget.session.preferences.copyWith(
                      focusReading: !_focusReading,
                    )));
                  } else if (value == 'story-note') {
                    unawaited(_editStoryNote());
                  } else if (value == 'previous-scene') {
                    unawaited(_goToScene(_reader.visibleRevision - 1));
                  } else if (value == 'reading') {
                    unawaited(_readingPreferences());
                  } else if (value == 'diagnostics') {
                    unawaited(_diagnostics());
                  } else if (value == 'reload') {
                    unawaited(_reader.load());
                  } else {
                    unawaited(_inspect(ReaderPanel.values.byName(value)));
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'world', child: Text('World')),
                  const PopupMenuItem(value: 'cast', child: Text('Cast')),
                  const PopupMenuItem(
                    value: 'memory',
                    child: Text('Your memory'),
                  ),
                  if (_reader.supportsStoryNotes)
                    PopupMenuItem(
                      value: 'story-note',
                      enabled: _reader.canEditStoryNote,
                      child: const Text('Story notes (OOC)'),
                    ),
                  if (!_reader.isHistorical && _reader.visibleRevision > 1)
                    PopupMenuItem(
                      value: 'previous-scene',
                      enabled: _reader.canAct && !_navigating,
                      child: const Text('Review previous scene'),
                    ),
                  const PopupMenuItem(
                    value: 'timeline',
                    child: Text('Timeline & branches'),
                  ),
                  PopupMenuItem(
                    value: 'reload',
                    enabled: !_reader.isWorking,
                    child: const Text('Reload saved scene'),
                  ),
                  PopupMenuItem(
                    value: 'focus',
                    enabled: !_savingAppearance,
                    child: Text(_focusReading ? 'Exit focus mode' : 'Focus mode'),
                  ),
                  PopupMenuItem(
                    value: 'reading',
                    enabled: !_savingAppearance,
                    child: const Text('Reading appearance'),
                  ),
                  const PopupMenuItem(
                    value: 'settings',
                    child: Text('AI & reader settings'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'diagnostics',
                    child: Text('Diagnostics · spoilers'),
                  ),
                ],
              ),
            ],
          ),
          bottomNavigationBar: _quickActions(context),
          body: SafeArea(
            top: false,
            child: _reader.head == null
                ? _initialState(context)
                : SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _sceneNavigation(),
                            if (_reader.isHistorical) ...[
                              const SizedBox(height: 12),
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Reading an earlier checkpoint. Fork here to take another path.',
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          TextButton(
                                            key: const ValueKey(
                                              'reader-return-latest',
                                            ),
                                            onPressed: _reader.isWorking || _navigating
                                                ? null
                                                : () => _goToScene(_reader.head!.revision),
                                            child: const Text(
                                              'Return to latest',
                                            ),
                                          ),
                                          OutlinedButton(
                                            onPressed: _reader.isWorking || _navigating
                                                ? null
                                                : () => _reader.forkAt(
                                                    _reader.visibleRevision,
                                                  ),
                                            child: const Text('Fork here'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (!_reader.isHistorical) _conversationHistory(context),
                            if (widget.session.preferences.showSceneArt && !_focusReading)
                              if (_reader.visibleState case final state?)
                                RepaintBoundary(
                                  child: ReaderSceneArtwork(
                                    scenarioId: state.scenarioId,
                                    locationName: _reader.locationName,
                                    actorLocations: state.actorLocations,
                                    speakerId: _sceneSpeaker,
                                    speakerName: _sceneSpeaker == null
                                        ? null
                                        : _reader.actorName(_sceneSpeaker!),
                                  ),
                                ),
                            const SizedBox(height: 10),
                            if (_reader.acceptedNarration.isNotEmpty)
                              KeyedSubtree(
                                key: _latestBeatKey,
                                child: _narratorBubble(context, _reader.acceptedNarration,
                                  textKey: const ValueKey('reader-accepted')),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 28,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'The story is yours to begin.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Take a moment, choose your model, then open the first scene.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge,
                                    ),
                                  ],
                                ),
                              ),
                            if (!_reader.isHistorical && _reader.visibleTurn?.playerAction != null &&
                                 _reader.visibleTurn?.playerAction?.arcChoice == null)
                               _replyControls(),
                             if (_reader.isWorking) ...[
                              const SizedBox(height: 24),
                              Semantics(
                                liveRegion: true,
                                child: Card(
                                  key: const ValueKey('reader-draft'),
                                  color: color.surfaceContainerHighest,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          _reader.phase ==
                                                  ReaderPhase.cancelling
                                              ? 'Cancelling…'
                                              : 'Draft · not saved yet',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge,
                                        ),
                                        const SizedBox(height: 12),
                                        if (_reader.draftText.isEmpty)
                                          const LinearProgressIndicator()
                                        else
                                          readerMessageText(
                                            text: _reader.draftText,
                                            style: _proseStyle(context),
                                            narratedColor: color.onSurfaceVariant,
                                          ),
                                        const SizedBox(height: 12),
                                        OutlinedButton.icon(
                                          key: const ValueKey('reader-cancel'),
                                          onPressed:
                                              _reader.phase ==
                                                  ReaderPhase.cancelling
                                              ? null
                                              : _reader.cancel,
                                          icon: const Icon(
                                            Icons.stop_circle_outlined,
                                          ),
                                          label: const Text(
                                            'Cancel generation',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (_reader.problem != null) ...[
                              const SizedBox(height: 20),
                              Semantics(
                                liveRegion: true,
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          _reader.problem!,
                                          key: const ValueKey('reader-problem'),
                                        ),
                                        const SizedBox(height: 8),
                                        if (_reader.canRetry) ...[
                                          Text(
                                            _reader.retryModelLabel!,
                                            key: const ValueKey(
                                              'reader-retry-model',
                                            ),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            _reader.retryActionLabel!,
                                            key: const ValueKey(
                                              'reader-retry-action',
                                            ),
                                            maxLines: 4,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            if (_reader.canRetry)
                                              FilledButton(
                                                key: const ValueKey(
                                                  'reader-retry',
                                                ),
                                                onPressed: _reader.retry,
                                                child: const Text(
                                                  'Retry this request',
                                                ),
                                              ),
                                            if (_reader.hasStaleHead)
                                              TextButton(
                                                onPressed: _reader.load,
                                                child: const Text(
                                                  'Reload saved scene',
                                                ),
                                              ),
                                            TextButton(
                                              onPressed: _reader.dismissProblem,
                                              child: const Text('Dismiss'),
                                            ),
                                          ],
                                        ),
                                        if (_reader.canRetry)
                                          Text(
                                            'Retry uses the original action and model settings.',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (_reader.hasExternalPending) ...[
                              const SizedBox(height: 16),
                              const Text(
                                'Another request is still in progress. Reload after it settles before starting a new turn.',
                              ),
                            ],
                            const SizedBox(height: 16),
                            if (!_reader.hasProfile) _setupCard(context),
                            if (_reader.head!.revision == 0 &&
                                !_reader.isHistorical)
                              FilledButton.icon(
                                key: const ValueKey('reader-begin'),
                                onPressed:
                                    _reader.canBegin && _reader.hasProfile
                                    ? () =>
                                          _reader.submit(PlayerAction.opening())
                                    : null,
                                icon: const Icon(Icons.auto_stories_outlined),
                                label: const Text('Begin story'),
                              )
                            else if (!_reader.isHistorical)
                              KeyedSubtree(key: _composerKey, child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                    Text('Your message', style: Theme.of(context).textTheme.titleSmall),
                                    const SizedBox(height: 8),
                                    _composer(context),
                                  ]),
                                ),
                              )),
                            if (_reader.isLoading)
                              const Padding(
                                padding: EdgeInsets.only(top: 16),
                                child: LinearProgressIndicator(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      );
    },
  );

  Widget _initialState(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: _reader.isLoading
          ? const CircularProgressIndicator(key: ValueKey('reader-loading'))
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _reader.problem ?? 'This story could not be opened.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _reader.load,
                  child: const Text('Reload story'),
                ),
              ],
            ),
    ),
  );

  Widget _setupCard(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Choose an AI model before starting a new turn. You can keep reading saved scenes.',
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const ValueKey('reader-settings'),
              onPressed: _settings,
              child: const Text('Set up AI'),
            ),
          ],
        ),
      ),
    ),
  );

  Future<String?> _messageDialog({
    required String title, required String explanation, required String initial,
    required int maxLength, required String confirm,
  }) async {
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(explanation),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('reader-guidance-input'),
              initialValue: initial, minLines: 3, maxLines: 6,
              maxLength: maxLength, autofocus: true,
              onChanged: (text) => value = text,
            ),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(value.trim()),
            child: Text(confirm)),
        ],
      ),
    );
  }

  Future<void> _correctReply() async {
    final reader = _reader;
    final revision = reader.visibleRevision;
    final timeline = reader.timelineId;
    final value = await _messageDialog(title: 'Correct reply',
      explanation: 'Tell the narrator what to fix. Your character will not say this. '
          'The previous reply stays saved until its replacement succeeds.',
      initial: '', maxLength: maxStoryGuidanceLength, confirm: 'Regenerate');
    if (!mounted || !identical(reader, _reader) || reader.timelineId != timeline ||
        reader.visibleRevision != revision || value == null || value.isEmpty ||
        !reader.canAct) {
      return;
    }
    await reader.regenerate(revision: revision, rewriteDirection: value);
  }

  Future<void> _editMessage() async {
    final reader = _reader;
    final revision = reader.visibleRevision;
    final timeline = reader.timelineId;
    final action = reader.visibleTurn?.playerAction;
    if (action == null || !reader.canEditLatestMessage) return;
    final initial = !action.isRoleplay && action.kind == PlayerActionKind.act
        ? '*${action.text.replaceAll('*', r'\*')}*' : action.text;
    final value = await _messageDialog(title: 'Edit your message',
      explanation: 'Edit your last message, then regenerate the response from the same point.',
      initial: initial, maxLength: 8000, confirm: 'Send edit');
    if (!mounted || !identical(reader, _reader) || reader.timelineId != timeline ||
        reader.visibleRevision != revision || value == null || value.isEmpty ||
        value == initial) {
      return;
    }
    await reader.editLatestMessage(value);
  }

  Future<void> _editStoryNote() async {
    final reader = _reader;
    final timeline = reader.timelineId;
    if (!reader.canEditStoryNote) return;
    final value = await _messageDialog(title: 'Story notes (OOC)',
      explanation: 'Persistent guidance for this chat only. Use it for pacing, '
          'facts the narrator should remember, or boundaries. Characters do not '
          'hear these notes. Clear the field to remove the note.',
      initial: reader.storyNote ?? '', maxLength: maxStoryGuidanceLength,
      confirm: 'Save');
    if (!mounted || !identical(reader, _reader) ||
        reader.timelineId != timeline || value == null) {
      return;
    }
    await reader.saveStoryNote(value);
  }

  Widget _replyControls() {
    final enabled = _reader.canAct && _reader.hasProfile;
    return Align(
      alignment: Alignment.centerRight,
      child: Wrap(spacing: 0, children: [
        IconButton(key: const ValueKey('reader-regenerate-latest'),
          tooltip: 'Regenerate reply', icon: const Icon(Icons.refresh, size: 19),
          onPressed: enabled ? () => unawaited(_reader.regenerate()) : null),
        IconButton(key: const ValueKey('reader-correct-reply'),
          tooltip: 'Correct reply (out of character)', icon: const Icon(Icons.tune, size: 19),
          onPressed: enabled ? _correctReply : null),
        if (_reader.canEditLatestMessage)
          IconButton(key: const ValueKey('reader-edit-message'),
            tooltip: 'Edit your last message', icon: const Icon(Icons.edit_outlined, size: 19),
            onPressed: enabled ? _editMessage : null),
      ]),
    );
  }

  Widget _narratorBubble(BuildContext context, String text, {Key? textKey}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(
          alpha: widget.session.preferences.readerBubbleOpacity),
        borderRadius: BorderRadius.circular(12),
      ),
      child: readerMessageText(text: text, key: textKey,
        style: _proseStyle(context)?.copyWith(color: colors.onSurface),
        narratedColor: colors.onSurfaceVariant),
    );
  }

  Widget _playerBubble(BuildContext context, TurnCommit turn) {
    final colors = Theme.of(context).colorScheme;
    final action = turn.playerAction;
    final opacity = widget.session.preferences.readerBubbleOpacity;
    // Blend the accent into the underlying surface; choose the corresponding
    // foreground for readability even when the backing is fully transparent.
    final foreground = opacity >= 0.5 ? colors.onPrimaryContainer : colors.onSurface;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 10, left: 28),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: opacity),
          borderRadius: BorderRadius.circular(14),
        ),
        child: readerMessageText(
          text: turn.action,
          style: _proseStyle(context)?.copyWith(color: foreground),
          narratedColor: foreground,
          formatActions: action?.isRoleplay == true,
          allNarrated: action?.isRoleplay == false && action?.kind == PlayerActionKind.act,
        ),
      ),
    );
  }

  Widget _conversationHistory(BuildContext context) {
    final turns = _reader.chatHistory;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (_reader.hasEarlierChat)
        TextButton.icon(
          key: const ValueKey('reader-earlier-chat'),
          onPressed: _reader.isHistoryLoading || _reader.isWorking
              ? null : () async {
                  final oldExtent = _scroll.hasClients ? _scroll.position.maxScrollExtent : 0.0;
                  final oldOffset = _scroll.hasClients ? _scroll.offset : 0.0;
                  if (await _reader.loadEarlierChat()) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted || !_scroll.hasClients) return;
                      final extent = _scroll.position.maxScrollExtent;
                      _scroll.jumpTo((oldOffset + extent - oldExtent)
                          .clamp(0.0, extent).toDouble());
                    });
                  }
                },
          icon: const Icon(Icons.history),
          label: const Text('Load earlier messages'),
        ),
      if (_reader.historyProblem != null) Text(_reader.historyProblem!),
      for (final turn in turns.take(turns.isEmpty ? 0 : turns.length - 1)) ...[
        if (turn.playerAction?.kind != PlayerActionKind.opening)
          _playerBubble(context, turn),
        _narratorBubble(context, turn.narration),
        const SizedBox(height: 16),
      ],
      if (turns.length > 1) const Divider(),
      if (turns.isNotEmpty && turns.last.playerAction?.kind != PlayerActionKind.opening)
        _playerBubble(context, turns.last),
    ]);
  }

  Widget _composer(BuildContext context) {
    final kind = _effectiveKind;
    final enabled = _reader.canAct && _reader.hasProfile;
    final targets = _reader.dialogueTargets;
    final selectedTarget = targets.any((actor) => actor.id == _listener)
        ? _listener
        : '';
    final allowed = _reader.allowedActions;
    final extraActions =
        allowed.contains(PlayerActionKind.wait) ||
        allowed.contains(PlayerActionKind.move) ||
        _reader.rpgChoices.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kind != null) ...[
          if (kind == PlayerActionKind.say && targets.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              key: ValueKey('reader-listener-${_reader.visibleRevision}'),
              initialValue: selectedTarget,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Listener',
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('Current scene', overflow: TextOverflow.ellipsis),
                ),
                for (final actor in targets)
                  DropdownMenuItem(
                    value: actor.id,
                    child: Text(actor.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: enabled
                  ? (value) =>
                        setState(() => _listener = value == '' ? null : value)
                  : null,
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            key: const ValueKey('reader-input'),
            controller: _input,
            enabled: enabled,
            minLines: 2,
            maxLines: 5,
            maxLength: 8000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Your message',
              hintText: kind == PlayerActionKind.say
                  ? 'Speak normally. Use *actions or thoughts*.'
                  : 'What do you do?',
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              counterText: '',
            ),
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _input,
            builder: (context, value, _) => FilledButton.icon(
              key: const ValueKey('reader-send'),
              onPressed: enabled && value.text.trim().isNotEmpty ? _send : null,
              icon: const Icon(Icons.arrow_upward, size: 18),
              label: const Text('Send'),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (allowed.contains(PlayerActionKind.continueStory))
              OutlinedButton.icon(
                key: const ValueKey('reader-continue'),
                onPressed: enabled
                    ? () => _reader.submit(PlayerAction.continueStory())
                    : null,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Continue'),
              ),
            if (extraActions)
              OutlinedButton.icon(
                key: const ValueKey('reader-actions'),
                onPressed: enabled ? _actions : null,
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('More actions'),
              ),
            TextButton.icon(
              onPressed: () => _inspect(ReaderPanel.timeline),
              icon: const Icon(Icons.history, size: 18),
              label: const Text('Timeline'),
            ),
          ],
        ),
        if (kind == null &&
            !allowed.contains(PlayerActionKind.continueStory) &&
            !extraActions)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('Actions are limited by this scenario.'),
          ),
      ],
    );
  }
}

/// Local preview only; applying writes presentation preferences once.
final class _ReadingPreferencesDialog extends StatefulWidget {
  const _ReadingPreferencesDialog({required this.initial});
  final SessionPreferences initial;

  @override
  State<_ReadingPreferencesDialog> createState() => _ReadingPreferencesDialogState();
}

final class _ReadingPreferencesDialogState extends State<_ReadingPreferencesDialog> {
  late int _size;
  late double _spacing;
  late double _opacity;
  late bool _artwork;
  late bool _focus;

  @override
  void initState() {
    super.initState();
    _size = widget.initial.readerFontSize;
    _spacing = widget.initial.readerLineSpacing;
    _opacity = widget.initial.readerBubbleOpacity;
    _artwork = widget.initial.showSceneArt;
    _focus = widget.initial.focusReading;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Reading appearance'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Text size'),
        Wrap(
          spacing: 8,
          children: [
            for (final size in SessionPreferences.readerFontSizes)
              ChoiceChip(
                key: ValueKey('reader-font-$size'),
                label: Text('$size'),
                selected: size == _size,
                onSelected: (_) => setState(() => _size = size),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Text('Line spacing'),
        Wrap(
          spacing: 8,
          children: [
            for (final (index, spacing) in SessionPreferences.readerLineSpacings.indexed)
              ChoiceChip(
                key: ValueKey('reader-spacing-$index'),
                label: Text(const ['Compact', 'Comfortable', 'Spacious'][index]),
                selected: spacing == _spacing,
                onSelected: (_) => setState(() => _spacing = spacing),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Text background · ${(_opacity * 100).round()}%'),
        Slider(
          key: const ValueKey('reader-bubble-opacity'),
          value: _opacity, min: 0, max: 1, divisions: 10,
          label: '${(_opacity * 100).round()}%',
          onChanged: (value) => setState(() => _opacity = value),
        ),
        SwitchListTile(
          key: const ValueKey('reader-show-art'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Show scene artwork'),
          subtitle: const Text('Turn off for a text-only reading experience.'),
          value: _artwork,
          onChanged: (value) => setState(() => _artwork = value),
        ),
        SwitchListTile(
          key: const ValueKey('reader-focus-reading'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Focus mode'),
          subtitle: const Text('Hide artwork and the extra action bar. Text size stays the same.'),
          value: _focus,
          onChanged: (value) => setState(() => _focus = value),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow.withValues(alpha: _opacity),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'The lantern glows softly as the road stretches into the distance.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: _size.toDouble(), height: _spacing,
            ),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel')),
      FilledButton(
        key: const ValueKey('reader-save-appearance'),
        onPressed: () => Navigator.of(context).pop(
          (size: _size, spacing: _spacing, opacity: _opacity, artwork: _artwork, focus: _focus),
        ),
        child: const Text('Apply'),
      ),
    ],
  );
}

final class _ActionSheet extends StatefulWidget {
  const _ActionSheet({required this.controller});
  final ReaderController controller;
  @override
  State<_ActionSheet> createState() => _ActionSheetState();
}

final class _ActionSheetState extends State<_ActionSheet> {
  final _minutes = TextEditingController(text: '15');
  String? _error;
  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  void _wait() {
    final minutes = int.tryParse(_minutes.text.trim());
    if (minutes == null || minutes < 1 || minutes > 1440) {
      setState(() => _error = 'Choose between 1 and 1,440 minutes.');
      return;
    }
    Navigator.of(context).pop(PlayerAction.wait(minutes));
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final allowed = controller.allowedActions;
    final destinations = controller.travelDestinations;
    final rpg = controller.rpgChoices;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Choose your next action',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Close actions',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (allowed.contains(PlayerActionKind.wait)) ...[
            const SizedBox(height: 20),
            Text('Wait', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('reader-wait-minutes'),
              controller: _minutes,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: InputDecoration(
                labelText: 'Minutes',
                errorText: _error,
                counterText: '',
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const ValueKey('reader-wait-submit'),
              onPressed: _wait,
              child: const Text('Wait this long'),
            ),
          ],
          if (allowed.contains(PlayerActionKind.move)) ...[
            const SizedBox(height: 24),
            Text('Travel', style: Theme.of(context).textTheme.titleMedium),
            if (destinations.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'No destination is available from your current location.',
                ),
              ),
            for (final destination in destinations)
              ListTile(
                contentPadding: EdgeInsets.zero,
                key: ValueKey('reader-move-${destination.id}'),
                title: Text(destination.name),
                subtitle: const Text('5 minutes'),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () =>
                    Navigator.of(context)
                        .pop(PlayerAction.move(destination.id)),
              ),
          ],
          if (rpg.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Available RPG actions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final choice in rpg)
              ListTile(
                contentPadding: EdgeInsets.zero,
                key: ValueKey(
                  'reader-rpg-${choice.action.rpgCommand!.kind.name}-${choice.action.rpgCommand!.id}'
                  '${choice.action.rpgCommand!.assistantId == null ? '' : '-with-${choice.action.rpgCommand!.assistantId}'}',
                ),
                title: Text(choice.label),
                subtitle: Text(
                  '${choice.minutes} ${choice.minutes == 1 ? 'minute' : 'minutes'}'
                  '${choice.details.isEmpty ? '' : '\n${choice.details}'}',
                ),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () => Navigator.of(context).pop(choice.action),
              ),
          ],
        ],
      ),
    );
  }
}
