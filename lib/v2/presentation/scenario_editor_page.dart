import 'dart:convert';

import '../application/scenario_catalog.dart';
import '../domain/scenario_assets.dart';
import '../domain/scenario_definition.dart';
import '../domain/scenario_draft.dart';
import '../domain/scenario_package.dart';
import '../domain/scenario_validation.dart';
import 'artwork_image.dart';
import 'material_compat.dart';
import 'scenario_file_access.dart';
import 'storyloom_session.dart';

class V2ScenarioEditorPage extends StatefulWidget {
  const V2ScenarioEditorPage({
    super.key,
    required this.session,
    required this.draftId,
    this.files,
  });

  final StoryloomSession session;
  final String draftId;
  final ScenarioFileAccess? files;

  @override
  State<V2ScenarioEditorPage> createState() => _ScenarioEditorState();
}

class _ScenarioEditorState extends State<V2ScenarioEditorPage> {
  static const _sourceTextFields = {
    'description': 'Description',
    'premise': 'Premise',
    'opening_scene': 'Opening scene',
    'rules': 'Rules',
    'tone': 'Tone',
  };
  final _controllers = {
    for (final field in ['title', ..._sourceTextFields.keys])
      field: TextEditingController(),
  };
  late String _activeDraftId;
  ScenarioDraft? _saved;
  Map<String, Object?> _document = {};
  List<ScenarioAsset> _assets = [];
  List<ScenarioIssue> _issues = [];
  bool _loading = true;
  bool _busy = false;
  bool _dirty = false;
  bool _allowExit = false;
  bool _leaving = false;
  bool _conflict = false;
  String? _error;
  String? _notice;

  ScenarioFileAccess get _files =>
      widget.files ?? const NativeScenarioFileAccess();
  bool get _editable => !_busy && !(_saved?.isPublished ?? true);
  Map<String, Object?> get _source =>
      _document['source'] as Map<String, Object?>;

  @override
  void initState() {
    super.initState();
    _activeDraftId = widget.draftId;
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _bindText() {
    _controllers['title']!.text = _document['title'] as String;
    for (final field in _sourceTextFields.keys) {
      _controllers[field]!.text = _source[field] is String
          ? _source[field] as String
          : '';
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final values = await Future.wait<Object>([
        widget.session.creator.reopen(_activeDraftId),
        widget.session.drafts.assetsForDraft(_activeDraftId),
      ]);
      if (!mounted) {
        return;
      }
      final saved = values[0] as ScenarioDraft;
      setState(() {
        _saved = saved;
        _document = _copyObject(saved.document);
        _assets = List.of(values[1] as List<ScenarioAsset>);
        _dirty = false;
        _conflict = false;
        _issues = [];
        _notice = saved.isPublished
            ? 'Published revision ${saved.publishedRevision}. This draft is read-only.'
            : null;
        _bindText();
      });
    } catch (failure) {
      if (mounted) {
        setState(() => _error = safeUiError(failure));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _change(VoidCallback change) {
    if (!_editable) {
      return;
    }
    setState(() {
      change();
      _dirty = true;
      _issues = [];
      if (!_conflict) {
        _error = null;
      }
      _notice = null;
    });
  }

  ScenarioDraft _snapshot({bool copy = false}) {
    final saved = _saved!;
    final scenarioId = copy
        ? widget.session.newId('scenario')
        : saved.scenarioId;
    return ScenarioDraft(
      draftId: copy ? widget.session.newId('draft') : saved.draftId,
      scenarioId: scenarioId,
      baseRevision: copy ? 0 : saved.baseRevision,
      version: copy ? 0 : saved.version,
      document: {
        ..._document,
        'id': scenarioId,
        'revision': copy ? 1 : saved.baseRevision + 1,
      },
    );
  }

  void _failed(Object failure) {
    if (!mounted) {
      return;
    }
    setState(() {
      _error = safeUiError(failure);
      _notice = null;
      _conflict =
          failure is DraftVersionConflict ||
          failure is ScenarioRevisionConflict ||
          failure is ScenarioContentConflict;
      if (failure is ScenarioValidationException) {
        _issues = failure.issues;
      }
    });
  }

  Future<bool> _save({bool copy = false}) async {
    if (!_editable) {
      return false;
    }
    if (!_dirty && !copy) {
      return true;
    }
    setState(() => _busy = true);
    try {
      final pending = _snapshot(copy: copy);
      final saved = await widget.session.creator.save(
        pending,
        expectedVersion: pending.version,
        assets: List.of(_assets),
      );
      if (!mounted) {
        return false;
      }
      setState(() {
        _saved = saved;
        _activeDraftId = saved.draftId;
        _document = _copyObject(saved.document);
        _dirty = false;
        _conflict = false;
        _error = null;
        _notice = copy
            ? 'Saved as a new scenario draft.'
            : 'Draft saved. You can continue editing later.';
      });
      await widget.session.refresh();
      return true;
    } catch (failure) {
      _failed(failure);
      return false;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  bool _validate() {
    if (!_editable) {
      return false;
    }
    try {
      final report = widget.session.creator.validateDraft(
        _snapshot(),
        assets: _assets,
      );
      setState(() {
        _issues = report.issues;
        _error = null;
        _notice = report.isValid
            ? 'Validation passed. This draft is ready to publish.'
            : 'Review the fields below before publishing. You can still save this draft.';
      });
      return report.isValid;
    } catch (failure) {
      _failed(failure);
      return false;
    }
  }

  Future<void> _publish() async {
    if (!_validate() || !await _save() || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      final publication = await widget.session.creator.publish(
        _saved!.draftId,
        expectedVersion: _saved!.version,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _saved = _saved!.markPublished(publication.definition.revision);
        _dirty = false;
        _error = null;
        _issues = [];
        _conflict = false;
        _notice =
            'Published revision ${publication.definition.revision}. Existing adventures keep their original revision.';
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

  Future<void> _requestExit() async {
    if (_busy || _leaving) {
      return;
    }
    _leaving = true;
    var leave = !_dirty;
    if (_dirty) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Leave without saving?'),
          content: const Text('Your latest changes are still in this editor.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'keep'),
              child: const Text('Keep editing'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'discard'),
              child: const Text('Discard changes'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, 'save'),
              child: const Text('Save and leave'),
            ),
          ],
        ),
      );
      if (!mounted) {
        return;
      }
      leave = choice == 'discard' || (choice == 'save' && await _save());
    }
    _leaving = false;
    if (!mounted || !leave) {
      return;
    }
    setState(() => _allowExit = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  Future<void> _reload() async {
    if (_dirty) {
      final confirmed = await _confirm(
        'Reload the saved draft?',
        'This replaces the unsaved changes currently in this editor.',
        'Reload',
      );
      if (!confirmed || !mounted) {
        return;
      }
    }
    await _load();
  }

  Future<bool> _confirm(String title, String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  List<Map<String, Object?>> _entities(String field) =>
      (_document[field] as List).cast<Map<String, Object?>>();

  Future<void> _editEntity(String field, Map<String, Object?>? existing) async {
    final actor = field == 'actors';
    final initial =
        existing ??
        {
          'id': widget.session.newId(actor ? 'actor' : 'place'),
          'name': '',
          'source': <String, Object?>{},
        };
    final edited = await showDialog<Map<String, Object?>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _EntityEditor(initial: initial, actor: actor),
    );
    if (edited == null || !mounted || !_editable) {
      return;
    }
    _change(() {
      final entities = _entities(field);
      final index = entities.indexWhere(
        (entity) => entity['id'] == edited['id'],
      );
      if (index < 0) {
        entities.add(edited);
      } else {
        entities[index] = edited;
      }
    });
  }

  Future<void> _removeEntity(String field, Map<String, Object?> entity) async {
    final confirmed = await _confirm(
      'Remove this ${field == 'actors' ? 'character' : 'place'}?',
      'Other authored references will stay in the draft so you can repair them before publishing.',
      'Remove',
    );
    if (!confirmed || !mounted) {
      return;
    }
    _change(() {
      final oldImage = (entity['source'] as Map)['image'];
      _entities(field).removeWhere((row) => row['id'] == entity['id']);
      _removeUnusedImage(oldImage);
    });
  }

  void _reorder(String field, int index, int direction) {
    _change(() {
      final entities = _entities(field);
      final item = entities.removeAt(index);
      entities.insert(index + direction, item);
    });
  }

  Future<void> _editSource() async {
    final edited = await showDialog<Map<String, Object?>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _JsonObjectEditor(
        title: 'Structured scenario source',
        initial: _source,
        explanation: 'Edit experience settings, worldSimulation, narrativeArcs, rpg and social policies here. Retained lore, forks and other source fields are included.',
      ),
    );
    if (edited != null && mounted) {
      _change(() {
        _document['source'] = edited;
        _bindText();
      });
    }
  }

  Iterable<Map<String, Object?>> _artworkOwners() sync* {
    yield _source;
    for (final field in ['actors', 'locations']) {
      for (final entity in _entities(field)) {
        yield entity['source'] as Map<String, Object?>;
      }
    }
    for (final field in ['npcs', 'locations']) {
      final rows = _source[field];
      if (rows is List) {
        for (final row in rows) {
          if (row is Map<String, Object?>) {
            yield row;
          }
        }
      }
    }
  }

  bool _imageUsed(
    String reference, {
    Map<String, Object?>? exceptOwner,
    String? exceptField,
  }) {
    for (final owner in _artworkOwners()) {
      final fields = identical(owner, _source)
          ? ['cover_art', 'background_art']
          : ['image'];
      for (final field in fields) {
        if (identical(owner, exceptOwner) && field == exceptField) {
          continue;
        }
        if (owner[field] == reference) {
          return true;
        }
      }
    }
    return false;
  }

  void _removeUnusedImage(Object? reference) {
    if (reference is String &&
        reference.startsWith(ScenarioArtwork.assetPrefix) &&
        !_imageUsed(reference)) {
      _assets.removeWhere(
        (asset) => '${ScenarioArtwork.assetPrefix}${asset.id}' == reference,
      );
    }
  }

  Future<void> _attachImage(Map<String, Object?> owner, String field) async {
    if (!_editable) {
      return;
    }
    setState(() => _busy = true);
    try {
      final selected = await _files.pickArtwork();
      if (selected == null) {
        return;
      }
      final bytes = await readScenarioFile(
        selected,
        maxBytes: ScenarioAsset.maxBytes,
      );
      final String mimeType;
      if (bytes.length >= 8 &&
          bytes[0] == 137 &&
          bytes[1] == 80 &&
          bytes[2] == 78 &&
          bytes[3] == 71) {
        mimeType = 'image/png';
      } else if (bytes.length >= 2 && bytes[0] == 255 && bytes[1] == 216) {
        mimeType = 'image/jpeg';
      } else if (bytes.length >= 12 &&
          ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'RIFF' &&
          ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP') {
        mimeType = 'image/webp';
      } else {
        throw const FormatException('Choose a PNG, JPEG, or WebP image.');
      }
      final asset = ScenarioAsset(
        id: widget.session.newId('art'),
        mimeType: mimeType,
        bytes: bytes,
      );
      final previous = owner[field];
      final replacedId =
          previous is String &&
              previous.startsWith(ScenarioArtwork.assetPrefix) &&
              !_imageUsed(previous, exceptOwner: owner, exceptField: field)
          ? previous.substring(ScenarioArtwork.assetPrefix.length)
          : null;
      final next = [
        for (final current in _assets)
          if (current.id != replacedId) current,
        asset,
      ];
      // The previous image may still be referenced elsewhere; check the actual
      // candidate set before mutating the current document or attachments.
      if (next.length > ScenarioPackage.maxAssets ||
          next.fold<int>(0, (size, value) => size + value.bytes.length) >
              ScenarioPackage.maxAssetBytes) {
        throw const FormatException(
          'This draft has reached its artwork limit.',
        );
      }
      if (!mounted) {
        return;
      }
      setState(() {
        owner[field] = '${ScenarioArtwork.assetPrefix}${asset.id}';
        _assets = next;
        _removeUnusedImage(previous);
        _dirty = true;
        _issues = [];
        _error = null;
        _notice = 'Image attached to this draft.';
      });
    } catch (failure) {
      _failed(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _removeImage(Map<String, Object?> owner, String field) {
    _change(() {
      final previous = owner.remove(field);
      _removeUnusedImage(previous);
    });
  }

  Future<void> _removeAttachment(ScenarioAsset asset) async {
    final confirmed = await _confirm(
      'Remove this attached image?',
      'Its artwork references will be cleared throughout this draft.',
      'Remove image',
    );
    if (!confirmed || !mounted) {
      return;
    }
    _change(() {
      final reference = '${ScenarioArtwork.assetPrefix}${asset.id}';
      for (final owner in _artworkOwners()) {
        for (final field
            in identical(owner, _source)
                ? ['cover_art', 'background_art']
                : ['image']) {
          if (owner[field] == reference) {
            owner.remove(field);
          }
        }
      }
      _assets.removeWhere((value) => value.id == asset.id);
    });
  }

  String? _fieldError(String path) {
    for (final issue in _issues) {
      if (issue.path == path) {
        return issue.message;
      }
    }
    return null;
  }

  Widget _scroll(String key, List<Widget> children) => SingleChildScrollView(
    key: ValueKey(key),
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _story() => _scroll('editor-story-scroll', [
    Text('Shape the story', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 8),
    const Text(
      'Save whenever you like. Validation is required when you publish.',
    ),
    const SizedBox(height: 20),
    TextField(
      key: const ValueKey('editor-title'),
      controller: _controllers['title'],
      enabled: _editable,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: 'Title',
        errorText: _fieldError(r'$.title'),
      ),
      onChanged: (value) => _change(() => _document['title'] = value),
    ),
    for (final entry in _sourceTextFields.entries) ...[
      const SizedBox(height: 18),
      TextField(
        key: ValueKey('editor-${entry.key}'),
        controller: _controllers[entry.key],
        enabled: _editable,
        minLines: entry.key == 'tone' ? 1 : 2,
        maxLines: entry.key == 'tone' ? 2 : 6,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: entry.value,
          alignLabelWithHint: true,
          errorText: _fieldError(r'$.source.' + entry.key),
        ),
        onChanged: (value) => _change(() => _source[entry.key] = value),
      ),
    ],
    const SizedBox(height: 24),
    DropdownButtonFormField<AudienceRating>(
      key: ValueKey('editor-rating-${_document['rating']}'),
      initialValue: AudienceRating.values.byName(_document['rating'] as String),
      decoration: const InputDecoration(labelText: 'Audience rating'),
      items: const [
        DropdownMenuItem(value: AudienceRating.general, child: Text('General')),
        DropdownMenuItem(value: AudienceRating.mature, child: Text('Mature')),
      ],
      onChanged: _editable
          ? (value) => _change(() => _document['rating'] = value!.name)
          : null,
    ),
    const SizedBox(height: 12),
    SwitchListTile(
      key: const ValueKey('editor-rpg'),
      contentPadding: EdgeInsets.zero,
      title: const Text('Authored RPG rules'),
      subtitle: const Text(
        'Configure resources, checks, recipes and equipment in Advanced.',
      ),
      value: _document['rpgEnabled'] as bool,
      onChanged: _editable
          ? (value) => _change(() => _document['rpgEnabled'] = value)
          : null,
    ),
  ]);

  Widget _entityList(String field) {
    final actor = field == 'actors';
    final entities = _entities(field);
    return _scroll('editor-$field-scroll', [
      Text(
        actor ? 'Characters' : 'Places',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      const Text(
        'Names and order can change while the same identities keep authored references intact.',
      ),
      const SizedBox(height: 16),
      FilledButton.tonalIcon(
        key: ValueKey('add-$field'),
        onPressed: _editable ? () => _editEntity(field, null) : null,
        icon: const Icon(Icons.add),
        label: Text(actor ? 'Add character' : 'Add place'),
      ),
      if (entities.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('Nothing here yet.'),
        ),
      for (var index = 0; index < entities.length; index++) ...[
        const SizedBox(height: 12),
        Card(
          key: ValueKey('entity-${entities[index]['id']}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  (entities[index]['name'] as String).trim().isEmpty
                      ? 'Untitled ${actor ? 'character' : 'place'}'
                      : entities[index]['name'] as String,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  entities[index]['id'] as String,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if ((entities[index]['source'] as Map)['image'] is String) ...[
                  const SizedBox(height: 12),
                  ScenarioArtworkImage(
                    reference:
                        (entities[index]['source'] as Map)['image'] as String,
                    assets: _assets,
                    height: 120,
                  ),
                ],
                Wrap(
                  spacing: 4,
                  children: [
                    TextButton.icon(
                      key: ValueKey('edit-${entities[index]['id']}'),
                      onPressed: _editable
                          ? () => _editEntity(field, entities[index])
                          : null,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                    IconButton(
                      key: ValueKey('up-${entities[index]['id']}'),
                      tooltip: 'Move up',
                      onPressed: _editable && index > 0
                          ? () => _reorder(field, index, -1)
                          : null,
                      icon: const Icon(Icons.arrow_upward),
                    ),
                    IconButton(
                      key: ValueKey('down-${entities[index]['id']}'),
                      tooltip: 'Move down',
                      onPressed: _editable && index < entities.length - 1
                          ? () => _reorder(field, index, 1)
                          : null,
                      icon: const Icon(Icons.arrow_downward),
                    ),
                    IconButton(
                      key: ValueKey('remove-${entities[index]['id']}'),
                      tooltip: 'Remove ${actor ? 'character' : 'place'}',
                      onPressed: _editable
                          ? () => _removeEntity(field, entities[index])
                          : null,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: _editable
                          ? () => _attachImage(
                              entities[index]['source'] as Map<String, Object?>,
                              'image',
                            )
                          : null,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Choose image'),
                    ),
                    if ((entities[index]['source'] as Map)['image'] != null)
                      TextButton(
                        onPressed: _editable
                            ? () => _removeImage(
                                entities[index]['source']
                                    as Map<String, Object?>,
                                'image',
                              )
                            : null,
                        child: const Text('Remove image'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ]);
  }

  Widget _artwork() => _scroll('editor-artwork-scroll', [
    Text('Scenario artwork', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 8),
    const Text(
      'Choose static PNG, JPEG or WebP images, up to 2 MiB each and 4096 pixels per side.',
    ),
    for (final (field, label) in [
      ('cover_art', 'Cover image'),
      ('background_art', 'Background image'),
    ]) ...[
      const SizedBox(height: 20),
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      ScenarioArtworkImage(
        reference: _source[field] is String ? _source[field] as String : null,
        assets: _assets,
        height: 160,
      ),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            key: ValueKey('choose-$field'),
            onPressed: _editable ? () => _attachImage(_source, field) : null,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose image'),
          ),
          if (_source[field] != null)
            TextButton(
              key: ValueKey('remove-$field'),
              onPressed: _editable ? () => _removeImage(_source, field) : null,
              child: const Text('Remove image'),
            ),
        ],
      ),
    ],
    if (_assets.isNotEmpty) ...[
      const SizedBox(height: 20),
      Text(
        'Attached images (${_assets.length})',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      for (final asset in _assets)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(asset.id, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${asset.width} × ${asset.height} · ${(asset.bytes.length / 1024).ceil()} KiB',
          ),
          trailing: IconButton(
            tooltip: 'Remove attachment',
            onPressed: _editable ? () => _removeAttachment(asset) : null,
            icon: const Icon(Icons.delete_outline),
          ),
        ),
    ],
  ]);

  Widget _advanced() => _scroll('editor-advanced-scroll', [
    Text(
      'Structured authoring',
      style: Theme.of(context).textTheme.headlineSmall,
    ),
    const SizedBox(height: 12),
    const Text(
      'Use the complete source object for experience settings, timed events, routines, narrative arcs, social policies and RPG definitions. Existing lore, raw legacy forks and unedited fields are retained.',
    ),
    const SizedBox(height: 16),
    FilledButton.tonalIcon(
      key: const ValueKey('edit-structured-source'),
      onPressed: _editable ? _editSource : null,
      icon: const Icon(Icons.data_object),
      label: const Text('Edit structured source'),
    ),
    const SizedBox(height: 20),
    const Text(
      'Title, audience rating, the RPG switch and entity order are edited in the other sections. Character and place source objects are available from their Edit buttons.',
    ),
    const SizedBox(height: 20),
    SelectableText(
      'Scenario ID: ${_saved!.scenarioId}\nNext revision: ${_saved!.baseRevision + 1}',
    ),
  ]);

  Widget _status() => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: 180),
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null)
              Text(
                _error!,
                key: const ValueKey('editor-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (_notice != null)
              Text(_notice!, key: const ValueKey('editor-notice')),
            if (_issues.isNotEmpty)
              Column(
                key: const ValueKey('validation-issues'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final issue in _issues)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('${issue.path}: ${issue.message}'),
                    ),
                ],
              ),
            if (_conflict)
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: _busy ? null : _reload,
                    child: const Text('Reload saved draft'),
                  ),
                  TextButton(
                    onPressed: _editable ? () => _save(copy: true) : null,
                    child: const Text('Save as copy'),
                  ),
                ],
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: _allowExit || !_dirty && !_busy,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) {
        _requestExit();
      }
    },
    child: DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _saved?.isPublished == true
                ? 'Published scenario'
                : 'Scenario editor',
          ),
          leading: BackButton(onPressed: _requestExit),
          bottom: _saved == null || _loading
              ? null
              : const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Story'),
                    Tab(text: 'Characters'),
                    Tab(text: 'Places'),
                    Tab(text: 'Artwork'),
                    Tab(text: 'Advanced'),
                  ],
                ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _saved == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error ?? 'Draft could not be opened.'),
                      TextButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  if (_busy) const LinearProgressIndicator(),
                  if (_error != null ||
                      _notice != null ||
                      _issues.isNotEmpty ||
                      _conflict)
                    _status(),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _story(),
                        _entityList('actors'),
                        _entityList('locations'),
                        _artwork(),
                        _advanced(),
                      ],
                    ),
                  ),
                ],
              ),
        bottomNavigationBar: _saved == null || _loading
            ? null
            : SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        key: const ValueKey('save-draft'),
                        onPressed: _editable && _dirty ? () => _save() : null,
                        child: const Text('Save draft'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('validate-draft'),
                        onPressed: _editable ? _validate : null,
                        child: const Text('Validate'),
                      ),
                      FilledButton(
                        key: const ValueKey('publish-draft'),
                        onPressed: _editable ? _publish : null,
                        child: const Text('Publish'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}

Object? _copyJson(Object? value) {
  if (value is Map) {
    return <String, Object?>{
      for (final entry in value.entries)
        entry.key as String: _copyJson(entry.value),
    };
  }
  if (value is List) {
    return <Object?>[for (final item in value) _copyJson(item)];
  }
  return value;
}

Map<String, Object?> _copyObject(Map<String, Object?> value) =>
    _copyJson(value) as Map<String, Object?>;

class _JsonObjectEditor extends StatefulWidget {
  const _JsonObjectEditor({
    required this.title,
    required this.initial,
    required this.explanation,
  });
  final String title;
  final Map<String, Object?> initial;
  final String explanation;

  @override
  State<_JsonObjectEditor> createState() => _JsonObjectEditorState();
}

class _JsonObjectEditorState extends State<_JsonObjectEditor> {
  late final _text = TextEditingController(
    text: const JsonEncoder.withIndent('  ').convert(widget.initial),
  );
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _apply() {
    try {
      final value = parseScenarioJson(_text.text);
      if (value is! Map<String, Object?>) {
        throw const FormatException('Expected a JSON object.');
      }
      ScenarioValidator.checkJson(value);
      Navigator.of(context).pop(value);
    } catch (_) {
      setState(
        () => _error = 'Enter a valid JSON object with unique keys and bounded text. No changes have been applied.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    // Let the explanation and editor scroll together when the keyboard or
    // enlarged text reduces the available height. Actions stay reachable.
    scrollable: true,
    title: Text(widget.title),
    content: SizedBox(
      width: 600,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.explanation),
          const SizedBox(height: 12),
          SizedBox(
            height: 280,
            child: TextField(
              key: const ValueKey('structured-json'),
              controller: _text,
              expands: true,
              minLines: null,
              maxLines: null,
              autocorrect: false,
              enableSuggestions: false,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                labelText: 'Source JSON',
                alignLabelWithHint: true,
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('apply-json'),
        onPressed: _apply,
        child: const Text('Apply JSON'),
      ),
    ],
  );
}

class _EntityEditor extends StatefulWidget {
  const _EntityEditor({required this.initial, required this.actor});
  final Map<String, Object?> initial;
  final bool actor;

  @override
  State<_EntityEditor> createState() => _EntityEditorState();
}

class _EntityEditorState extends State<_EntityEditor> {
  late Map<String, Object?> _source = _copyObject(
    widget.initial['source'] as Map<String, Object?>,
  );
  late final _name = TextEditingController(
    text: widget.initial['name'] as String,
  );
  late final _description = TextEditingController(text: _descriptionText());

  Map<String, Object?> _descriptionOwner() {
    final character = _source['character'];
    if (widget.actor && character is Map<String, Object?>) {
      final public = character['public'];
      if (public is Map<String, Object?> && public.containsKey('description')) {
        return public;
      }
      return character;
    }
    return _source;
  }

  String _descriptionText() {
    final value = _descriptionOwner()['description'] ?? _source['description'];
    return value is String ? value : '';
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _structured() async {
    final edited = await showDialog<Map<String, Object?>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _JsonObjectEditor(
        title: widget.actor ? 'Character source' : 'Place source',
        initial: _source,
        explanation: widget.actor
            ? 'The complete source includes authored age, goals, knowledge, secrets and social traits.'
            : 'Edit this place’s complete authored source.',
      ),
    );
    if (edited != null && mounted) {
      setState(() {
        _source = edited;
        _description.text = _descriptionText();
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.actor ? 'Edit character' : 'Edit place'),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('entity-name'),
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('entity-description'),
              controller: _description,
              minLines: 2,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
              ),
              onChanged: (value) => _descriptionOwner()['description'] = value,
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              key: const ValueKey('entity-structured-source'),
              onPressed: _structured,
              icon: const Icon(Icons.data_object),
              label: const Text('Edit structured source'),
            ),
            SelectableText(
              'Stable ID: ${widget.initial['id']}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('apply-entity'),
        onPressed: () => Navigator.pop(context, <String, Object?>{
          ...widget.initial,
          'name': _name.text,
          'source': _source,
        }),
        child: const Text('Apply changes'),
      ),
    ],
  );
}
