import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:my_portfolio/theme/app_colors.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/haptic_theme.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';

/// Interactive pointer-driven isometric hairline line figure rendered natively
/// with Flutter CustomPainter — depicts a 4-plane Flutter & Clean Architecture
/// stack (UI / State / Domain / Device) with damped 3D tilt, vertical explode
/// gesture on hover, drag-to-orbit, and tap-to-lock inspection.
class IsometricHairlineStack extends StatefulWidget {
  final double height;

  const IsometricHairlineStack({
    super.key,
    this.height = 310,
  });

  @override
  State<IsometricHairlineStack> createState() => _IsometricHairlineStackState();
}

class _IsometricHairlineStackState extends State<IsometricHairlineStack>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const double _restYaw = 0.64; // ~37° classic isometric angle
  static const double _restPitch = 0.54; // ~31° elevation
  static const double _restExplode = 0.24;
  static const double _hoverExplode = 0.88;
  static const double _lockedExplode = 1.0;

  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  double _yaw = _restYaw;
  double _pitch = _restPitch;
  double _explode = _restExplode;
  double _highlight = 0.0;

  double _targetYaw = _restYaw;
  double _targetPitch = _restPitch;
  double _targetExplode = _restExplode;
  double _targetHighlight = 0.0;

  bool _isLockedExploded = false;
  bool _isHovered = false;
  bool _isDragging = false;
  bool _isPressed = false;
  bool _tickerActive = false;
  bool _appActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    if (!_appActive && _tickerActive) {
      _tickerActive = false;
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  void _kickTicker() {
    if (_tickerActive || !mounted || !_appActive) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() {
        _yaw = _targetYaw;
        _pitch = _targetPitch;
        _explode = _targetExplode;
        _highlight = _targetHighlight;
      });
      return;
    }
    _tickerActive = true;
    _lastElapsed = Duration.zero;
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastElapsed == Duration.zero
        ? 1 / 60
        : ((elapsed - _lastElapsed).inMicroseconds / 1e6).clamp(0.001, 0.05);
    _lastElapsed = elapsed;

    final alpha = 1.0 - math.exp(-10.5 * dt);
    final nextYaw = _yaw + (_targetYaw - _yaw) * alpha;
    final nextPitch = _pitch + (_targetPitch - _pitch) * alpha;
    final nextExplode = _explode + (_targetExplode - _explode) * alpha;
    final nextHighlight = _highlight + (_targetHighlight - _highlight) * alpha;

    final settled = (nextYaw - _targetYaw).abs() < 0.0008 &&
        (nextPitch - _targetPitch).abs() < 0.0008 &&
        (nextExplode - _targetExplode).abs() < 0.0008 &&
        (nextHighlight - _targetHighlight).abs() < 0.001;

    setState(() {
      _yaw = settled ? _targetYaw : nextYaw;
      _pitch = settled ? _targetPitch : nextPitch;
      _explode = settled ? _targetExplode : nextExplode;
      _highlight = settled ? _targetHighlight : nextHighlight;
    });

    if (settled) {
      _tickerActive = false;
      _ticker.stop();
    }
  }

  void _updateFromLocalPosition(Offset local, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final nx = ((local.dx / size.width) - 0.5).clamp(-0.5, 0.5) * 2.0;
    final ny = ((local.dy / size.height) - 0.5).clamp(-0.5, 0.5) * 2.0;
    _targetYaw = _restYaw + nx * 0.42;
    _targetPitch = (_restPitch - ny * 0.22).clamp(0.30, 0.90);
    _targetExplode = _isLockedExploded
        ? _lockedExplode
        : (_hoverExplode - ny * 0.08).clamp(0.62, 1.0);
    _targetHighlight = 1.0;
    _kickTicker();
  }

  void _resetPose() {
    _isHovered = false;
    _isDragging = false;
    _targetYaw = _restYaw;
    _targetPitch = _restPitch;
    _targetExplode = _isLockedExploded ? _lockedExplode : _restExplode;
    _targetHighlight = _isLockedExploded ? 0.85 : 0.0;
    _kickTicker();
  }

  void _toggleLock() {
    fireHaptic(context, (h) => h.commit);
    setState(() {
      _isLockedExploded = !_isLockedExploded;
    });
    _targetExplode = _isLockedExploded
        ? _lockedExplode
        : (_isHovered ? _hoverExplode : _restExplode);
    _targetHighlight = (_isLockedExploded || _isHovered) ? 1.0 : 0.0;
    _kickTicker();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final yawDeg = (_yaw * 180 / math.pi).round();
    final stateLabel = _isLockedExploded
        ? 'EXPLODED'
        : (_isHovered || _isDragging ? 'INSPECT' : 'ASSEMBLED');

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: (_isHovered || _isLockedExploded)
              ? colors.borderStrong
              : colors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top architectural blueprint rail
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.border, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '[ FIG. 00 · LAYER STACK ]',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: monoStyle(
                      context,
                      fontSize: 9.5,
                      color: colors.mutedText,
                      letterSpacing: 0.55,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      color: (_isLockedExploded || _isHovered)
                          ? colors.accent
                          : colors.mutedText.withValues(alpha: 0.55),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      stateLabel,
                      style: monoStyle(
                        context,
                        fontSize: 9.5,
                        color: (_isLockedExploded || _isHovered)
                            ? colors.bone
                            : colors.mutedText,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Interactive isometric canvas
          SizedBox(
            key: const ValueKey('isometric_stack_canvas'),
            height: widget.height,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final canvasSize = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                return Semantics(
                  label:
                      'Interactive isometric Flutter architecture layer stack. Tap to toggle exploded view.',
                  button: true,
                  child: MouseRegion(
                    cursor: _isDragging
                        ? SystemMouseCursors.grabbing
                        : SystemMouseCursors.click,
                    onEnter: (_) {
                      _isHovered = true;
                      _targetExplode =
                          _isLockedExploded ? _lockedExplode : _hoverExplode;
                      _targetHighlight = 1.0;
                      _kickTicker();
                    },
                    onHover: (event) =>
                        _updateFromLocalPosition(event.localPosition, canvasSize),
                    onExit: (_) => _resetPose(),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (_) => setState(() => _isPressed = true),
                      onTapCancel: () => setState(() => _isPressed = false),
                      onTapUp: (_) => setState(() => _isPressed = false),
                      onTap: _toggleLock,
                      onPanStart: (_) {
                        _isDragging = true;
                        _targetHighlight = 1.0;
                      },
                      onPanUpdate: (details) {
                        _targetYaw += details.delta.dx * 0.008;
                        _targetPitch = (_targetPitch + details.delta.dy * 0.005)
                            .clamp(0.28, 0.92);
                        _targetExplode =
                            _isLockedExploded ? _lockedExplode : _hoverExplode;
                        _kickTicker();
                      },
                      onPanEnd: (_) {
                        _isDragging = false;
                        if (!_isHovered) _resetPose();
                      },
                      child: AnimatedScale(
                        scale: (!MediaQuery.disableAnimationsOf(context) &&
                                _isPressed)
                            ? 0.985
                            : 1.0,
                        duration: resolveMotion(context, MotionTokens.press),
                        curve: MotionTokens.easeOutQuintic,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: canvasSize,
                            painter: _IsometricStackPainter(
                              colors: colors,
                              yaw: _yaw,
                              pitch: _pitch,
                              explode: _explode,
                              highlight: _highlight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom blueprint coordinate footer
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.border, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'UI / STATE / DOMAIN / DEVICE',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: monoStyle(
                      context,
                      fontSize: 9,
                      color: colors.mutedText,
                      letterSpacing: 0.45,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'YAW ${yawDeg.toString().padLeft(2, '0')}° · CLICK',
                  style: monoStyle(
                    context,
                    fontSize: 9,
                    color: colors.mutedText,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Vec3 {
  final double x;
  final double y;
  final double z;

  const _Vec3(this.x, this.y, this.z);
}

class _IsometricStackPainter extends CustomPainter {
  final AppColors colors;
  final double yaw;
  final double pitch;
  final double explode;
  final double highlight;

  const _IsometricStackPainter({
    required this.colors,
    required this.yaw,
    required this.pitch,
    required this.explode,
    required this.highlight,
  });

  Offset _project(
    _Vec3 p, {
    required Offset origin,
    required double scale,
    required double cosYaw,
    required double sinYaw,
    required double cosPitch,
    required double sinPitch,
  }) {
    // Rotate around Z axis (yaw)
    final rx = p.x * cosYaw - p.y * sinYaw;
    final ry = p.x * sinYaw + p.y * cosYaw;
    // Rotate around X axis (pitch) for clean orthographic projection
    final sx = rx * scale;
    final sy = (ry * sinPitch - p.z * cosPitch) * scale;
    return Offset(origin.dx + sx, origin.dy + sy);
  }

  void _drawRectPlane(
    Canvas canvas, {
    required double halfW,
    required double halfD,
    required double z,
    required Offset Function(_Vec3) proj,
    required Paint stroke,
    Paint? fill,
  }) {
    final path = Path()
      ..moveTo(proj(_Vec3(-halfW, -halfD, z)).dx, proj(_Vec3(-halfW, -halfD, z)).dy)
      ..lineTo(proj(_Vec3(halfW, -halfD, z)).dx, proj(_Vec3(halfW, -halfD, z)).dy)
      ..lineTo(proj(_Vec3(halfW, halfD, z)).dx, proj(_Vec3(halfW, halfD, z)).dy)
      ..lineTo(proj(_Vec3(-halfW, halfD, z)).dx, proj(_Vec3(-halfW, halfD, z)).dy)
      ..close();
    if (fill != null) {
      canvas.drawPath(path, fill);
    }
    canvas.drawPath(path, stroke);
  }

  void _drawSlab(
    Canvas canvas, {
    required double halfW,
    required double halfD,
    required double zBottom,
    required double zTop,
    required Offset Function(_Vec3) proj,
    required Paint stroke,
    required Paint faceFill,
    required Paint sideFill,
  }) {
    // Bottom perimeter (faint)
    final b0 = proj(_Vec3(-halfW, -halfD, zBottom));
    final b1 = proj(_Vec3(halfW, -halfD, zBottom));
    final b2 = proj(_Vec3(halfW, halfD, zBottom));
    final b3 = proj(_Vec3(-halfW, halfD, zBottom));

    final t0 = proj(_Vec3(-halfW, -halfD, zTop));
    final t1 = proj(_Vec3(halfW, -halfD, zTop));
    final t2 = proj(_Vec3(halfW, halfD, zTop));
    final t3 = proj(_Vec3(-halfW, halfD, zTop));

    // Side faces for subtle crisp extrusion depth
    final frontRight = Path()
      ..moveTo(t1.dx, t1.dy)
      ..lineTo(t2.dx, t2.dy)
      ..lineTo(b2.dx, b2.dy)
      ..lineTo(b1.dx, b1.dy)
      ..close();
    final frontLeft = Path()
      ..moveTo(t2.dx, t2.dy)
      ..lineTo(t3.dx, t3.dy)
      ..lineTo(b3.dx, b3.dy)
      ..lineTo(b2.dx, b2.dy)
      ..close();

    canvas.drawPath(frontRight, sideFill);
    canvas.drawPath(frontLeft, sideFill);

    // Top face
    final topPath = Path()
      ..moveTo(t0.dx, t0.dy)
      ..lineTo(t1.dx, t1.dy)
      ..lineTo(t2.dx, t2.dy)
      ..lineTo(t3.dx, t3.dy)
      ..close();
    canvas.drawPath(topPath, faceFill);
    canvas.drawPath(topPath, stroke);

    // Extrusion edges
    canvas.drawLine(t1, b1, stroke);
    canvas.drawLine(t2, b2, stroke);
    canvas.drawLine(t3, b3, stroke);
    canvas.drawLine(b1, b2, stroke);
    canvas.drawLine(b2, b3, stroke);
    canvas.drawLine(t0, b0, Paint()..color = stroke.color.withValues(alpha: 0.25)..strokeWidth = 0.75);
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint, {
    double dash = 3.5,
    double gap = 3.5,
  }) {
    final total = (b - a).distance;
    if (total <= 0) return;
    final dir = (b - a) / total;
    var dist = 0.0;
    while (dist < total) {
      final end = math.min(dist + dash, total);
      canvas.drawLine(a + dir * dist, a + dir * end, paint);
      dist += dash + gap;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cosYaw = math.cos(yaw);
    final sinYaw = math.sin(yaw);
    final cosPitch = math.cos(pitch);
    final sinPitch = math.sin(pitch);

    // Responsive orthographic scale so the entire exploded stack fits comfortably
    final baseDim = math.min(size.width, size.height);
    final scale = baseDim * 0.34;
    final layerGap = 0.24 + (explode * 0.36);

    final z0 = 0.0; // Base datum floor
    final zDevice = 0.06;
    final zDomain = zDevice + layerGap * 1.0;
    final zState = zDevice + layerGap * 2.0;
    final zUi = zDevice + layerGap * 3.0;

    final stackCenterZ = (z0 + zUi) * 0.5;
    final origin = Offset(
      size.width * 0.5,
      size.height * 0.52 + (stackCenterZ * cosPitch * scale * 0.85),
    );

    Offset proj(_Vec3 p) => _project(
          p,
          origin: origin,
          scale: scale,
          cosYaw: cosYaw,
          sinYaw: sinYaw,
          cosPitch: cosPitch,
          sinPitch: sinPitch,
        );

    final baseStrokeColor =
        Color.lerp(colors.bone.withValues(alpha: 0.42), colors.bone, highlight * 0.55) ??
            colors.bone;
    final faintStrokeColor = colors.bone.withValues(alpha: 0.14 + highlight * 0.08);
    final subtleFill = Paint()
      ..color = colors.background.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    final sideFill = Paint()
      ..color = colors.surfaceRaised.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = faintStrokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    final datumPaint = Paint()
      ..color = colors.bone.withValues(alpha: 0.18 + highlight * 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final frameStroke = Paint()
      ..color = baseStrokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final detailStroke = Paint()
      ..color = colors.bone.withValues(alpha: 0.30 + highlight * 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    final accentStroke = Paint()
      ..color = colors.accent.withValues(alpha: 0.58 + highlight * 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    // 1. Orthographic floor datum grid
    for (var i = -2; i <= 2; i++) {
      final t = i * 0.45;
      canvas.drawLine(proj(_Vec3(t, -0.95, z0)), proj(_Vec3(t, 0.95, z0)), gridPaint);
      canvas.drawLine(proj(_Vec3(-0.95, t, z0)), proj(_Vec3(0.95, t, z0)), gridPaint);
    }

    // Registration ticks on outer datum corners
    const halfW = 0.62;
    const halfD = 0.84;

    // 2. Vertical projection datum rails linking all 4 layers
    final corners = [
      (-halfW, -halfD),
      (halfW, -halfD),
      (halfW, halfD),
      (-halfW, halfD),
    ];
    for (final (cx, cy) in corners) {
      _drawDashedLine(
        canvas,
        proj(_Vec3(cx, cy, zDevice)),
        proj(_Vec3(cx, cy, zUi)),
        datumPaint,
        dash: 3.0,
        gap: 3.5,
      );
    }

    // 3. Layer 0 — Device / Runtime Shell slab
    _drawSlab(
      canvas,
      halfW: halfW,
      halfD: halfD,
      zBottom: z0 + 0.01,
      zTop: zDevice,
      proj: proj,
      stroke: frameStroke,
      faceFill: subtleFill,
      sideFill: sideFill,
    );
    // Home indicator hairline on device shell
    canvas.drawLine(
      proj(_Vec3(-0.18, halfD - 0.10, zDevice)),
      proj(_Vec3(0.18, halfD - 0.10, zDevice)),
      detailStroke,
    );
    // Top speaker notch hairline
    canvas.drawLine(
      proj(_Vec3(-0.10, -halfD + 0.09, zDevice)),
      proj(_Vec3(0.10, -halfD + 0.09, zDevice)),
      detailStroke,
    );

    // 4. Layer 1 — Domain & Data Architecture plane
    _drawRectPlane(
      canvas,
      halfW: halfW * 0.92,
      halfD: halfD * 0.92,
      z: zDomain,
      proj: proj,
      stroke: frameStroke,
      fill: subtleFill,
    );
    // Three clean modular blocks inside Domain layer
    for (var i = -1; i <= 1; i++) {
      final bx = i * 0.30;
      _drawRectPlane(
        canvas,
        halfW: 0.11,
        halfD: 0.36,
        z: zDomain,
        proj: (v) => proj(_Vec3(v.x + bx, v.y - 0.06, v.z)),
        stroke: detailStroke,
      );
    }
    // Data bus hairline connecting the 3 modules
    canvas.drawLine(
      proj(_Vec3(-0.42, 0.44, zDomain)),
      proj(_Vec3(0.42, 0.44, zDomain)),
      detailStroke,
    );
    canvas.drawLine(
      proj(_Vec3(-0.30, 0.30, zDomain)),
      proj(_Vec3(-0.30, 0.44, zDomain)),
      detailStroke,
    );
    canvas.drawLine(
      proj(_Vec3(0.0, 0.30, zDomain)),
      proj(_Vec3(0.0, 0.44, zDomain)),
      detailStroke,
    );
    canvas.drawLine(
      proj(_Vec3(0.30, 0.30, zDomain)),
      proj(_Vec3(0.30, 0.44, zDomain)),
      detailStroke,
    );

    // 5. Layer 2 — Reactive State Graph plane
    _drawRectPlane(
      canvas,
      halfW: halfW * 0.92,
      halfD: halfD * 0.92,
      z: zState,
      proj: proj,
      stroke: frameStroke,
      fill: subtleFill,
    );
    // Graph nodes
    const nodes = [
      _Vec3(-0.28, -0.34, 0),
      _Vec3(0.26, -0.22, 0),
      _Vec3(-0.18, 0.24, 0),
      _Vec3(0.24, 0.32, 0),
    ];
    Offset nodePt(_Vec3 n) => proj(_Vec3(n.x, n.y, zState));
    canvas.drawLine(nodePt(nodes[0]), nodePt(nodes[1]), detailStroke);
    canvas.drawLine(nodePt(nodes[0]), nodePt(nodes[2]), accentStroke);
    canvas.drawLine(nodePt(nodes[1]), nodePt(nodes[3]), detailStroke);
    canvas.drawLine(nodePt(nodes[2]), nodePt(nodes[3]), accentStroke);
    canvas.drawLine(nodePt(nodes[1]), nodePt(nodes[2]), detailStroke);

    for (var i = 0; i < nodes.length; i++) {
      final pt = nodePt(nodes[i]);
      final isActive = i == 2;
      canvas.drawCircle(
        pt,
        isActive ? (4.0 + highlight * 1.4) : 2.8,
        Paint()
          ..color = isActive ? colors.accent : colors.bone.withValues(alpha: 0.72)
          ..style = PaintingStyle.fill,
      );
      if (isActive) {
        canvas.drawCircle(
          pt,
          7.5 + highlight * 3.0,
          Paint()
            ..color = colors.accent.withValues(alpha: 0.22 + highlight * 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9,
        );
      }
    }

    // 6. Layer 3 — UI Surface Composition plane
    _drawRectPlane(
      canvas,
      halfW: halfW * 0.92,
      halfD: halfD * 0.92,
      z: zUi,
      proj: proj,
      stroke: Paint()
        ..color = Color.lerp(colors.bone.withValues(alpha: 0.72), colors.bone, highlight) ??
            colors.bone
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25,
      fill: Paint()
        ..color = colors.background.withValues(alpha: 0.56)
        ..style = PaintingStyle.fill,
    );
    // Header bar
    _drawRectPlane(
      canvas,
      halfW: 0.42,
      halfD: 0.08,
      z: zUi,
      proj: (v) => proj(_Vec3(v.x, v.y - 0.52, v.z)),
      stroke: detailStroke,
    );
    // Hero media frame inside UI layer (accent border on hover)
    _drawRectPlane(
      canvas,
      halfW: 0.42,
      halfD: 0.25,
      z: zUi,
      proj: (v) => proj(_Vec3(v.x, v.y - 0.10, v.z)),
      stroke: highlight > 0.25 ? accentStroke : detailStroke,
    );
    // Two balanced card outlines
    _drawRectPlane(
      canvas,
      halfW: 0.19,
      halfD: 0.16,
      z: zUi,
      proj: (v) => proj(_Vec3(v.x - 0.23, v.y + 0.42, v.z)),
      stroke: detailStroke,
    );
    _drawRectPlane(
      canvas,
      halfW: 0.19,
      halfD: 0.16,
      z: zUi,
      proj: (v) => proj(_Vec3(v.x + 0.23, v.y + 0.42, v.z)),
      stroke: detailStroke,
    );
    // Vertical signal line from active State node up into UI Hero frame
    final signalBottom = proj(_Vec3(-0.18, 0.24, zState));
    final signalTop = proj(_Vec3(-0.18, -0.10, zUi));
    _drawDashedLine(canvas, signalBottom, signalTop, accentStroke, dash: 2.5, gap: 2.5);
    canvas.drawCircle(
      signalTop,
      2.6,
      Paint()..color = colors.accent,
    );
  }

  @override
  bool shouldRepaint(covariant _IsometricStackPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.explode != explode ||
        oldDelegate.highlight != highlight;
  }
}
