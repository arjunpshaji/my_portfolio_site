import 'package:flutter/material.dart';

/// Semantic color tokens for the Obsidian Gallery editorial brutalist system.
/// Supports seamless animated interpolation between Dark (Obsidian) and Light
/// (Warm Bone) polarity modes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color background; // Primary page canvas
  final Color surface; // Elevated slab / card surface
  final Color surfaceRaised; // Hover / subtle nested surface tier
  final Color mediaMat; // Toned gallery plate mat behind project thumbnails
  final Color bone; // Primary display ink & Experience polarity-flip surface
  final Color boneInk; // Ink rendered on top of `bone`
  final Color bodyText; // Readable editorial body prose ink
  final Color mutedText; // Technical metadata gray (WCAG AA tuned)
  final Color border; // 1px hairline on canvas
  final Color borderStrong; // Stronger hover hairline on canvas
  final Color borderOnBone; // 1px hairline inside Experience polarity section
  final Color accent; // Cinema vermilion
  final Color accentSoft; // Subtle vermilion tint for active markers/surfaces
  final Color error;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.mediaMat,
    required this.bone,
    required this.boneInk,
    required this.bodyText,
    required this.mutedText,
    required this.border,
    required this.borderStrong,
    required this.borderOnBone,
    required this.accent,
    required this.accentSoft,
    required this.error,
  });

  /// Dark mode: Deep obsidian canvas with warm bone ink & Experience flip.
  static const AppColors obsidian = AppColors(
    background: Color(0xFF0E0E0E),
    surface: Color(0xFF141413),
    surfaceRaised: Color(0xFF1B1B19),
    mediaMat: Color(0xFF171715),
    bone: Color(0xFFEDEAE3),
    boneInk: Color(0xFF0E0E0E),
    bodyText: Color(0xFFD6D2C9),
    mutedText: Color(0xFF96958F),
    border: Color(0x26EDEAE3), // ~15% warm bone hairline
    borderStrong: Color(0x6BEDEAE3), // ~42% warm bone hover
    borderOnBone: Color(0x2B0E0E0E), // ~17% obsidian hairline
    accent: Color(0xFFD9381E), // Cinema vermilion
    accentSoft: Color(0x1FD9381E),
    error: Color(0xFFFF4D3A),
  );

  /// Light mode: Inverted Warm Bone canvas with obsidian ink & dark Experience flip.
  static const AppColors boneLight = AppColors(
    background: Color(0xFFEDEAE3),
    surface: Color(0xFFE6E2D9),
    surfaceRaised: Color(0xFFDFDBD0),
    mediaMat: Color(0xFFE4E0D6),
    bone: Color(0xFF0E0E0E),
    boneInk: Color(0xFFEDEAE3),
    bodyText: Color(0xFF242320),
    mutedText: Color(0xFF53524D),
    border: Color(0x2B0E0E0E), // ~17% obsidian hairline
    borderStrong: Color(0x780E0E0E), // ~47% obsidian hover
    borderOnBone: Color(0x29EDEAE3), // ~16% warm bone hairline
    accent: Color(0xFFC43018), // Calibrated vermilion for light-mode contrast
    accentSoft: Color(0x1AC43018),
    error: Color(0xFFBA1A1A),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? mediaMat,
    Color? bone,
    Color? boneInk,
    Color? bodyText,
    Color? mutedText,
    Color? border,
    Color? borderStrong,
    Color? borderOnBone,
    Color? accent,
    Color? accentSoft,
    Color? error,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      mediaMat: mediaMat ?? this.mediaMat,
      bone: bone ?? this.bone,
      boneInk: boneInk ?? this.boneInk,
      bodyText: bodyText ?? this.bodyText,
      mutedText: mutedText ?? this.mutedText,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderOnBone: borderOnBone ?? this.borderOnBone,
      accent: accent ?? this.accent,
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
      surfaceRaised:
          Color.lerp(surfaceRaised, other.surfaceRaised, t) ?? surfaceRaised,
      mediaMat: Color.lerp(mediaMat, other.mediaMat, t) ?? mediaMat,
      bone: Color.lerp(bone, other.bone, t) ?? bone,
      boneInk: Color.lerp(boneInk, other.boneInk, t) ?? boneInk,
      bodyText: Color.lerp(bodyText, other.bodyText, t) ?? bodyText,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      border: Color.lerp(border, other.border, t) ?? border,
      borderStrong:
          Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      borderOnBone:
          Color.lerp(borderOnBone, other.borderOnBone, t) ?? borderOnBone,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      error: Color.lerp(error, other.error, t) ?? error,
    );
  }
}
