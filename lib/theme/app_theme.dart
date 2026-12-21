import 'package:flutter/material.dart';
import 'package:my_portfolio/theme/app_colors.dart';

/// Shared layout breakpoints following adaptive window-width constraints.
abstract final class AppBreakpoints {
  static const double compact = 768.0;
  static const double expanded = 1024.0;
  static const double contentMaxWidth = 1160.0;
}

AppColors appColor(BuildContext context) {
  return Theme.of(context).extension<AppColors>() ?? AppColors.editorial;
}

/// Tabular monospace text style for dates, section indices, and tech metadata.
TextStyle monoStyle(
  BuildContext context, {
  double fontSize = 12,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double letterSpacing = 0.3,
  double height = 1.4,
}) {
  final colors = appColor(context);
  return TextStyle(
    fontFamily: 'JetBrains Mono',
    fontFamilyFallback: const ['SF Mono', 'Menlo', 'Consolas', 'monospace'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? colors.mutedText,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

ThemeData getAppTheme(BuildContext context) {
  const c = AppColors.editorial;

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme.light(
      primary: c.accent,
      onPrimary: Colors.white,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.accent,
      secondary: c.primaryText,
      onSecondary: Colors.white,
      surface: c.surface,
      onSurface: c.primaryText,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.background,
      surfaceContainer: c.surfaceMuted,
      outline: c.border,
      outlineVariant: c.border,
      error: c.error,
      onError: Colors.white,
    ),
    dividerTheme: DividerThemeData(
      color: c.border,
      thickness: 1,
      space: 1,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.primaryText,
        borderRadius: BorderRadius.circular(4),
      ),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
      waitDuration: const Duration(milliseconds: 300),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accentSoft,
      selectionHandleColor: c.accent,
    ),
    fontFamily: 'Manrope',
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 56,
        fontWeight: FontWeight.w800,
        color: c.primaryText,
        letterSpacing: -1.8,
        height: 1.06,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: c.primaryText,
        letterSpacing: -1.0,
        height: 1.15,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: c.primaryText,
        letterSpacing: -0.7,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: c.primaryText,
        letterSpacing: -0.3,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: c.primaryText,
        letterSpacing: -0.15,
        height: 1.4,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: c.secondaryText,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: c.secondaryText,
        height: 1.6,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: c.mutedText,
        height: 1.5,
      ),
    ),
    extensions: const [c],
  );
}
