import '../../ui/theme.dart';
import 'built_in_story_art.dart';
import 'material_compat.dart';
import 'reader_scene_artwork.dart';

/// Presentation-only identity. Keep the legacy application's theme frozen.
abstract final class StoryYouTheme {
  static const midnight = Color(0xFF100E19);
  static const violet = Color(0xFF9475FF);
  static const lavender = Color(0xFFC4B5FD);

  static ThemeData dark() => _build(true);
  static ThemeData light() => _build(false);

  static ThemeData _build(bool dark) {
    final base = dark ? AppTheme.dark() : AppTheme.light();
    final colors = ColorScheme.fromSeed(
      seedColor: violet,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: dark ? lavender : const Color(0xFF6040C5),
      onPrimary: dark ? const Color(0xFF25134F) : Colors.white,
      primaryContainer: dark ? const Color(0xFF38265D) : const Color(0xFFE9E1FF),
      onPrimaryContainer: dark ? const Color(0xFFECE5FF) : const Color(0xFF30205D),
      secondary: dark ? const Color(0xFFD1B7F5) : const Color(0xFF7651B1),
      onSecondary: dark ? const Color(0xFF2F1A50) : Colors.white,
      secondaryContainer: dark ? const Color(0xFF302440) : const Color(0xFFF0E8FF),
      onSecondaryContainer: dark ? const Color(0xFFEADFFF) : const Color(0xFF35234D),
      surface: dark ? midnight : const Color(0xFFF8F6FC),
      surfaceContainerHighest: dark ? const Color(0xFF241E35) : const Color(0xFFF0EBF9),
      onSurface: dark ? const Color(0xFFF5F3FF) : const Color(0xFF211B30),
      onSurfaceVariant: dark ? const Color(0xFFBEB5CF) : const Color(0xFF61586E),
      outline: dark ? const Color(0xFF494158) : const Color(0xFFD0C6E0),
      outlineVariant: dark ? const Color(0xFF302A40) : const Color(0xFFE5DEEE),
      error: dark ? const Color(0xFFFFA8B8) : const Color(0xFFB3204C),
      onError: dark ? const Color(0xFF4F1023) : Colors.white,
    );
    final text = base.textTheme.apply(bodyColor: colors.onSurface, displayColor: colors.onSurface);
    final primaryButton = dark ? const Color(0xFFBBA6FF) : const Color(0xFF6445CB);
    final onButton = dark ? const Color(0xFF231347) : Colors.white;
    final fieldBorder = OutlineInputBorder(borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: colors.outlineVariant));
    return base.copyWith(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 28, letterSpacing: -0.7),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 20, height: 1.25),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodySmall: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        labelSmall: text.labelSmall?.copyWith(color: colors.onSurfaceVariant),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface, foregroundColor: colors.onSurface,
        elevation: 0, scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontFamily: 'HankenGrotesk', color: colors.onSurface,
          fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -0.5),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerHighest, elevation: 0, clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.outlineVariant)),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: primaryButton, foregroundColor: onButton,
        minimumSize: const Size(48, 46), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        foregroundColor: colors.onSurface, side: BorderSide(color: colors.outline),
        minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      )),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        foregroundColor: colors.primary, textStyle: const TextStyle(fontWeight: FontWeight.w600),
      )),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: colors.surfaceContainerHighest,
        border: fieldBorder, enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: colors.primary, width: 1.5)),
        labelStyle: TextStyle(color: colors.onSurfaceVariant),
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: colors.surfaceContainerHighest, selectedColor: colors.primaryContainer,
        labelStyle: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
        secondaryLabelStyle: TextStyle(color: colors.onPrimaryContainer, fontWeight: FontWeight.w600),
        side: BorderSide(color: colors.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface, surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerHighest, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(color: colors.onSurface, fontSize: 22, fontWeight: FontWeight.w700),
      ),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelColor: colors.primary, unselectedLabelColor: colors.onSurfaceVariant,
        indicator: UnderlineTabIndicator(borderSide: BorderSide(color: colors.primary, width: 3)),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        iconColor: colors.primary, textColor: colors.onSurface,
        selectedColor: colors.primary, selectedTileColor: colors.primaryContainer,
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        backgroundColor: colors.inverseSurface,
        contentTextStyle: TextStyle(color: colors.onInverseSurface),
      ),
    );
  }
}

/// Lightweight shared elements: no blur, shaders, network images or new packages.
class StoryYouSectionHeader extends StatelessWidget {
  const StoryYouSectionHeader({super.key, required this.title, required this.icon, this.subtitle});
  final String title;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(header: true, child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: colors.onPrimaryContainer, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: theme.textTheme.bodySmall),
            ],
          ],
        )),
      ],
    ));
  }
}

class StoryYouPill extends StatelessWidget {
  const StoryYouPill(this.label, {super.key, this.icon});
  final String label;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(10)),
      child: Text.rich(TextSpan(children: [
        if (icon != null) WidgetSpan(alignment: PlaceholderAlignment.middle,
          child: Padding(padding: const EdgeInsets.only(right: 5),
            child: Icon(icon, size: 14, color: theme.colorScheme.onPrimaryContainer))),
        TextSpan(text: label),
      ]), style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
    );
  }
}

/// Public cast cards use only the installed, explicitly mapped portrait.
class StoryYouAvatar extends StatelessWidget {
  const StoryYouAvatar({super.key, required this.scenarioId, required this.actorId, this.size = 48});
  final String scenarioId;
  final String actorId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = Icon(Icons.person_outline, color: colors.onPrimaryContainer, size: size * 0.52);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(width: size, height: size, child: ColoredBox(
        color: colors.primaryContainer,
        child: BuiltInStoryArt.supports(scenarioId)
            ? FutureBuilder<Set<String>>(
                initialData: StoryArtBundle.resolved,
                future: StoryArtBundle.available,
                builder: (context, snapshot) {
                  final path = BuiltInStoryArt.publicPortrait(scenarioId, actorId, snapshot.data ?? const {});
                  return path == null ? fallback : Image.asset(path, fit: BoxFit.contain,
                    cacheHeight: 192, excludeFromSemantics: true, errorBuilder: (_, _, _) => fallback);
                },
              )
            : fallback,
      )),
    );
  }
}
