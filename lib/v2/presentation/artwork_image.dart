import '../domain/scenario_assets.dart';
import 'material_compat.dart';
import 'reader_scene_artwork.dart';

/// Only bundled assets or explicitly supplied bytes can be rendered. No file
/// path, URL, or imported data URI is passed to an image provider.
class ScenarioArtworkImage extends StatelessWidget {
  const ScenarioArtworkImage({
    super.key,
    this.reference,
    this.scenarioId,
    this.assets = const [],
    this.height,
    this.fit = BoxFit.cover,
  });

  final String? reference;
  final String? scenarioId;
  final Iterable<ScenarioAsset> assets;
  final double? height;
  final BoxFit fit;

  Widget _fallback(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: height, width: double.infinity,
      decoration: BoxDecoration(gradient: LinearGradient(
        colors: [colors.primaryContainer, colors.surfaceContainerHighest],
        begin: Alignment.topLeft, end: Alignment.bottomRight,
      )),
      alignment: Alignment.center,
      child: Padding(padding: const EdgeInsets.all(24),
        child: Icon(Icons.auto_stories_outlined, size: 42, color: colors.onPrimaryContainer)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fallback = _referenceImage(context);
    final id = scenarioId;
    return id == null
        ? fallback
        : BuiltInCoverOverride(
            scenarioId: id, fallback: fallback, height: height, fit: fit,
          );
  }

  Widget _referenceImage(BuildContext context) {
    final ref = reference;
    if (ref == null || ref.isEmpty) return _fallback(context);
    final bundled = ScenarioArtwork.resolveBundled(ref);
    if (bundled != null) {
      return Image.asset(
        bundled,
        height: height,
        width: double.infinity,
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => _fallback(context),
      );
    }
    if (ref.startsWith(ScenarioArtwork.assetPrefix)) {
      final id = ref.substring(ScenarioArtwork.assetPrefix.length);
      final selected = assets.where((asset) => asset.id == id);
      if (selected.length == 1) {
        return Image.memory(
          selected.single.bytes,
          height: height,
          width: double.infinity,
          fit: fit,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => _fallback(context),
        );
      }
    }
    return _fallback(context);
  }
}
