import 'package:flutter/services.dart';

import 'built_in_story_art.dart';
import 'material_compat.dart';

/// Bundled art is optional. Resolve the actual installed asset manifest once;
/// a missing pack cannot turn into a broken image or change story history.
abstract final class StoryArtBundle {
  static Future<Set<String>>? _available;
  static Future<Set<String>> get available => _available ??= _load();

  static Future<Set<String>> _load() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return manifest.listAssets().toSet();
    } catch (_) {
      return const <String>{};
    }
  }
}

class ReaderSceneArtwork extends StatelessWidget {
  const ReaderSceneArtwork({
    super.key,
    required this.scenarioId,
    required this.locationName,
    required this.actorLocations,
    this.speakerId,
    this.speakerName,
  });

  final String scenarioId;
  final String locationName;
  final Map<String, String?> actorLocations;
  final String? speakerId;
  final String? speakerName;

  @override
  Widget build(BuildContext context) {
    if (!BuiltInStoryArt.supports(scenarioId)) {
      return const SizedBox.shrink();
    }
    return FutureBuilder<Set<String>>(
      future: StoryArtBundle.available,
      builder: (context, snapshot) {
        final available = snapshot.data ?? const <String>{};
        if (!BuiltInStoryArt.hasSceneArt(scenarioId, available)) {
          return const SizedBox.shrink();
        }
        final background = BuiltInStoryArt.background(
          scenarioId, actorLocations['player'], available,
        );
        final portrait = BuiltInStoryArt.portrait(
          scenarioId: scenarioId,
          speakerId: speakerId,
          actorLocations: actorLocations,
          available: available,
        );
        // A partially installed pack can have valid artwork for a different
        // location or actor. Avoid a large empty frame at this checkpoint.
        if (background == null && portrait == null) {
          return const SizedBox.shrink();
        }
        final colors = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: colors.surfaceContainerHighest),
                  if (background != null)
                    Image.asset(
                      background,
                      key: ValueKey(background),
                      fit: BoxFit.cover,
                      cacheWidth: 768,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  if (portrait != null)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Image.asset(
                        portrait,
                        key: ValueKey(portrait),
                        height: double.infinity,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        cacheHeight: 768,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8,
                      ),
                      color: colors.surface.withValues(alpha: 0.88),
                      child: Text(
                        portrait != null && speakerName != null
                            ? '$speakerName • $locationName'
                            : locationName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Prefer a verified installed presentation cover, otherwise retain the
/// existing bundled/imported reference (including its own fallback).
class BuiltInCoverOverride extends StatelessWidget {
  const BuiltInCoverOverride({
    super.key,
    required this.scenarioId,
    required this.fallback,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String scenarioId;
  final Widget fallback;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (!BuiltInStoryArt.supports(scenarioId)) return fallback;
    return FutureBuilder<Set<String>>(
      future: StoryArtBundle.available,
      builder: (_, snapshot) {
        final path = BuiltInStoryArt.cover(
          scenarioId, snapshot.data ?? const <String>{},
        );
        if (path == null) return fallback;
        return Image.asset(
          path,
          height: height,
          width: double.infinity,
          fit: fit,
          cacheWidth: 800,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => fallback,
        );
      },
    );
  }
}
