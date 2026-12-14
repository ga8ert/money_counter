import 'package:flutter/material.dart';

/// Strictly black & white. The only colour in the app comes from expense
/// categories (see AppState.categoryColor).
class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final bg = isDark ? const Color(0xFF0E0E0E) : const Color(0xFFFAFAFA);
    final fg = isDark ? const Color(0xFFF2F2F2) : const Color(0xFF111111);
    final surface = isDark ? const Color(0xFF181818) : Colors.white;
    Color grey(double t) => Color.lerp(surface, fg, t)!;

    final scheme = ColorScheme(
      brightness: b,
      primary: fg,
      onPrimary: bg,
      primaryContainer: grey(0.08),
      onPrimaryContainer: fg,
      secondary: fg,
      onSecondary: bg,
      secondaryContainer: grey(0.08),
      onSecondaryContainer: fg,
      tertiary: fg,
      onTertiary: bg,
      error: fg,
      onError: bg,
      surface: surface,
      onSurface: fg,
      onSurfaceVariant: grey(0.55),
      surfaceContainerLowest: surface,
      surfaceContainerLow: grey(0.03),
      surfaceContainer: grey(0.05),
      surfaceContainerHigh: grey(0.07),
      surfaceContainerHighest: grey(0.09),
      outline: grey(0.2),
      outlineVariant: grey(0.1),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: fg,
      onInverseSurface: bg,
      inversePrimary: bg,
      surfaceTint: Colors.transparent,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    // Selected = filled black (white in dark mode), unselected = hairline.
    Color selectedOr(Set<WidgetState> s, Color on, Color off) =>
        s.contains(WidgetState.selected) ? on : off;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      dividerColor: scheme.outlineVariant,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: scheme.outline,
      ),
      // Drop-down menus: white card, hairline, soft shadow.
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(8),
          shadowColor: WidgetStatePropertyAll(
            Colors.black.withValues(alpha: isDark ? 0.6 : 0.12),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 6),
          ),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: MenuItemButton.styleFrom(
          foregroundColor: fg,
          iconColor: fg,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: const TextStyle(fontSize: 15),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        color: WidgetStateProperty.resolveWith(
          (s) => selectedOr(s, fg, surface),
        ),
        side: WidgetStateBorderSide.resolveWith(
          (s) => BorderSide(color: selectedOr(s, fg, scheme.outline)),
        ),
        labelStyle: TextStyle(
          fontSize: 14,
          color: WidgetStateColor.resolveWith((s) => selectedOr(s, bg, fg)),
        ),
        iconTheme: IconThemeData(size: 16, color: fg),
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => selectedOr(s, fg, Colors.transparent),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => selectedOr(s, bg, fg),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: fg)),
          visualDensity: VisualDensity.compact,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => selectedOr(s, fg, Colors.transparent),
        ),
        checkColor: WidgetStatePropertyAll(bg),
        side: BorderSide(color: scheme.outline, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        visualDensity: VisualDensity.compact,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => selectedOr(s, bg, scheme.outline),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => selectedOr(s, fg, grey(0.06)),
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => selectedOr(s, fg, scheme.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: fg,
          foregroundColor: bg,
          disabledBackgroundColor: grey(0.1),
          disabledForegroundColor: grey(0.4),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          side: BorderSide(color: fg),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: fg),
      ),
      iconTheme: IconThemeData(color: fg),
      textTheme: TextTheme(
        displayMedium: TextStyle(
          fontSize: 44,
          fontWeight: FontWeight.w300,
          letterSpacing: -1.5,
          color: fg,
        ),
        headlineMedium: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w300,
          letterSpacing: -0.8,
          color: fg,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
        bodyMedium: TextStyle(fontSize: 14, color: fg),
        bodySmall: TextStyle(fontSize: 12, color: grey(0.55)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: grey(0.3)),
        suffixStyle: TextStyle(color: grey(0.45)),
      ),
    );
  }
}
