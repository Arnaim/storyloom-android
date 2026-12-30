import 'dart:async';

import '../application/scenario_catalog.dart';
import '../domain/character_profile.dart';
import '../domain/experience_policy.dart';
import '../domain/scenario_assets.dart';
import '../domain/scenario_definition.dart';
import '../domain/story_introduction.dart';
import 'artwork_image.dart';
import 'built_in_story_art.dart';
import 'material_compat.dart';
import 'storyyou_style.dart';
import 'reader_page.dart';
import 'scenario_editor_page.dart';
import 'scenario_transfer_page.dart';
import 'storyyou_session.dart';

enum _ScenarioAction { edit, copy, export }

String _modeLabel(ExperienceMode mode) => switch (mode) {
  ExperienceMode.character => 'Character',
  ExperienceMode.story => 'Story',
  ExperienceMode.livingWorld => 'Living World',
};

String _modeDescription(ExperienceMode mode) => switch (mode) {
  ExperienceMode.character => 'Focus on conversation with a chosen character. The wider world stays quiet.',
  ExperienceMode.story => 'Follow the scene at your pace, with light background activity and optional story opportunities.',
  ExperienceMode.livingWorld => 'Explore a world where characters pursue their own routines and interactions as your actions advance time.',
};

/// A public preview of one immutable revision. It never initializes characters,
/// generates an opening, or renders the raw authoring document.
class V2ScenarioDetailPage extends StatefulWidget {
  const V2ScenarioDetailPage({
    super.key,
    required this.session,
    required this.scenarioId,
    this.revision,
  });

  final StoryYouSession session;
  final String scenarioId;
  final int? revision;

  @override
  State<V2ScenarioDetailPage> createState() => _V2ScenarioDetailPageState();
}

class _V2ScenarioDetailPageState extends State<V2ScenarioDetailPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  ScenarioDefinition? _scenario;
  List<int> _revisions = const [];
  List<ScenarioAsset> _assets = const [];
  ExperienceMode? _mode;
  int? _requestedRevision;
  int _loadEpoch = 0;
  bool _loading = true;
  bool _working = false;
  bool _adultOptIn = false;
  bool _showMatureError = false;
  bool _showAllCast = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _requestedRevision = widget.revision;
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant V2ScenarioDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session ||
        oldWidget.scenarioId != widget.scenarioId ||
        oldWidget.revision != widget.revision) {
      _requestedRevision = widget.revision;
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _loadEpoch++;
    _name.dispose();
    super.dispose();
  }

  Future<void> _load({int? revision}) async {
    if (revision != null) _requestedRevision = revision;
    final epoch = ++_loadEpoch;
    setState(() {
      _loading = true;
      _scenario = null;
      _assets = const [];
      _error = null;
      _adultOptIn = false;
      _showMatureError = false;
      _showAllCast = false;
    });
    try {
      final values = await Future.wait<Object>([
        widget.session.catalog.getScenario(
          widget.scenarioId,
          revision: _requestedRevision,
        ),
        widget.session.catalog.listScenarioRevisions(widget.scenarioId),
      ]);
      final scenario = values[0] as ScenarioDefinition;
      final revisions = (values[1] as List<int>).toSet().toList()
        ..sort((a, b) => b.compareTo(a));
      if (scenario.id != widget.scenarioId ||
          _requestedRevision != null &&
              scenario.revision != _requestedRevision ||
          !revisions.contains(scenario.revision)) {
        throw StateError('The catalog returned a different scenario revision');
      }
      final policy = ExperiencePolicy.fromScenario(scenario);
      final assets = await widget.session.catalog.assetsForScenario(
        scenario.id,
        scenario.revision,
      );
      if (!mounted || epoch != _loadEpoch) return;
      setState(() {
        _scenario = scenario;
        _requestedRevision = scenario.revision;
        _revisions = List.unmodifiable(revisions);
        _assets = List.unmodifiable(assets);
        _mode = policy.allowedModes.contains(_mode)
            ? _mode
            : policy.allowedModes.contains(ExperienceMode.story)
            ? ExperienceMode.story
            : ExperienceMode.values.firstWhere(policy.allowedModes.contains);
      });
    } catch (failure) {
      if (mounted && epoch == _loadEpoch) {
        setState(() => _error = safeUiError(failure));
      }
    } finally {
      if (mounted && epoch == _loadEpoch) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _start() async {
    final scenario = _scenario;
    final mode = _mode;
    if (_working || _loading || scenario == null || mode == null) return;
    final validName = _form.currentState?.validate() ?? false;
    final matureAccepted =
        scenario.rating != AudienceRating.mature || _adultOptIn;
    setState(() {
      _showMatureError = !matureAccepted;
      _error = null;
    });
    if (!validName || !matureAccepted) return;
    setState(() => _working = true);
    try {
      final head = await widget.session.createAdventure(
        scenario,
        mode: mode,
        playerName: _name.text,
        adultOptIn: _adultOptIn,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(
          builder: (_) =>
              V2ReaderPage(session: widget.session, timelineId: head.id),
        ),
      );
    } catch (failure) {
      if (mounted) setState(() => _error = safeUiError(failure));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  bool _builtIn(ScenarioDefinition scenario) =>
      scenario.id.startsWith('legacy:') ||
      widget.session.catalogEntries.any(
        (entry) =>
            entry.id == scenario.id && entry.origin == ScenarioOrigin.builtIn,
      );

  Future<void> _authoring(
    _ScenarioAction action,
    ScenarioDefinition scenario,
  ) async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      if (action == _ScenarioAction.export) {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => V2ScenarioTransferPage(
              session: widget.session,
              exportScenario: scenario,
            ),
          ),
        );
      } else {
        final draft = action == _ScenarioAction.edit && !_builtIn(scenario)
            ? await widget.session.creator.edit(
                draftId: widget.session.newId('draft'),
                scenarioId: scenario.id,
                revision: scenario.revision,
              )
            : await widget.session.creator.copy(
                draftId: widget.session.newId('draft'),
                scenarioId: scenario.id,
                revision: scenario.revision,
                newScenarioId: widget.session.newId('scenario'),
              );
        await widget.session.refresh();
        if (!mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => V2ScenarioEditorPage(
              session: widget.session,
              draftId: draft.draftId,
            ),
          ),
        );
      }
      if (mounted) await widget.session.refresh();
    } catch (failure) {
      if (mounted) setState(() => _error = safeUiError(failure));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Widget _errorCard(String message, {required bool retryLoad}) => Semantics(
    liveRegion: true,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (retryLoad) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('scenario-retry'),
                onPressed: () => _load(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _publicCast(ScenarioDefinition scenario) {
    final profiles = scenarioCharacters(scenario);
    if (profiles.isEmpty) return const Text('No cast has been introduced.');
    if (storyIntroduction(scenario.id, scenario.revision) != null) {
      return _castGallery(scenario, profiles);
    }
    return Card(
      child: ExpansionTile(
        key: const Key('scenario-public-cast'),
        title: Text('Public cast (${profiles.length})'),
        subtitle: const Text('Character introductions'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final profile in profiles)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                StoryYouAvatar(scenarioId: scenario.id, actorId: profile.id, size: 48),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: Theme.of(context).textTheme.titleMedium),
                    if (profile.publicProfession.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(profile.publicProfession),
                    ],
                    if (profile.publicDescription.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(profile.publicDescription),
                    ],
                  ],
                )),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _castGallery(ScenarioDefinition scenario, List<CharacterProfile> profiles) {
    final theme = Theme.of(context);
    final expected = BuiltInStoryArt.expectedAssets(scenario.id);
    final illustrated = profiles.where((profile) =>
      BuiltInStoryArt.publicPortrait(scenario.id, profile.id, expected) != null).toList();
    final ordered = [...illustrated, ...profiles.where((profile) => !illustrated.contains(profile))];
    final visible = _showAllCast ? ordered : ordered.take(9);
    return Column(
      key: const Key('scenario-public-cast'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StoryYouSectionHeader(title: 'Meet the cast',
          subtitle: '${profiles.length} characters · tap to meet them',
          icon: Icons.people_outline),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth >= 500 ? 5 : 3;
          final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
          return Wrap(spacing: 8, runSpacing: 8, children: [
            for (final profile in visible)
              SizedBox(width: width, child: InkWell(
                key: ValueKey('cast-card-${profile.id}'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => showModalBottomSheet<void>(context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Center(child: StoryYouAvatar(scenarioId: scenario.id,
                        actorId: profile.id, size: 144)),
                      const SizedBox(height: 12),
                      Text(profile.name, style: theme.textTheme.headlineSmall),
                      if (profile.publicProfession.isNotEmpty) Text(profile.publicProfession),
                      const SizedBox(height: 8),
                      Text(profile.publicDescription),
                    ]),
                  ))),
                child: Card(margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias,
                  child: Padding(padding: const EdgeInsets.all(6), child: Column(children: [
                    StoryYouAvatar(scenarioId: scenario.id, actorId: profile.id,
                      size: (width - 12).clamp(44.0, 124.0).toDouble()),
                    const SizedBox(height: 6),
                    Text(profile.name, textAlign: TextAlign.center,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium),
                  ]))),
              )),
          ]);
        }),
        if (profiles.length > 9)
          TextButton.icon(
            key: const ValueKey('cast-show-all'),
            onPressed: () => setState(() => _showAllCast = !_showAllCast),
            icon: Icon(_showAllCast ? Icons.expand_less : Icons.expand_more),
            label: Text(_showAllCast ? 'Show fewer' : 'Show all ${profiles.length} characters'),
          ),
      ],
    );
  }

  Widget _content(ScenarioDefinition scenario) {
    final theme = Theme.of(context);
    final summary = ScenarioSummary.fromDefinition(
      scenario,
      _builtIn(scenario) ? ScenarioOrigin.builtIn : ScenarioOrigin.authored,
    );
    final policy = ExperiencePolicy.fromScenario(scenario);
    final intro = storyIntroduction(scenario.id, scenario.revision);
    final rawSynopsis = scenario.source['description'];
    final synopsis = intro?.premise ?? (rawSynopsis is String && rawSynopsis.trim().isNotEmpty
        ? rawSynopsis
        : 'No public synopsis has been provided.');
    final mature = scenario.rating == AudienceRating.mature;
    return ListView(
      key: const Key('scenario-detail-scroll'),
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(
                      height: intro == null ? 230 :
                          (MediaQuery.sizeOf(context).width * 1.12).clamp(260.0, 440.0).toDouble(),
                      child: Stack(fit: StackFit.expand, children: [
                        ColoredBox(color: theme.colorScheme.surfaceContainerHighest),
                        ScenarioArtworkImage(reference: summary.coverArt, scenarioId: summary.id,
                          assets: _assets, fit: intro == null ? BoxFit.cover : BoxFit.contain),
                        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xAA100E19)], stops: [0.4, 1],
                        ))),
                        Positioned(left: 14, bottom: 14, right: 14, child: Text(
                          '${summary.actorCount} characters · ${summary.locationCount} locations',
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        )),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(
                      scenario.title,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        label: Text(
                          mature ? 'Mature · 18+' : 'General audience',
                        ),
                      ),
                      if (summary.genre.isNotEmpty)
                        Chip(label: Text(summary.genre)),
                      if (summary.rpgConfigured)
                        const Chip(label: Text('RPG mechanics')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (intro != null) ...[
                    const StoryYouSectionHeader(title: 'Plot', icon: Icons.auto_stories_outlined),
                    const SizedBox(height: 8),
                  ],
                  Text(synopsis),
                  const SizedBox(height: 24),
                  if (intro != null) ...[
                    _publicCast(scenario),
                    const SizedBox(height: 24),
                    const StoryYouSectionHeader(title: 'Starting scenario', icon: Icons.explore_outlined),
                    const SizedBox(height: 8),
                    Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(intro.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(intro.prologue),
                      ],
                    ))),
                    const SizedBox(height: 24),
                  ],
                  DropdownButtonFormField<int>(
                    key: ValueKey('scenario-revision-${scenario.revision}'),
                    initialValue: scenario.revision,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Scenario revision',
                      helperText: 'Your adventure keeps this revision.',
                      helperMaxLines: 3,
                    ),
                    items: [
                      for (final revision in _revisions)
                        DropdownMenuItem(
                          value: revision,
                          child: Text(
                            'Revision $revision${revision == _revisions.first ? ' · Latest' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _working || _revisions.length < 2
                        ? null
                        : (revision) {
                            if (revision != null &&
                                revision != scenario.revision) {
                              unawaited(_load(revision: revision));
                            }
                          },
                  ),
                  const SizedBox(height: 24),
                  const StoryYouSectionHeader(title: 'Choose your experience',
                    subtitle: 'Decide how independently the world evolves.',
                    icon: Icons.explore_outlined),
                  const SizedBox(height: 8),
                  RadioGroup<ExperienceMode>(
                    groupValue: _mode,
                    onChanged: (mode) {
                      if (!_working && mode != null) {
                        setState(() => _mode = mode);
                      }
                    },
                    child: Column(
                      children: [
                        for (final mode in ExperienceMode.values)
                          if (policy.allowedModes.contains(mode))
                            Padding(padding: const EdgeInsets.only(bottom: 10), child: Card(
                              child: RadioListTile<ExperienceMode>(
                                key: ValueKey('scenario-mode-${mode.name}'),
                                value: mode, enabled: !_working, selected: _mode == mode,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                title: Text(_modeLabel(mode), style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(_modeDescription(mode)),
                                secondary: Icon(switch (mode) {
                                  ExperienceMode.character => Icons.chat_bubble_outline,
                                  ExperienceMode.story => Icons.auto_stories_outlined,
                                  ExperienceMode.livingWorld => Icons.public,
                                }),
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('scenario-player-name'),
                    controller: _name,
                    enabled: !_working,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Your name in this adventure',
                      hintText: 'Player name',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a name for this adventure.'
                        : value.trim().length > 80
                        ? 'Use a name of at most 80 characters.'
                        : null,
                  ),
                  if (mature) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Mature is an adult audience rating. Characters keep their stated ages; this rating does not make every character an adult.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    CheckboxListTile(
                      key: const Key('scenario-mature-opt-in'),
                      value: _adultOptIn,
                      onChanged: _working
                          ? null
                          : (value) => setState(() {
                              _adultOptIn = value ?? false;
                              if (_adultOptIn) _showMatureError = false;
                            }),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'I am 18 or older and want to view mature content.',
                      ),
                    ),
                    if (_showMatureError)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Confirm the adult audience choice before starting.',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'Generation uses the AI provider you choose in Settings and remains subject to that provider’s content rules.',
                  ),
                  const SizedBox(height: 20),
                  if (_error != null) _errorCard(_error!, retryLoad: false),
                  FilledButton.icon(
                    key: const Key('scenario-start-adventure'),
                    onPressed: _working ? null : _start,
                    icon: _working
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add),
                    label: Text(
                      _working ? 'Opening adventure…' : 'Start a new adventure',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Existing adventures stay in your library. You choose when to generate the opening scene.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  if (intro == null) _publicCast(scenario),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scenario = _scenario;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          scenario?.title ?? 'Scenario',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (scenario != null)
            PopupMenuButton<_ScenarioAction>(
              key: const Key('scenario-authoring-actions'),
              tooltip: 'Scenario authoring options',
              enabled: !_working,
              onSelected: (action) => _authoring(action, scenario),
              itemBuilder: (_) => [
                if (!_builtIn(scenario))
                  const PopupMenuItem(
                    value: _ScenarioAction.edit,
                    child: Text('Edit this revision'),
                  ),
                const PopupMenuItem(
                  value: _ScenarioAction.copy,
                  child: Text('Make an editable copy'),
                ),
                const PopupMenuItem(
                  value: _ScenarioAction.export,
                  child: Text('Export this revision'),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      semanticsLabel: 'Loading scenario',
                    ),
                    SizedBox(height: 16),
                    Text('Loading scenario…'),
                  ],
                ),
              )
            : scenario == null
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _errorCard(
                    _error ?? 'This scenario could not be loaded.',
                    retryLoad: true,
                  ),
                ],
              )
            : _content(scenario),
      ),
    );
  }
}
