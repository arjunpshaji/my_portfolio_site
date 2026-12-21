import 'package:flutter/material.dart';

/// Semantic color tokens for the Obsidian Gallery editorial brutalist system.
/// Supports seamless animated interpolation between Dark (Obsidian) and Light
/// (Warm Bone) polarity modes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color background; // Primary page canvas
  final Color surface; // Elevated slab / media mat
  final Color bone; // Primary display ink & Experience polarity-flip surface
  final Color boneInk; // Ink rendered on top of `bone`
  final Color mutedText; // Technical metadata gray
  final Color border; // 1px hairline on canvas
  final Color borderStrong; // Stronger hover hairline on canvas
  final Color borderOnBone; // 1px hairline inside Experience section
  final Color accent; // #D9381E Cinema vermilion
  final Color error;

  const AppColors({
    required this.background,
    required this.surface,
    required this.bone,
    required this.boneInk,
    required this.mutedText,
    required this.border,
    required this.borderStrong,
    required this.borderOnBone,
    required this.accent,
    required this.error,
  });

  /// Dark mode: Deep obsidian canvas with warm bone ink & Experience flip.
  static const AppColors obsidian = AppColors(
    background: Color(0xFF0E0E0E),
    surface: Color(0xFF151514),
    bone: Color(0xFFEDEAE3),
    boneInk: Color(0xFF0E0E0E),
    mutedText: Color(0xFF8A8A85),
    border: Color(0x24EDEAE3), // ~14% warm bone hairline
    borderStrong: Color(0x66EDEAE3), // ~40% warm bone hover
    borderOnBone: Color(0x290E0E0E), // ~16% obsidian hairline
    accent: Color(0xFFD9381E), // Cinema vermilion
    error: Color(0xFFFF4D3A),
  );

  /// Light mode: Inverted Warm Bone canvas with obsidian ink & dark Experience flip.
  static const AppColors boneLight = AppColors(
    background: Color(0xFFEDEAE3),
    surface: Color(0xFFF6F4EF),
    bone: Color(0xFF0E0E0E),
    boneInk: Color(0xFFEDEAE3),
    mutedText: Color(0xFF5F5E59),
    border: Color(0x290E0E0E), // ~16% obsidian hairline
    borderStrong: Color(0x730E0E0E), // ~45% obsidian hover
    borderOnBone: Color(0x26EDEAE3), // ~15% warm bone hairline
    accent: Color(0xFFC8321A), // Slightly deeper vermilion for light-mode contrast
    error: Color(0xFFBA1A1A),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? bone,
    Color? boneInk,
    Color? mutedText,
    Color? border,
    Color? borderStrong,
    Color? borderOnBone,
    Color? accent,
    Color? error,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      bone: bone ?? this.bone,
      boneInk: boneInk ?? this.boneInk,
      mutedText: mutedText ?? this.mutedText,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderOnBone: borderOnBone ?? this.borderOnBone,
      accent: accent ?? this.accent,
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
      bone: Color.lerp(bone, other.bone, t) ?? bone,
      boneInk: Color.lerp(boneInk, other.boneInk, t) ?? boneInk,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      border: Color.lerp(border, other.border, t) ?? border,
      borderStrong:
          Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      borderOnBone:
          Color.lerp(borderOnBone, other.borderOnBone, t) ?? borderOnBone,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      error: Color.lerp(error, other.error, t) ?? error,
    );
  }
}
