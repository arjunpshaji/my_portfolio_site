import 'package:flutter/material.dart';

/// Semantic color tokens for the Swiss Editorial Paper design system.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color primaryText;
  final Color secondaryText;
  final Color mutedText;
  final Color border;
  final Color accent;
  final Color accentHover;
  final Color accentSoft;
  final Color error;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.primaryText,
    required this.secondaryText,
    required this.mutedText,
    required this.border,
    required this.accent,
    required this.accentHover,
    required this.accentSoft,
    required this.error,
  });

  static const AppColors editorial = AppColors(
    background: Color(0xFFF6F4EF), // Warm Alabaster
    surface: Color(0xFFFFFFFF), // Crisp Paper
    surfaceMuted: Color(0xFFECE9E2), // Stone Wash
    primaryText: Color(0xFF161616), // Charcoal Ink
    secondaryText: Color(0xFF4A4A46), // Graphite Body
    mutedText: Color(0xFF70706B), // Warm Ash
    border: Color(0xFFDBD7CE), // Stone Rule
    accent: Color(0xFF1E4D3B), // Botanical Pine
    accentHover: Color(0xFF15382B), // Deep Pine
    accentSoft: Color(0xFFE6EEEA), // Pine Mist
    error: Color(0xFFBA1A1A),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? primaryText,
    Color? secondaryText,
    Color? mutedText,
    Color? border,
    Color? accent,
    Color? accentHover,
    Color? accentSoft,
    Color? error,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      mutedText: mutedText ?? this.mutedText,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      accentSoft: accentSoft ?? this.accentSoft,
      error: error ?? this.error,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceMuted:
          Color.lerp(surfaceMuted, other.surfaceMuted, t) ?? surfaceMuted,
      primaryText: Color.lerp(primaryText, other.primaryText, t) ?? primaryText,
      secondaryText:
          Color.lerp(secondaryText, other.secondaryText, t) ?? secondaryText,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      border: Color.lerp(border, other.border, t) ?? border,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentHover: Color.lerp(accentHover, other.accentHover, t) ?? accentHover,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      error: Color.lerp(error, other.error, t) ?? error,
    );
  }
}
