import '../domain/scenario_assets.dart';
import '../domain/scenario_draft.dart';
import '../domain/scenario_package.dart';
import '../domain/scenario_validation.dart';
import 'scenario_catalog.dart';

/// Creator operations use the draft store and immutable catalog directly.
/// They never create a timeline, call a model, or consult provider settings.
final class ScenarioCreator {
  const ScenarioCreator({
    required this.catalog,
    required this.drafts,
    this.validator = const ScenarioValidator(),
  });

  final ScenarioCatalog catalog;
  final ScenarioDraftStore drafts;
  final ScenarioValidator validator;

  /// Persist even an incomplete first draft so work can be resumed later.
  Future<ScenarioDraft> create({
    required String draftId,
    required String scenarioId,
    String title = '',
  }) => drafts.saveDraft(
    ScenarioDraft.create(
      draftId: draftId,
      scenarioId: scenarioId,
      title: title,
    ),
    expectedVersion: 0,
    assets: const [],
  );

  /// Selecting an older revision is permitted; publication still compares
  /// its base with the latest stored revision and rejects a stale edit.
  Future<ScenarioDraft> edit({
    required String draftId,
    required String scenarioId,
    int? revision,
  }) async {
    final definition = await catalog.getScenario(
      scenarioId,
      revision: revision,
    );
    final draft = ScenarioDraft.editing(draftId: draftId, scenario: definition);
    final assets = await catalog.assetsForScenario(
      definition.id,
      definition.revision,
    );
    return drafts.saveDraft(draft, expectedVersion: 0, assets: assets);
  }

  Future<ScenarioDraft> copy({
    required String draftId,
    required String scenarioId,
    required String newScenarioId,
    int? revision,
  }) async {
    final definition = await catalog.getScenario(
      scenarioId,
      revision: revision,
    );
    final draft = ScenarioDraft.copying(
      draftId: draftId,
      newScenarioId: newScenarioId,
      scenario: definition,
    );
    final assets = await catalog.assetsForScenario(
      definition.id,
      definition.revision,
    );
    return drafts.saveDraft(draft, expectedVersion: 0, assets: assets);
  }

  Future<ScenarioDraft> reopen(String draftId) => drafts.getDraft(draftId);

  /// Null attachments preserve the stored set; an explicit empty list removes
  /// it. The version token is forwarded unchanged to the store's atomic CAS.
  Future<ScenarioDraft> save(
    ScenarioDraft draft, {
    required int expectedVersion,
    List<ScenarioAsset>? assets,
  }) =>
      drafts.saveDraft(draft, expectedVersion: expectedVersion, assets: assets);

  /// Pure inspection also works for an unsaved draft and its selected assets.
  /// Attachment issues use a fixed message rather than echoing document data.
  ScenarioValidationReport validateDraft(
    ScenarioDraft draft, {
    Iterable<ScenarioAsset> assets = const [],
  }) {
    final report = validator.inspect(draft.document);
    if (!report.isValid) return report;
    try {
      ScenarioPackage(scenario: report.definition!, assets: assets);
      return report;
    } on FormatException {
      return ScenarioValidationReport(
        definition: report.definition,
        issues: [
          ...report.issues,
          ScenarioIssue(
            path: r'$.assets',
            code: 'attachments',
            message: 'Attachments must exactly match the scenario artwork references and limits.',
          ),
        ],
      );
    }
  }

  /// This report is a preview. Publication validates the stored version and
  /// attachment set again inside the store's transaction.
  Future<ScenarioValidationReport> validate(String draftId) async {
    final draft = await drafts.getDraft(draftId);
    final assets = await drafts.assetsForDraft(draftId);
    return validateDraft(draft, assets: assets);
  }

  Future<ScenarioPublication> publish(
    String draftId, {
    required int expectedVersion,
  }) => drafts.publishDraft(draftId, expectedVersion: expectedVersion);
}

/// In-memory transfer boundary. Preview decodes only; import is the explicit
/// catalog mutation. File selection and destination choice belong to the UI.
final class ScenarioTransferService {
  const ScenarioTransferService({
    required this.catalog,
    this.codec = const ScenarioPackageCodec(),
  });

  final ScenarioCatalog catalog;
  final ScenarioPackageCodec codec;

  ScenarioPackage preview(String encoded) => codec.decode(encoded);
  ScenarioPackage previewBytes(List<int> bytes) => codec.decodeBytes(bytes);

  /// Require an explicit revision so exporting cannot silently select a newer
  /// definition than the one the user reviewed.
  Future<String> export(String scenarioId, {required int revision}) async {
    if (revision < 1) throw const FormatException('Invalid export revision');
    final definition = await catalog.getScenario(
      scenarioId,
      revision: revision,
    );
    if (definition.id != scenarioId || definition.revision != revision) {
      throw StateError('Catalog returned a different scenario revision');
    }
    final assets = await catalog.assetsForScenario(scenarioId, revision);
    return codec.encode(ScenarioPackage(scenario: definition, assets: assets));
  }

  /// Import keeps the package identity and revision unless a new identity is
  /// explicitly selected. A copy starts at revision one and retains all
  /// canonical entity IDs, references, source text and attachment bytes.
  Future<ScenarioPublication> importPackage(
    ScenarioPackage package, {
    required int expectedLatestRevision,
    String? copyToScenarioId,
  }) {
    if (expectedLatestRevision < 0 || expectedLatestRevision > 0x7fffffff) {
      throw const FormatException('Invalid expected catalog revision');
    }
    var selected = package;
    if (copyToScenarioId != null) {
      if (expectedLatestRevision != 0) {
        throw const FormatException(
          'A copied scenario requires a new catalog identity',
        );
      }
      final draft = ScenarioDraft.copying(
        draftId: 'transfer-copy',
        newScenarioId: copyToScenarioId,
        scenario: package.scenario,
      );
      selected = ScenarioPackage(
        scenario: const ScenarioValidator().requireValid(draft.document),
        assets: package.assets,
      );
    }
    return catalog.publishScenario(
      definition: selected.scenario,
      expectedLatestRevision: expectedLatestRevision,
      origin: ScenarioOrigin.imported,
      assets: selected.assets,
    );
  }
}
