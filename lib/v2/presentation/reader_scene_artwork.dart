import 'dart:async';

import 'package:flutter/services.dart';

import 'built_in_story_art.dart';
import 'material_compat.dart';

/// Bundled art is optional. Resolve the actual installed asset manifest once;
/// a missing pack cannot turn into a broken image or change story history.
abstract final class StoryArtBundle {
  static Future<Set<String>>? _available;
  static Set<String>? _resolved;
  static Future<Set<String>> get available => _available ??= _load();

  /// A resolved manifest is immediately usable on later screens. In particular,
  /// rebuilding a FutureBuilder must not briefly erase an already loaded cover
  /// or scene while it waits for a completed Future's listener.
  static Set<String>? get resolved => _resolved;

  static Future<Set<String>> _load() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return _resolved = Set<String>.unmodifiable(manifest.listAssets());
    } catch (_) {
      return _resolved = const <String>{};
    }
  }
}

/// A stationary, theme-scrimmed image behind the entire scroll viewport.
/// The builder receives true only when a registered background is available.
class ReaderSceneBackdrop extends StatelessWidget {
  const ReaderSceneBackdrop({
    super.key, required this.scenarioId, required this.locationId,
    required this.enabled, required this.builder,
  });
  final String? scenarioId;
  final String? locationId;
  final bool enabled;
  final Widget Function(BuildContext context, bool hasBackground) builder;

  @override
  Widget build(BuildContext context) {
    if (!enabled || scenarioId == null || !BuiltInStoryArt.supports(scenarioId!)) {
      return builder(context, false);
    }
    return FutureBuilder<Set<String>>(
      initialData: StoryArtBundle.resolved,
      future: StoryArtBundle.available,
      builder: (context, snapshot) {
        final path = BuiltInStoryArt.background(
          scenarioId!, locationId, snapshot.data ?? const <String>{});
        final colors = Theme.of(context).colorScheme;
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(child: IgnorePointer(
              child: AnimatedSwitcher(
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero : const Duration(milliseconds: 220),
                child: path == null
                    ? ColoredBox(key: const ValueKey('reader-plain-backdrop'), color: colors.surface)
                    : Stack(
                        key: ValueKey(path),
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(color: colors.surface),
                          Image.asset(path, key: const ValueKey('reader-fixed-background'),
                            fit: BoxFit.cover, cacheWidth: 1080,
                            excludeFromSemantics: true,
                            errorBuilder: (_, _, _) => ColoredBox(color: colors.surface)),
                          ColoredBox(color: colors.surface.withValues(alpha: 0.38)),
                        ],
                      ),
              ),
            )),
            builder(context, path != null),
          ],
        );
      },
    );
  }
}

/// Resolve only a verified, bundled portrait. No model-provided asset paths.
class ReaderSpeakerPortrait extends StatelessWidget {
  const ReaderSpeakerPortrait({super.key, required this.scenarioId, required this.actorId});
  final String scenarioId;
  final String actorId;

  @override
  Widget build(BuildContext context) {
    if (!BuiltInStoryArt.supports(scenarioId)) return const SizedBox.shrink();
    return FutureBuilder<Set<String>>(
      initialData: StoryArtBundle.resolved,
      future: StoryArtBundle.available,
      builder: (context, snapshot) {
        final path = BuiltInStoryArt.publicPortrait(
          scenarioId, actorId, snapshot.data ?? const <String>{});
        if (path == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 48, height: 64,
              child: Image.asset(path, key: ValueKey('reader-speaker-$actorId'),
                fit: BoxFit.cover, alignment: Alignment.topCenter,
                cacheHeight: 192, excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink()),
            ),
          ),
        );
      },
    );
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
      initialData: StoryArtBundle.resolved,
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

        Widget frame({required bool compact}) => ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: colors.surfaceContainerHighest),
              if (background != null)
                Image.asset(
                  background, key: ValueKey(background),
                  fit: BoxFit.cover, cacheWidth: 768,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              if (portrait != null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Image.asset(
                    portrait, key: ValueKey(portrait),
                    height: double.infinity, fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter, cacheHeight: 768,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: compact ? 4 : 8),
                  color: colors.surface.withValues(alpha: 0.88),
                  child: Text(
                    portrait != null && speakerName != null
                        ? '$speakerName • $locationName' : locationName,
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurface),
                  ),
                ),
              ),
              if (compact)
                Positioned(top: 6, right: 6, child: DecoratedBox(
                  decoration: BoxDecoration(color: colors.surface.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(8)),
                  child: Padding(padding: const EdgeInsets.all(5),
                    child: Icon(Icons.open_in_full, size: 16, color: colors.onSurface)),
                )),
            ],
          ),
        );

        // Default artwork is a low-height preview: at most 24% of the screen
        // and never more than 164 logical pixels. Readers can enlarge it
        // explicitly without changing the saved scene or contacting a provider.
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: LayoutBuilder(builder: (context, constraints) {
            final cap = (MediaQuery.sizeOf(context).height * 0.24).clamp(0.0, 164.0);
            final height = (constraints.maxWidth * 9 / 16).clamp(0.0, cap).toDouble();
            return SizedBox(
              key: const ValueKey('reader-scene-preview'),
              width: double.infinity, height: height,
              child: Tooltip(
                message: 'Expand scene artwork',
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const ValueKey('reader-expand-art'),
                    onTap: () => unawaited(showDialog<void>(
                      context: context,
                      builder: (dialogContext) => Dialog(
                        key: const ValueKey('reader-scene-dialog'),
                        insetPadding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: 680,
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: Stack(children: [
                              Positioned.fill(child: frame(compact: false)),
                              Positioned(right: 4, top: 4, child: Material(
                                color: colors.surface.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(24),
                                child: IconButton(
                                  tooltip: 'Close artwork',
                                  iconSize: 20,
                                  onPressed: () => Navigator.of(dialogContext).pop(),
                                  icon: const Icon(Icons.close),
                                ),
                              )),
                            ]),
                          ),
                        ),
                      ),
                    )),
                    child: frame(compact: true),
                  ),
                ),
              ),
            );
          }),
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
      initialData: StoryArtBundle.resolved,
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
