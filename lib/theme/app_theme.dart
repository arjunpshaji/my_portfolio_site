import 'package:flutter/material.dart';
import 'package:my_portfolio/theme/app_colors.dart';

/// Shared adaptive layout breakpoints.
abstract final class AppBreakpoints {
  static const double compact = 768.0;
  static const double expanded = 1024.0;
  static const double contentMaxWidth = 1440.0;
  static const double gutter = 24.0;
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

/// Ultra-condensed black uppercase display typography (Sofia Sans Extra Condensed).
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

/// Technical monospace typography (Martian Mono) with tabular figures.
TextStyle monoStyle(
  BuildContext context, {
  double fontSize = 11.5,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double letterSpacing = 0.45,
  double height = 1.55,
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
        borderRadius: BorderRadius.zero,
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
      selectionColor: c.accent.withValues(alpha: 0.3),
      selectionHandleColor: c.bone,
    ),
    fontFamily: 'MartianMono',
    extensions: [c],
  );
}

ThemeData getAppTheme(BuildContext context) =>
    _buildTheme(AppColors.obsidian, Brightness.dark);

ThemeData getLightTheme() =>
    _buildTheme(AppColors.boneLight, Brightness.light);

ThemeData getDarkTheme() =>
    _buildTheme(AppColors.obsidian, Brightness.dark);
