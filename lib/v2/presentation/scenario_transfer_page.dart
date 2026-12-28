import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/scenario_definition.dart';
import '../domain/scenario_package.dart';
import '../domain/scenario_validation.dart';
import '../infrastructure/legacy_scenario_importer.dart';
import 'artwork_image.dart';
import 'material_compat.dart';
import 'scenario_file_access.dart';
import 'storyloom_session.dart';

enum _ImportKind { package, legacy }

class V2ScenarioTransferPage extends StatefulWidget {
  const V2ScenarioTransferPage({
    super.key,
    required this.session,
    this.exportScenario,
    this.files,
  });

  final StoryloomSession session;
  final ScenarioDefinition? exportScenario;
  final ScenarioFileAccess? files;

  @override
  State<V2ScenarioTransferPage> createState() => _ScenarioTransferState();
}

class _ScenarioTransferState extends State<V2ScenarioTransferPage> {
  final _legacyId = TextEditingController();
  final _copyId = TextEditingController();
  _ImportKind _kind = _ImportKind.package;
  ScenarioPackage? _preview;
  String? _encodedExport;
  String? _fileName;
  String? _error;
  String? _notice;
  List<ScenarioIssue> _issues = [];
  bool _busy = false;
  bool _copy = false;
  bool _requiresCopy = false;
  bool _identical = false;
  bool _imported = false;
  int _latest = 0;

  ScenarioFileAccess get _files =>
      widget.files ?? const NativeScenarioFileAccess();
  bool get _exporting => widget.exportScenario != null;

  @override
  void initState() {
    super.initState();
    if (_exporting) {
      _prepareExport();
    }
  }

  @override
  void dispose() {
    _legacyId.dispose();
    _copyId.dispose();
    super.dispose();
  }

  void _failed(Object failure) {
    if (!mounted) {
      return;
    }
    setState(() {
      _error = safeUiError(failure);
      _notice = null;
      _issues = failure is ScenarioValidationException ? failure.issues : [];
    });
  }

  Future<void> _prepareExport() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final selected = widget.exportScenario!;
      final encoded = await widget.session.transfers.export(
        selected.id,
        revision: selected.revision,
      );
      final package = widget.session.transfers.preview(encoded);
      if (!mounted) {
        return;
      }
      setState(() {
        _encodedExport = encoded;
        _preview = package;
        _error = null;
        _issues = [];
      });
    } catch (failure) {
      _failed(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  String _exportName(ScenarioDefinition scenario) {
    final slug = scenario.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final name = slug.isEmpty
        ? 'scenario'
        : slug.substring(0, slug.length > 64 ? 64 : slug.length);
    return '$name-r${scenario.revision}.storyloom.json';
  }

  Future<void> _saveExport() async {
    if (_busy || _encodedExport == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      final saved = await _files.saveScenario(
        fileName: _exportName(_preview!.scenario),
        bytes: Uint8List.fromList(utf8.encode(_encodedExport!)),
      );
      if (mounted) {
        setState(() {
          _notice = saved ? 'Scenario file saved.' : 'Export cancelled.';
          _error = null;
        });
      }
    } catch (failure) {
      _failed(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _copyExport() async {
    if (_busy || _encodedExport == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      await Clipboard.setData(ClipboardData(text: _encodedExport!));
      if (mounted) {
        setState(() {
          _notice = 'Scenario JSON copied.';
          _error = null;
        });
      }
    } catch (failure) {
      _failed(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<({int latest, bool identical, bool requiresCopy})> _catalogStatus(
    ScenarioPackage package,
  ) async {
    final scenario = package.scenario;
    final revisions = await widget.session.catalog.listScenarioRevisions(
      scenario.id,
    );
    var latest = 0;
    for (final revision in revisions) {
      if (revision > latest) {
        latest = revision;
      }
    }
    var identical = false;
    if (revisions.contains(scenario.revision)) {
      final stored = await widget.session.catalog.getScenario(
        scenario.id,
        revision: scenario.revision,
      );
      final assets = await widget.session.catalog.assetsForScenario(
        scenario.id,
        scenario.revision,
      );
      final existing = ScenarioPackage(scenario: stored, assets: assets);
      identical =
          const ScenarioPackageCodec().encode(existing) ==
          const ScenarioPackageCodec().encode(package);
    }
    return (
      latest: latest,
      identical: identical,
      requiresCopy:
          !identical &&
          (scenario.revision <= latest || scenario.id.startsWith('legacy:')),
    );
  }

  Future<void> _chooseImport() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final selected = await _files.pickScenario();
      if (selected == null || !mounted) {
        return;
      }
      // Only an actual selection replaces a prior preview. Cancelling a new
      // chooser leaves the reviewed package and its catalog token intact.
      setState(() {
        _preview = null;
        _fileName = selected.name;
        _error = null;
        _notice = null;
        _issues = [];
        _imported = false;
        _copy = false;
        _copyId.clear();
      });
      final bytes = await readScenarioFile(
        selected,
        maxBytes: _kind == _ImportKind.legacy
            ? LegacyScenarioImporter.maxBytes
            : ScenarioPackageCodec.maxBytes,
      );
      final ScenarioPackage package;
      if (_kind == _ImportKind.legacy) {
        final text = utf8.decode(bytes, allowMalformed: false);
        final scenario = widget.session.legacyImporter.decode(
          text,
          scenarioId: _legacyId.text.trim(),
        );
        package = ScenarioPackage(scenario: scenario);
      } else {
        package = widget.session.transfers.previewBytes(bytes);
      }
      final status = await _catalogStatus(package);
      if (!mounted) {
        return;
      }
      setState(() {
        _preview = package;
        _latest = status.latest;
        _identical = status.identical;
        _requiresCopy = status.requiresCopy;
      });
    } catch (failure) {
      _failed(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _refreshPreview() async {
    if (_preview == null || _busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final status = await _catalogStatus(_preview!);
      if (mounted) {
        setState(() {
          _latest = status.latest;
          _identical = status.identical;
          _requiresCopy = status.requiresCopy;
          _error = null;
          _notice =
              'Catalog status refreshed. Review the preview before confirming.';
        });
      }
    } catch (failure) {
      _failed(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _confirmImport() async {
    if (_busy || _preview == null || _imported || _requiresCopy && !_copy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final result = await widget.session.transfers.importPackage(
        _preview!,
        expectedLatestRevision: _copy ? 0 : _latest,
        copyToScenarioId: _copy ? _copyId.text.trim() : null,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _imported = true;
        _error = null;
        _notice = result.alreadyStored
            ? 'This exact scenario revision is already in your library.'
            : 'Imported ${result.definition.title}, revision ${result.definition.revision}.';
      });
      await widget.session.refresh();
    } catch (failure) {
      _failed(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _selectKind(Set<_ImportKind> selection) {
    if (_busy) {
      return;
    }
    setState(() {
      _kind = selection.single;
      _preview = null;
      _fileName = null;
      _error = null;
      _notice = null;
      _issues = [];
      _imported = false;
      _copy = false;
      _copyId.clear();
      if (_kind == _ImportKind.legacy && _legacyId.text.isEmpty) {
        _legacyId.text = widget.session.newId('scenario');
      }
    });
  }

  Widget _summary(ScenarioPackage package) {
    final scenario = package.scenario;
    final source = scenario.source;
    final description = source['description'];
    return Card(
      key: const ValueKey('scenario-preview'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScenarioArtworkImage(
            reference: source['cover_art'] is String
                ? source['cover_art'] as String
                : null,
            assets: package.assets,
            height: 170,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scenario.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Revision ${scenario.revision} · ${scenario.rating == AudienceRating.mature ? 'Mature' : 'General'}',
                ),
                if (description is String && description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    description,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  '${scenario.actors.length} characters · ${scenario.locations.length} places · ${package.assets.length} attached images',
                ),
                const SizedBox(height: 8),
                SelectableText(
                  scenario.id,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _status() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            _error!,
            key: const ValueKey('transfer-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      if (_notice != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(_notice!, key: const ValueKey('transfer-notice')),
        ),
      for (final issue in _issues)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('${issue.path}: ${issue.message}'),
        ),
    ],
  );

  List<Widget> _exportBody() => [
    const Text(
      'Save the exact revision you reviewed. The file includes the complete authored story, character secrets, future branches and attached artwork.',
    ),
    const SizedBox(height: 20),
    if (_preview != null) _summary(_preview!),
    const SizedBox(height: 20),
    FilledButton.icon(
      key: const ValueKey('save-scenario-file'),
      onPressed: !_busy && _encodedExport != null ? _saveExport : null,
      icon: const Icon(Icons.save_alt),
      label: const Text('Save scenario file'),
    ),
    const SizedBox(height: 10),
    OutlinedButton.icon(
      key: const ValueKey('copy-scenario-json'),
      onPressed: !_busy && _encodedExport != null ? _copyExport : null,
      icon: const Icon(Icons.copy),
      label: const Text('Copy JSON'),
    ),
    if (_encodedExport == null && !_busy)
      TextButton(onPressed: _prepareExport, child: const Text('Retry export')),
  ];

  List<Widget> _importBody() => [
    const Text(
      'Choose a scenario file, review its preview, then confirm the import.',
    ),
    const SizedBox(height: 16),
    SegmentedButton<_ImportKind>(
      segments: const [
        ButtonSegment(
          value: _ImportKind.package,
          label: Text('Scenario package'),
        ),
        ButtonSegment(value: _ImportKind.legacy, label: Text('Legacy JSON')),
      ],
      selected: {_kind},
      onSelectionChanged: _busy ? null : _selectKind,
    ),
    const SizedBox(height: 12),
    Text(
      _kind == _ImportKind.package
          ? 'Portable .json packages include their images. Maximum file size: 16 MiB.'
          : 'Choose one standalone legacy scenario, up to 2 MiB. It becomes a custom scenario with the identity below. Legacy artwork must already use portable references.',
    ),
    if (_kind == _ImportKind.legacy) ...[
      const SizedBox(height: 16),
      TextField(
        key: const ValueKey('legacy-scenario-id'),
        controller: _legacyId,
        enabled: !_busy && _preview == null,
        decoration: const InputDecoration(labelText: 'New scenario ID'),
        autocorrect: false,
        enableSuggestions: false,
      ),
    ],
    const SizedBox(height: 16),
    FilledButton.tonalIcon(
      key: const ValueKey('choose-scenario-file'),
      onPressed: _busy ? null : _chooseImport,
      icon: const Icon(Icons.file_open_outlined),
      label: Text(_preview == null ? 'Choose file' : 'Choose another file'),
    ),
    if (_fileName != null)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(_fileName!, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
    if (_preview != null) ...[
      _summary(_preview!),
      const SizedBox(height: 16),
      if (_identical)
        const Text('This exact revision already exists in your library.'),
      if (_requiresCopy)
        const Text(
          'This identity or revision cannot be replaced. Create a separate scenario to keep this file as a new copy.',
        ),
      if (!_identical && !_requiresCopy && _latest > 0)
        Text(
          'Your library currently has revision $_latest. Confirming adds the reviewed revision.',
        ),
      CheckboxListTile(
        key: const ValueKey('import-as-copy'),
        contentPadding: EdgeInsets.zero,
        title: const Text('Create a separate scenario'),
        subtitle: const Text('Use a new identity and start at revision 1.'),
        value: _copy,
        onChanged: _busy || _imported
            ? null
            : (value) => setState(() {
                _copy = value!;
                if (_copy && _copyId.text.isEmpty) {
                  _copyId.text = widget.session.newId('scenario');
                }
              }),
      ),
      if (_copy) ...[
        TextField(
          key: const ValueKey('copy-scenario-id'),
          controller: _copyId,
          enabled: !_busy && !_imported,
          decoration: const InputDecoration(labelText: 'New scenario ID'),
          autocorrect: false,
          enableSuggestions: false,
        ),
        const SizedBox(height: 16),
      ],
      FilledButton.icon(
        key: const ValueKey('confirm-scenario-import'),
        onPressed: !_busy && !_imported && (!_requiresCopy || _copy)
            ? _confirmImport
            : null,
        icon: const Icon(Icons.download_done),
        label: Text(_copy ? 'Confirm import as copy' : 'Confirm import'),
      ),
      if (!_imported)
        TextButton(
          onPressed: _busy ? null : _refreshPreview,
          child: const Text('Refresh catalog status'),
        ),
    ],
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_exporting ? 'Export scenario' : 'Import scenario'),
    ),
    body: Column(
      children: [
        if (_busy) const LinearProgressIndicator(),
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey('scenario-transfer-scroll'),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _status(),
                ...(_exporting ? _exportBody() : _importBody()),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
