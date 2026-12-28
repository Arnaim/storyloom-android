import 'dart:typed_data';

import '../application/adventure_backup_store.dart';
import '../application/timeline_repository.dart';
import '../domain/adventure_backup.dart';
import '../domain/scenario_definition.dart';
import 'adventure_backup_files.dart';
import 'material_compat.dart';
import 'reader_page.dart';
import 'scenario_file_access.dart';
import 'storyloom_session.dart';

class V2AdventureBackupPage extends StatefulWidget {
  const V2AdventureBackupPage({
    super.key,
    required this.session,
    this.files = const NativeAdventureBackupFiles(),
    this.decodeBackup = decodeAdventureBackup,
    this.encodeBackup = encodeAdventureBackup,
  });

  final StoryloomSession session;
  final AdventureBackupFiles files;
  final Future<AdventureBackup> Function(Uint8List) decodeBackup;
  final Future<Uint8List> Function(AdventureBackup) encodeBackup;

  @override
  State<V2AdventureBackupPage> createState() => _V2AdventureBackupPageState();
}

class _V2AdventureBackupPageState extends State<V2AdventureBackupPage> {
  String? _selectedId;
  AdventureBackup? _preview;
  AdventureRestoreReceipt? _restored;
  bool _busy = false, _adultConsent = false;
  String? _error, _notice;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.session.adventures.firstOrNull?.id;
  }

  Future<void> _perform(
    Future<void> Function() action,
    String invalidMessage,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
    } catch (failure) {
      if (mounted) {
        setState(
          () => _error = failure is FormatException || failure is ArgumentError
              ? invalidMessage
              : safeUiError(failure),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() async {
    final selected = _selectedId;
    final store = widget.session.backups;
    if (selected == null || store == null) return;
    await _perform(
      () async {
        final backup = await store.exportAdventure(selected);
        final bytes = await widget.encodeBackup(backup);
        if (!mounted) return;
        final saved = await widget.files.saveBackup(
          fileName:
              'storyloom-${widget.session.newId('backup')}.storyloom-backup',
          bytes: bytes,
        );
        if (mounted) {
          setState(
            () => _notice = saved
                ? 'Adventure backup saved, including all ${backup.timelines.length} timelines and ${backup.turnCount} saved turns.'
                : 'Save cancelled. No backup was written by this action.',
          );
        }
      },
      'This adventure cannot be exported within the backup limits. Existing saves are preserved.',
    );
  }

  Future<void> _choose() async {
    await _perform(
      () async {
        final file = await widget.files.pickBackup();
        if (!mounted) return;
        if (file == null) {
          setState(() => _notice = 'No file selected. Nothing was restored.');
          return;
        }
        setState(() {
          _preview = null;
          _restored = null;
          _adultConsent = false;
        });
        final bytes = await readScenarioFile(
          file,
          maxBytes: AdventureBackupCodec.maxBytes,
        );
        final preview = await widget.decodeBackup(bytes);
        if (mounted) setState(() => _preview = preview);
      },
      'The selected backup is invalid, unsupported or exceeds the import limits. Nothing was restored.',
    );
  }

  Future<void> _restore() async {
    final preview = _preview;
    final store = widget.session.backups;
    if (preview == null ||
        store == null ||
        (preview.scenario.scenario.rating == AudienceRating.mature &&
            !_adultConsent)) {
      return;
    }
    await _perform(() async {
      final receipt = await store.restore(
        preview,
        newAdventureId: widget.session.newId('restore'),
      );
      await widget.session.refresh();
      if (!mounted) return;
      setState(() {
        _preview = null;
        _restored = receipt;
        _adultConsent = false;
        _selectedId = receipt.selectedTimelineId;
        _notice =
            'Restored ${receipt.timelineCount} timelines as a new adventure. Your existing saves are preserved.';
      });
    }, 'The backup could not be restored safely. Existing saves are preserved.');
  }

  String _saveLabel(TimelineHead head, int index) {
    final summary = widget.session.catalogEntries
        .where(
          (entry) =>
              entry.id == head.state.scenarioId &&
              entry.revision == head.state.scenarioRevision,
        )
        .firstOrNull;
    return '${index + 1}. ${summary?.title ?? 'Saved adventure'} · ${head.state.playerName} · checkpoint ${head.revision}';
  }

  Widget _previewCard(AdventureBackup backup) {
    final selected = backup.timelines.singleWhere(
      (t) => t.id == backup.selectedTimelineId,
    );
    final scenario = backup.scenario.scenario;
    final mature = scenario.rating == AudienceRating.mature;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Review before restoring',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(scenario.title, key: const Key('backupPreviewTitle')),
            Text('Player: ${selected.head.playerName}'),
            Text(
              'Scenario revision ${scenario.revision} · ${selected.head.mode.name}',
            ),
            Text(
              '${backup.timelines.length} timelines · ${backup.turnCount} saved turns',
            ),
            Text(
              'Opens at checkpoint ${selected.headRevision} · ${selected.head.minute} world minutes',
            ),
            const SizedBox(height: 12),
            const Text(
              'Confirmation adds a separate adventure. A conflicting scenario revision or artwork identity stops the restore without overwriting local content.',
            ),
            if (mature)
              CheckboxListTile(
                key: const Key('backupAdultConsent'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'I confirm I am an adult and want to restore this mature-rated adventure.',
                ),
                subtitle: const Text(
                  'Character ages are preserved. Future generation follows the chosen provider’s content rules.',
                ),
                value: _adultConsent,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _adultConsent = value ?? false),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('confirmAdventureRestore'),
              onPressed: _busy || (mature && !_adultConsent) ? null : _restore,
              icon: const Icon(Icons.restore),
              label: const Text('Confirm restore as new adventure'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adventures = widget.session.adventures;
    return Scaffold(
      appBar: AppBar(title: const Text('Adventure backups')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Keep a copy of your adventure',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'A backup includes the scenario, attached artwork, saved story text, world state, memories and every branch of one adventure. Only saved turns are included.',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Backup files are unencrypted and can contain private story text and spoilers. Choose a private destination. API keys, provider settings, usage history and unfinished requests are excluded.',
                ),
                const SizedBox(height: 8),
                const Text(
                  'V2 adventure backups only. Creator drafts and v1 adventures are not included. Maximum file size: 32 MiB.',
                ),
                const SizedBox(height: 24),
                if (adventures.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    key: ValueKey('backupSelection-$_selectedId'),
                    initialValue: adventures.any((h) => h.id == _selectedId)
                        ? _selectedId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Adventure or branch to back up',
                    ),
                    items: adventures
                        .asMap()
                        .entries
                        .map(
                          (entry) => DropdownMenuItem(
                            value: entry.value.id,
                            child: Text(
                              _saveLabel(entry.value, entry.key),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _busy
                        ? null
                        : (id) => setState(() => _selectedId = id),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('exportAdventureBackup'),
                    onPressed:
                        _busy ||
                            _selectedId == null ||
                            widget.session.backups == null
                        ? null
                        : _export,
                    icon: const Icon(Icons.save_alt),
                    label: const Text('Save adventure backup'),
                  ),
                ] else
                  const Text('Start an adventure to create its first backup.'),
                const Divider(height: 40),
                Text(
                  'Restore from a file',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose a file and review it first. Restoring keeps existing adventures and makes no AI request.',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('chooseAdventureBackup'),
                  onPressed: _busy || widget.session.backups == null
                      ? null
                      : _choose,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Choose backup to review'),
                ),
                if (_busy) const LinearProgressIndicator(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        key: const Key('backupError'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                if (_notice != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(_notice!, key: const Key('backupNotice')),
                    ),
                  ),
                if (_preview != null) _previewCard(_preview!),
                if (_restored != null)
                  FilledButton.icon(
                    key: const Key('openRestoredAdventure'),
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => V2ReaderPage(
                                session: widget.session,
                                timelineId: _restored!.selectedTimelineId,
                              ),
                            ),
                          ),
                    icon: const Icon(Icons.auto_stories),
                    label: const Text('Open restored adventure'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
