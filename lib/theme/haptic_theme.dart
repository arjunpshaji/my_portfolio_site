import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Named event-to-haptic intensity map owned by the theme.
/// Call sites name an *event* (`select`, `commit`, `reject`, `success`), never
/// a raw `HapticFeedback.*` verb. A `null` slot is a **declared silence**.
///
/// ## Moment Declaration Catalog
/// | Moment             | Trigger                  | What changes                  | Duration role | Haptic slot      | Reduced-motion fallback          |
/// |--------------------|--------------------------|-------------------------------|---------------|------------------|----------------------------------|
/// | Press              | pointer down             | subtle scale (0.975) + tint   | `press`       | `null` (silence) | instant tint, no transform       |
/// | Nav / Filter tap   | tap on nav/segment tab   | sliding block / slot roll     | `slotRoll`    | `select`         | instant active state, no slide   |
/// | Theme light switch | tap light/dark toggle    | thumb align + 420ms theme lerp| `themeFlip`   | `commit`         | instant polarity flip            |
/// | Blueprint lock     | tap isometric stack      | explode ratio + state label   | `rowReveal`   | `commit`         | instant exploded pose + label    |
/// | Experience toggle  | tap experience row       | cross-fade bullets + rotate   | `rowReveal`   | `select`         | instant expand/collapse          |
/// | Copy email         | tap COPY                 | square + COPIED text swap     | `fast`        | `success`        | instant COPIED confirmation      |
/// | CTA / external     | tap BrutalistButton      | press ack + color invert      | `invert`      | `commit`         | instant color invert             |
/// | Reject / invalid   | (reserved)               | message only (no shame shake) | `short`       | `reject`         | message only                     |
/// | Ambient marquee    | viewport active          | linear scroll + velocity boost| continuous    | `null` (silence) | static left-aligned display text |
/// | Scroll reveal      | enters viewport          | fade + slight y-rise once     | `enterReveal` | `null` (silence) | immediate full-opacity content   |
@immutable
class HapticTheme extends ThemeExtension<HapticTheme> {
  final Future<void> Function()? select;
  final Future<void> Function()? commit;
  final Future<void> Function()? reject;
  final Future<void> Function()? success;

  const HapticTheme({
    this.select,
    this.commit,
    this.reject,
    this.success,
  });

  /// Standard intensity ceiling calibrated per `motion-and-haptics`:
  /// - selection <= selectionClick
  /// - commit <= lightImpact
  /// - reject <= lightImpact (never heavyImpact for failure)
  /// - success <= mediumImpact
  static const HapticTheme standard = HapticTheme(
    select: _selectionClick,
    commit: _lightImpact,
    reject: _lightImpact,
    success: _mediumImpact,
  );

  static Future<void> _selectionClick() => HapticFeedback.selectionClick();
  static Future<void> _lightImpact() => HapticFeedback.lightImpact();
  static Future<void> _mediumImpact() => HapticFeedback.mediumImpact();

  @override
  HapticTheme copyWith({
    Future<void> Function()? select,
    Future<void> Function()? commit,
    Future<void> Function()? reject,
    Future<void> Function()? success,
  }) {
    return HapticTheme(
      select: select ?? this.select,
      commit: commit ?? this.commit,
      reject: reject ?? this.reject,
      success: success ?? this.success,
    );
  }

  @override
  HapticTheme lerp(ThemeExtension<HapticTheme>? other, double t) {
    if (other is! HapticTheme) return this;
    return t < 0.5 ? this : other;
  }
}

/// Single central in-app gate for every haptic cue.
class HapticsController extends ChangeNotifier {
  bool _enabled;

  HapticsController({bool enabled = true}) : _enabled = enabled;

  bool get enabled => _enabled;

  void setEnabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    notifyListeners();
  }

  void toggle() {
    _enabled = !_enabled;
    notifyListeners();
  }
}

/// Fires at most one haptic cue for a committed event, gated centrally by
/// [HapticsController]. Never call inside an animation listener or per frame.
void fireHaptic(
  BuildContext context,
  Future<void> Function()? Function(HapticTheme theme) slotSelector,
) {
  HapticsController? controller;
  try {
    controller = context.read<HapticsController?>();
  } catch (_) {
    controller = null;
  }
  if (controller != null && !controller.enabled) return;

  final theme = Theme.of(context).extension<HapticTheme>() ?? HapticTheme.standard;
  final slot = slotSelector(theme);
  if (slot == null) return;
  try {
    slot();
  } catch (_) {
    // Web/desktop browsers without vibration support fail silently.
  }
}
