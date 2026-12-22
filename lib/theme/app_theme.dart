import 'package:flutter/material.dart';
import 'package:my_portfolio/theme/app_colors.dart';
import 'package:my_portfolio/theme/haptic_theme.dart';

/// Shared adaptive layout breakpoints.
abstract final class AppBreakpoints {
  static const double compact = 768.0;
  static const double expanded = 1024.0;
  static const double contentMaxWidth = 1440.0;
  static const double gutter = 24.0;
  static const double navHeight = 64.0;
}

/// Formal spacing rhythm tokens across sections and architectural frames.
abstract final class AppSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double sectionCompact = 64.0;
  static const double sectionDesktop = 108.0;
}

/// Architectural radii tokens (strict 0px editorial brutalist geometry).
abstract final class AppRadii {
  static const BorderRadius sharp = BorderRadius.zero;
}

/// Manages active dark (Obsidian) / light (Warm Bone) polarity mode.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode;

  ThemeController({ThemeMode initialMode = ThemeMode.dark}) : _mode = initialMode;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void toggle() {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}

AppColors appColor(BuildContext context) {
  return Theme.of(context).extension<AppColors>() ?? AppColors.obsidian;
}

/// Voice 1 — Monumental ultra-condensed display typography (Sofia Sans Extra Condensed).
TextStyle displayStyle(
  BuildContext context, {
  double fontSize = 56,
  Color? color,
  double height = 0.88,
  double letterSpacing = -0.3,
  double weightValue = 900,
}) {
  final colors = appColor(context);
  return TextStyle(
    fontFamily: 'SofiaSansExtraCondensed',
    fontFamilyFallback: const ['Manrope', 'sans-serif'],
    fontSize: fontSize,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation('wght', weightValue)],
    color: color ?? colors.bone,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Voice 2 — Calm, legible editorial body prose (Manrope).
TextStyle bodyStyle(
  BuildContext context, {
  double fontSize = 14.5,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double height = 1.62,
  double letterSpacing = -0.05,
}) {
  final colors = appColor(context);
  return TextStyle(
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['-apple-system', 'BlinkMacSystemFont', 'sans-serif'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? colors.bodyText,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Voice 3 — Technical monospace metadata, indices, nav, and CTAs (Martian Mono).
TextStyle monoStyle(
  BuildContext context, {
  double fontSize = 11,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double letterSpacing = 0.5,
  double height = 1.45,
}) {
  final colors = appColor(context);
  return TextStyle(
    fontFamily: 'MartianMono',
    fontFamilyFallback: const ['SF Mono', 'Menlo', 'Consolas', 'monospace'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontVariations: [
      FontVariation('wght', fontWeight == FontWeight.w500 ? 500 : 400),
    ],
    color: color ?? colors.mutedText,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

ThemeData _buildTheme(AppColors c, Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.bone,
      onPrimary: c.boneInk,
      secondary: c.accent,
      onSecondary: c.bone,
      surface: c.surface,
      onSurface: c.bone,
      outline: c.border,
      outlineVariant: c.border,
      error: c.error,
      onError: c.bone,
    ),
    dividerTheme: DividerThemeData(
      color: c.border,
      thickness: 1,
      space: 1,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.bone,
        borderRadius: AppRadii.sharp,
      ),
      textStyle: TextStyle(
        fontFamily: 'MartianMono',
        fontSize: 10.5,
        color: c.boneInk,
      ),
      waitDuration: const Duration(milliseconds: 250),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: 0.28),
      selectionHandleColor: c.bone,
    ),
    fontFamily: 'Manrope',
    extensions: [c, HapticTheme.standard],
  );
}

ThemeData getAppTheme(BuildContext context) =>
    _buildTheme(AppColors.obsidian, Brightness.dark);

ThemeData getLightTheme() =>
    _buildTheme(AppColors.boneLight, Brightness.light);

ThemeData getDarkTheme() =>
    _buildTheme(AppColors.obsidian, Brightness.dark);
