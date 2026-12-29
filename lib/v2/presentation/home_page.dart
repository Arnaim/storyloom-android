import 'dart:async';

import '../application/scenario_catalog.dart';
import '../application/timeline_repository.dart';
import '../domain/scenario_assets.dart';
import '../domain/scenario_definition.dart';
import '../domain/scenario_draft.dart';
import 'artwork_image.dart';
import 'adventure_backup_page.dart';
import 'material_compat.dart';
import 'storyyou_style.dart';
import 'reader_page.dart';
import 'scenario_detail_page.dart';
import 'scenario_editor_page.dart';
import 'scenario_transfer_page.dart';
import 'settings_page.dart';
import 'storyyou_session.dart';

enum _LibraryTab { discover, adventures, drafts }

enum _AudienceFilter { all, general, mature }

enum _ModeFilter { all, character, story, livingWorld }

enum _ScenarioMenuAction { edit, copy, export }

String _modeName(ExperienceMode mode) => switch (mode) {
  ExperienceMode.character => 'Character',
  ExperienceMode.story => 'Story',
  ExperienceMode.livingWorld => 'Living World',
};

/// Read-only library navigation. A new adventure, draft, import or generation
/// requires its own explicit action; refreshing never starts world activity.
class V2HomePage extends StatefulWidget {
  const V2HomePage({super.key, required this.session});
  final StoryYouSession session;

  @override
  State<V2HomePage> createState() => _V2HomePageState();
}

class _V2HomePageState extends State<V2HomePage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  _LibraryTab _tab = _LibraryTab.discover;
  _AudienceFilter _audience = _AudienceFilter.all;
  _ModeFilter _mode = _ModeFilter.all;
  String? _genre;
  bool _working = false;
  bool _dismissedRecovery = false;
  bool _dismissedSettings = false;
  String? _actionError;
  final _adventureTitles = <(String, int), String>{};
  final _loadingAdventureTitles = <(String, int)>{};
  final _failedAdventureTitles = <(String, int)>{};
  int _titleEpoch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = widget.session;
      if (mounted &&
          !session.loading &&
          session.error == null &&
          session.catalogEntries.isEmpty &&
          session.adventures.isEmpty &&
          session.savedDrafts.isEmpty) {
        unawaited(session.refresh());
      }
    });
  }

  @override
  void didUpdateWidget(covariant V2HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      _titleEpoch++;
      _adventureTitles.clear();
      _loadingAdventureTitles.clear();
      _failedAdventureTitles.clear();
    }
  }

  @override
  void dispose() {
    _titleEpoch++;
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String get _query => _search.text.trim().toLowerCase();
  bool get _hasFilters =>
      _query.isNotEmpty ||
      _audience != _AudienceFilter.all ||
      _mode != _ModeFilter.all || _genre != null;

  void _select(_LibraryTab tab) {
    if (_tab == tab) return;
    setState(() {
      _tab = tab;
      _search.clear();
      _audience = _AudienceFilter.all;
      _mode = _ModeFilter.all;
      _genre = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  bool _ratingMatches(AudienceRating rating) => switch (_audience) {
    _AudienceFilter.all => true,
    _AudienceFilter.general => rating == AudienceRating.general,
    _AudienceFilter.mature => rating == AudienceRating.mature,
  };

  bool _modeMatches(Iterable<ExperienceMode> modes) =>
      _mode == _ModeFilter.all || modes.any((mode) => mode.name == _mode.name);

  String _adventureTitle(TimelineHead head) {
    final key = (head.state.scenarioId, head.state.scenarioRevision);
    final cached = _adventureTitles[key];
    if (cached != null) return cached;
    final entry = widget.session.catalogEntries
        .where((entry) => entry.id == key.$1 && entry.revision == key.$2)
        .firstOrNull;
    if (entry != null) return _adventureTitles[key] = entry.title;
    if (!_loadingAdventureTitles.contains(key) &&
        !_failedAdventureTitles.contains(key)) {
      _loadingAdventureTitles.add(key);
      unawaited(_loadAdventureTitle(head, key, _titleEpoch));
    }
    return 'Saved adventure';
  }

  Future<void> _loadAdventureTitle(
    TimelineHead head,
    (String, int) key,
    int epoch,
  ) async {
    try {
      final scenario = await widget.session.timelines.scenarioFor(head.id);
      if (scenario.id != key.$1 || scenario.revision != key.$2) {
        throw StateError('The timeline returned a different scenario revision');
      }
      if (!mounted || epoch != _titleEpoch) return;
      setState(() {
        _adventureTitles[key] = scenario.title;
        _loadingAdventureTitles.remove(key);
      });
    } catch (_) {
      if (!mounted || epoch != _titleEpoch) return;
      setState(() {
        _failedAdventureTitles.add(key);
        _loadingAdventureTitles.remove(key);
      });
    }
  }

  Future<void> _refresh() async {
    if (_actionError != null) setState(() => _actionError = null);
    _failedAdventureTitles.clear();
    await widget.session.refresh();
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => page));
    if (mounted) await widget.session.refresh();
  }

  Future<void> _newDraft() async {
    if (_working) return;
    setState(() {
      _working = true;
      _actionError = null;
    });
    try {
      final draft = await widget.session.creator.create(
        draftId: widget.session.newId('draft'),
        scenarioId: widget.session.newId('scenario'),
      );
      await widget.session.refresh();
      if (!mounted) return;
      await _open(
        V2ScenarioEditorPage(session: widget.session, draftId: draft.draftId),
      );
    } catch (failure) {
      if (mounted) setState(() => _actionError = safeUiError(failure));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _scenarioAction(
    ScenarioSummary entry,
    _ScenarioMenuAction action,
  ) async {
    if (_working) return;
    setState(() {
      _working = true;
      _actionError = null;
    });
    try {
      if (action == _ScenarioMenuAction.export) {
        final scenario = await widget.session.catalog.getScenario(
          entry.id,
          revision: entry.revision,
        );
        if (scenario.id != entry.id || scenario.revision != entry.revision) {
          throw StateError('The catalog returned a different revision');
        }
        if (!mounted) return;
        await _open(
          V2ScenarioTransferPage(
            session: widget.session,
            exportScenario: scenario,
          ),
        );
      } else {
        final editable =
            entry.origin != ScenarioOrigin.builtIn &&
            !entry.id.startsWith('legacy:');
        final draft = action == _ScenarioMenuAction.edit && editable
            ? await widget.session.creator.edit(
                draftId: widget.session.newId('draft'),
                scenarioId: entry.id,
                revision: entry.revision,
              )
            : await widget.session.creator.copy(
                draftId: widget.session.newId('draft'),
                scenarioId: entry.id,
                revision: entry.revision,
                newScenarioId: widget.session.newId('scenario'),
              );
        await widget.session.refresh();
        if (!mounted) return;
        await _open(
          V2ScenarioEditorPage(session: widget.session, draftId: draft.draftId),
        );
      }
    } catch (failure) {
      if (mounted) setState(() => _actionError = safeUiError(failure));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Widget _notice(String message, {VoidCallback? dismiss, bool retry = false}) =>
      Semantics(
        liveRegion: true,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message),
                if (dismiss != null || retry) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (retry)
                        TextButton.icon(
                          key: const Key('library-retry'),
                          onPressed: widget.session.loading ? null : _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      if (dismiss != null)
                        TextButton(
                          onPressed: dismiss,
                          child: const Text('Dismiss'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );

  Widget _filters() {
    final audience = DropdownButtonFormField<_AudienceFilter>(
      key: ValueKey('library-audience-${_audience.name}'),
      initialValue: _audience,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Audience'),
      items: [
        for (final value in _AudienceFilter.values)
          DropdownMenuItem(
            value: value,
            child: Text(
              switch (value) {
                _AudienceFilter.all => 'All ratings',
                _AudienceFilter.general => 'General',
                _AudienceFilter.mature => 'Mature · 18+',
              },
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _audience = value);
      },
    );
    final mode = DropdownButtonFormField<_ModeFilter>(
      key: ValueKey('library-mode-${_mode.name}'),
      initialValue: _mode,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Experience'),
      items: [
        for (final value in _ModeFilter.values)
          DropdownMenuItem(
            value: value,
            child: Text(
              switch (value) {
                _ModeFilter.all => 'All experiences',
                _ModeFilter.character => 'Character',
                _ModeFilter.story => 'Story',
                _ModeFilter.livingWorld => 'Living World',
              },
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _mode = value);
      },
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Row(
            children: [
              Expanded(child: audience),
              const SizedBox(width: 12),
              Expanded(child: mode),
            ],
          );
        }
        return Column(children: [audience, const SizedBox(height: 12), mode]);
      },
    );
  }

  Widget _genreRail() {
    final genres = widget.session.catalogEntries
        .map((entry) => entry.genre.trim()).where((genre) => genre.isNotEmpty).toSet().toList()..sort();
    if (genres.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
          key: const ValueKey('library-genre-all'),
          label: const Text('All genres'), selected: _genre == null,
          onSelected: (_) => setState(() => _genre = null),
        )),
        for (final genre in genres)
          Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
            key: ValueKey('library-genre-$genre'),
            label: Text(genre), selected: _genre == genre,
            onSelected: (selected) => setState(() => _genre = selected ? genre : null),
          )),
      ]),
    );
  }

  Widget _header() {
    final session = widget.session;
    final (title, explanation, searchLabel) = switch (_tab) {
      _LibraryTab.discover => (
        'Discover',
        'Choose a scenario for a fresh adventure.',
        'Search scenarios',
      ),
      _LibraryTab.adventures => (
        'Adventures',
        'Return to a saved story or one of its alternate timelines.',
        'Search adventures',
      ),
      _LibraryTab.drafts => (
        'Drafts',
        'Continue creating your scenarios.',
        'Search drafts',
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (session.loading) ...[
          const LinearProgressIndicator(semanticsLabel: 'Refreshing library'),
          const SizedBox(height: 16),
        ],
        if (session.interruptedRequests > 0 && !_dismissedRecovery) ...[
          _notice(
            '${session.interruptedRequests} unfinished ${session.interruptedRequests == 1 ? 'generation was' : 'generations were'} stopped during recovery. Open an adventure to choose how to continue from its saved scene.',
            dismiss: () => setState(() => _dismissedRecovery = true),
          ),
          const SizedBox(height: 8),
        ],
        if (session.settingsNotice != null && !_dismissedSettings) ...[
          _notice(
            session.settingsNotice!,
            dismiss: () => setState(() => _dismissedSettings = true),
          ),
          const SizedBox(height: 8),
        ],
        if (_tab == _LibraryTab.discover)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF33214F), Color(0xFF201A36)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome, color: Color(0xFFC4B5FD), size: 20),
                SizedBox(height: 12),
                Text('Every story begins with you.', style: TextStyle(
                  color: Color(0xFFF5F3FF), fontSize: 25, fontWeight: FontWeight.w700, height: 1.18)),
                SizedBox(height: 6),
                Text('Choose your world. Make your own choices.',
                  style: TextStyle(color: Color(0xFFD6CCE9), fontSize: 14)),
              ],
            ),
          ),
        if (_tab == _LibraryTab.discover) const SizedBox(height: 20),
        StoryYouSectionHeader(
          title: title, subtitle: explanation,
          icon: switch (_tab) {
            _LibraryTab.discover => Icons.explore_outlined,
            _LibraryTab.adventures => Icons.auto_stories_outlined,
            _LibraryTab.drafts => Icons.edit_note_outlined,
          },
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const Key('library-new-scenario'),
              onPressed: _working ? null : _newDraft,
              icon: const Icon(Icons.add),
              label: Text(_working ? 'Opening…' : 'New scenario'),
            ),
            OutlinedButton.icon(
              key: const Key('library-import'),
              onPressed: _working
                  ? null
                  : () => _open(V2ScenarioTransferPage(session: session)),
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('Import scenario'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          key: const Key('library-search'),
          controller: _search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: searchLabel,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(_search.clear),
                  ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (_tab != _LibraryTab.drafts) ...[
          const SizedBox(height: 16),
          _filters(),
        ],
        if (_tab == _LibraryTab.discover) ...[
          const SizedBox(height: 12),
          _genreRail(),
        ],
        if (_hasFilters)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('library-clear-filters'),
              onPressed: () => setState(() {
                _search.clear();
                _audience = _AudienceFilter.all;
                _mode = _ModeFilter.all;
                _genre = null;
              }),
              child: const Text('Clear filters'),
            ),
          ),
        if (session.error != null) ...[
          const SizedBox(height: 12),
          _notice(session.error!, retry: true),
        ],
        if (_actionError != null) ...[
          const SizedBox(height: 12),
          _notice(
            _actionError!,
            dismiss: () => setState(() => _actionError = null),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _empty(bool hasEntries) {
    final (title, description) = hasEntries || _hasFilters
        ? ('No matches', 'Try another search or clear your filters.')
        : switch (_tab) {
            _LibraryTab.discover => (
              'No scenarios yet',
              'Create a scenario or import a scenario package to begin.',
            ),
            _LibraryTab.adventures => (
              'No adventures yet',
              'Choose a scenario in Discover to start your own story.',
            ),
            _LibraryTab.drafts => (
              'No drafts yet',
              'Create a new scenario, or make an editable copy from Discover.',
            ),
          };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(Icons.auto_stories_outlined, size: 40),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center),
          if (!hasEntries &&
              !_hasFilters &&
              _tab == _LibraryTab.adventures) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _select(_LibraryTab.discover),
              child: const Text('Discover scenarios'),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _rows() {
    final session = widget.session;
    final hasEntries = switch (_tab) {
      _LibraryTab.discover => session.catalogEntries.isNotEmpty,
      _LibraryTab.adventures => session.adventures.isNotEmpty,
      _LibraryTab.drafts => session.savedDrafts.isNotEmpty,
    };
    if (session.loading && !hasEntries) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: Text('Loading your library…')),
        ),
      ];
    }
    final rows = <Widget>[];
    switch (_tab) {
      case _LibraryTab.discover:
        for (final entry in session.catalogEntries) {
          final publicSearch = [
            entry.title,
            entry.description,
            entry.genre,
            ...entry.tags,
          ].join(' ').toLowerCase();
          if (!publicSearch.contains(_query) ||
              !_ratingMatches(entry.rating) ||
              !_modeMatches(entry.allowedModes) ||
              (_genre != null && entry.genre.trim() != _genre)) {
            continue;
          }
          rows.add(
            _ScenarioCard(
              key: ValueKey('scenario-card-${entry.id}-${entry.revision}'),
              session: session,
              entry: entry,
              featured: !_hasFilters && rows.isEmpty && entry.origin == ScenarioOrigin.builtIn,
              onOpen: () => _open(
                V2ScenarioDetailPage(
                  session: session,
                  scenarioId: entry.id,
                  revision: entry.revision,
                ),
              ),
              onAction: _working
                  ? null
                  : (action) => _scenarioAction(entry, action),
            ),
          );
        }
      case _LibraryTab.adventures:
        for (final head in session.adventures) {
          final title = _adventureTitle(head);
          final search =
              '$title ${head.state.playerName} ${_modeName(head.state.mode)} ${head.parentId == null ? 'primary' : 'alternate branch'}'
                  .toLowerCase();
          if (!search.contains(_query) ||
              !_ratingMatches(head.state.rating) ||
              !_modeMatches([head.state.mode])) {
            continue;
          }
          rows.add(
            _AdventureCard(
              key: ValueKey('adventure-card-${head.id}'),
              head: head,
              title: title,
              onResume: () =>
                  _open(V2ReaderPage(session: session, timelineId: head.id)),
              onScenario: () => _open(
                V2ScenarioDetailPage(
                  session: session,
                  scenarioId: head.state.scenarioId,
                  revision: head.state.scenarioRevision,
                ),
              ),
            ),
          );
        }
      case _LibraryTab.drafts:
        for (final draft in session.savedDrafts) {
          final rawTitle = draft.document['title'] as String;
          final title = rawTitle.trim().isEmpty ? 'Untitled draft' : rawTitle;
          if (!title.toLowerCase().contains(_query)) continue;
          rows.add(_draftCard(draft, title));
        }
    }
    if (rows.isEmpty) rows.add(_empty(hasEntries));
    return rows;
  }

  Widget _draftCard(ScenarioDraft draft, String title) => Card(
    key: ValueKey('draft-card-${draft.draftId}'),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            draft.isPublished
                ? 'Published as revision ${draft.publishedRevision}'
                : draft.baseRevision == 0
                ? 'New scenario draft'
                : 'Editing scenario revision ${draft.baseRevision}',
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: ValueKey('open-draft-${draft.draftId}'),
            onPressed: () => _open(
              V2ScenarioEditorPage(
                session: widget.session,
                draftId: draft.draftId,
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
            label: Text(draft.isPublished ? 'View draft' : 'Continue editing'),
          ),
        ],
      ),
    ),
  );

  Widget _navigation() => Material(
    color: Theme.of(context).colorScheme.surface,
    child: SafeArea(
      top: false,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final tab in _LibraryTab.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: _tab == tab,
                  label: switch (tab) {
                    _LibraryTab.discover => 'Discover',
                    _LibraryTab.adventures => 'Adventures',
                    _LibraryTab.drafts => 'Drafts',
                  },
                  onTap: () => _select(tab),
                  child: ExcludeSemantics(
                    child: InkWell(
                      key: ValueKey('library-nav-${tab.name}'),
                      onTap: () => _select(tab),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 60),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 7,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: MediaQuery.of(context).disableAnimations
                                    ? Duration.zero : const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _tab == tab ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                switch (tab) {
                                  _LibraryTab.discover =>
                                    Icons.explore_outlined,
                                  _LibraryTab.adventures =>
                                    Icons.auto_stories_outlined,
                                  _LibraryTab.drafts =>
                                    Icons.edit_note_outlined,
                                },
                                size: 20,
                                color: _tab == tab
                                    ? Theme.of(context).colorScheme.onPrimaryContainer
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                switch (tab) {
                                  _LibraryTab.discover => 'Discover',
                                  _LibraryTab.adventures => 'Adventures',
                                  _LibraryTab.drafts => 'Drafts',
                                },
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      fontWeight: _tab == tab
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.session,
    builder: (context, _) {
      final rows = _rows();
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.asset(
                  'assets/branding/app_icon.png',
                  width: 28,
                  height: 28,
                  cacheWidth: 112,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.auto_stories_outlined, size: 24),
                ),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'StoryYou',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            if (widget.session.backups != null)
              IconButton(
                key: const Key('library-backups'),
                tooltip: 'Adventure backups',
                onPressed: () =>
                    _open(V2AdventureBackupPage(session: widget.session)),
                icon: const Icon(Icons.backup_outlined),
              ),
            IconButton(
              tooltip: 'Refresh library',
              onPressed: widget.session.loading ? null : _refresh,
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              key: const Key('library-settings'),
              tooltip: 'Settings',
              onPressed: () => _open(V2SettingsPage(session: widget.session)),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        bottomNavigationBar: _navigation(),
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              key: const Key('library-scroll'),
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: rows.length + 1,
              itemBuilder: (context, index) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: SizedBox(
                    width: double.infinity,
                    child: index == 0
                        ? _header()
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: rows[index - 1],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _ScenarioCard extends StatefulWidget {
  const _ScenarioCard({
    super.key,
    required this.session,
    required this.entry,
    required this.featured,
    required this.onOpen,
    required this.onAction,
  });
  final StoryYouSession session;
  final ScenarioSummary entry;
  final bool featured;
  final VoidCallback onOpen;
  final ValueChanged<_ScenarioMenuAction>? onAction;

  @override
  State<_ScenarioCard> createState() => _ScenarioCardState();
}

class _ScenarioCardState extends State<_ScenarioCard> {
  late final Future<List<ScenarioAsset>> _assets =
      widget.entry.coverArt?.startsWith(ScenarioArtwork.assetPrefix) ?? false
      ? widget.session.catalog.assetsForScenario(
          widget.entry.id,
          widget.entry.revision,
        )
      : Future.value(const []);

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            child: InkWell(
              onTap: widget.onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: widget.featured ? 208 : 144,
                    child: Stack(fit: StackFit.expand, children: [
                      FutureBuilder<List<ScenarioAsset>>(
                        future: _assets,
                        builder: (_, snapshot) => ScenarioArtworkImage(
                          reference: entry.coverArt, scenarioId: entry.id,
                          assets: snapshot.data ?? const [],
                        ),
                      ),
                      const DecoratedBox(decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0x99100E19)],
                          stops: [0.45, 1],
                        ),
                      )),
                      if (widget.featured)
                        const Positioned(left: 12, top: 12,
                          child: StoryYouPill('Featured world', icon: Icons.auto_awesome)),
                      Positioned(left: 14, bottom: 12, right: 14,
                        child: Text(
                          entry.genre.isEmpty ? 'Your next adventure' : entry.genre,
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                        )),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          StoryYouPill(entry.rating == AudienceRating.mature
                              ? 'Mature · 18+' : 'General audience'),
                          if (entry.rpgConfigured) const StoryYouPill('RPG', icon: Icons.shield_outlined),
                          for (final mode in entry.allowedModes)
                            StoryYouPill(_modeName(mode)),
                        ]),
                        if (entry.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            entry.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: widget.onOpen,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Explore'),
                ),
                PopupMenuButton<_ScenarioMenuAction>(
                  key: ValueKey('scenario-options-${entry.id}'),
                  tooltip: 'Scenario options for ${entry.title}',
                  enabled: widget.onAction != null,
                  onSelected: widget.onAction,
                  itemBuilder: (_) => [
                    if (entry.origin != ScenarioOrigin.builtIn &&
                        !entry.id.startsWith('legacy:'))
                      const PopupMenuItem(
                        value: _ScenarioMenuAction.edit,
                        child: Text('Edit scenario'),
                      ),
                    const PopupMenuItem(
                      value: _ScenarioMenuAction.copy,
                      child: Text('Make an editable copy'),
                    ),
                    const PopupMenuItem(
                      value: _ScenarioMenuAction.export,
                      child: Text('Export scenario'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdventureCard extends StatelessWidget {
  const _AdventureCard({
    super.key,
    required this.head,
    required this.title,
    required this.onResume,
    required this.onScenario,
  });
  final TimelineHead head;
  final String title;
  final VoidCallback onResume, onScenario;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 48, height: 48,
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.auto_stories_outlined,
                  color: Theme.of(context).colorScheme.onPrimaryContainer)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 5),
                Text('${head.state.playerName} · ${_modeName(head.state.mode)}'),
              ])),
            ]),
            const SizedBox(height: 12),
            const SizedBox(height: 4),
            Text(
              head.parentId == null
                  ? 'Primary timeline'
                  : 'Alternate timeline · branched at turn ${head.forkRevision}',
            ),
            const SizedBox(height: 4),
            StoryYouPill(
              head.revision == 0
                  ? 'Ready for an opening scene'
                  : 'Saved at turn ${head.revision}',
              icon: Icons.bookmark_outline,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: ValueKey('resume-adventure-${head.id}'),
                  onPressed: onResume,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Resume'),
                ),
                TextButton(
                  onPressed: onScenario,
                  child: const Text('Scenario revision'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
