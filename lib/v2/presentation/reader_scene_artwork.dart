import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/dialogue_speakers.dart';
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

/// Compact portraits for characters with actual dialogue in this reply.
/// Historical replies need not share the current checkpoint's location.
/// Missing artwork leaves the highlighted name in the prose.
class ReaderSpeakingCharacters extends StatelessWidget {
  const ReaderSpeakingCharacters({super.key, required this.scenarioId, required this.speakers});
  final String scenarioId;
  final List<DialogueSpeaker> speakers;

  @override
  Widget build(BuildContext context) {
    if (!BuiltInStoryArt.supports(scenarioId) || speakers.isEmpty) {
      return const SizedBox.shrink();
    }
    return FutureBuilder<Set<String>>(
      initialData: StoryArtBundle.resolved,
      future: StoryArtBundle.available,
      builder: (context, snapshot) {
        final available = snapshot.data ?? const <String>{};
        final seen = <String>{};
        final portraits = <(DialogueSpeaker, String)>[];
        for (final speaker in speakers) {
          if (!seen.add(speaker.actorId)) continue;
          final path = BuiltInStoryArt.publicPortrait(scenarioId, speaker.actorId, available);
          if (path != null) portraits.add((speaker, path));
        }
        if (portraits.isEmpty) return const SizedBox.shrink();
        final colors = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (speaker, path) in portraits)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: DecoratedBox(
                      key: ValueKey('reader-speaking-${speaker.actorId}'),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: colors.primary.withValues(alpha: 0.65)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.asset(path, width: 42, height: 52,
                              fit: BoxFit.contain, cacheHeight: 128,
                              excludeFromSemantics: true,
                              errorBuilder: (_, _, _) => const SizedBox.shrink()),
                          ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 120),
                            child: Text(speaker.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: colors.onSurface, fontWeight: FontWeight.bold)),
                          ),
                        ]),
                      ),
                    ),
                  ),
              ],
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
