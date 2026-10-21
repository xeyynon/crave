import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The golden snitch from kindofUI's footer (xeyynon/kindofUI,
/// ui-style-atlas.html, `.kf-snitch`), redrawn with the same viewBox
/// coordinates and dark-theme colours. Wings flap while [flapping] is true,
/// unless the reader has asked for reduced motion. Purely decorative: hidden
/// from screen readers.
class GoldenSnitch extends StatefulWidget {
  const GoldenSnitch({super.key, required this.flapping});

  final bool flapping;

  /// Drawn size (the original's 48 x 16 px).
  static const size = Size(48, 16);

  @override
  State<GoldenSnitch> createState() => _GoldenSnitchState();
}

class _GoldenSnitchState extends State<GoldenSnitch>
    with SingleTickerProviderStateMixin {
  // Original: kf-beat .19s ease-in-out infinite alternate, 9deg -> -16deg;
  // back to rest with a .4s ease transition.
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 190),
  );

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GoldenSnitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.flapping && !_reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else if (_controller.isAnimating || _controller.value != 0) {
      _controller.stop();
      _controller.animateBack(0, duration: const Duration(milliseconds: 400));
    }
  }

  /// Whether the wings are beating right now (tests read this).
  bool get isBeating => _controller.isAnimating && widget.flapping;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_controller.value);
          // At rest the wings sit level (0deg); while beating they swing
          // between 9deg and -16deg like the original keyframes.
          final degrees = _controller.isAnimating || _controller.value != 0
              ? 9 + (-16 - 9) * t
              : 0.0;
          return CustomPaint(
            size: GoldenSnitch.size,
            painter: _SnitchPainter(wingRadians: degrees * math.pi / 180),
          );
        },
      ),
    );
  }
}

class _SnitchPainter extends CustomPainter {
  _SnitchPainter({required this.wingRadians});

  final double wingRadians;

  static const _gold = Color(0xFFD8A94A);
  static const _light = Color(0xFFFFE7B3);
  static const _edge = Color(0xFFF2F0E9);
  static const _shade = Color(0xFF0B0C0F);

  // Rib segments from the original path (M x1 y1 L x2 y2, repeated).
  static const _ribs = [
    [75.97, 29.69, 73.47, 36.77],
    [79.89, 29.08, 77.39, 38.1],
    [83.75, 28.19, 81.25, 38.02],
    [87.56, 27.0, 85.06, 36.99],
    [91.31, 25.52, 88.81, 35.19],
    [95.0, 23.75, 92.5, 32.75],
    [98.64, 21.69, 96.14, 29.74],
    [102.22, 19.33, 99.72, 26.22],
    [105.75, 16.69, 103.25, 22.23],
    [109.22, 13.75, 106.72, 17.77],
    [112.64, 10.52, 110.14, 12.82],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox="0 4 120 40" scaled into the widget.
    canvas.save();
    canvas.scale(size.width / 120, size.height / 40);
    canvas.translate(0, -4);

    _wing(canvas); // right wing
    canvas.save(); // left wing: mirror of the right one
    canvas.translate(120, 0);
    canvas.scale(-1, 1);
    _wing(canvas);
    canvas.restore();

    // Body: radial gold (cx 38%, cy 30%, r 75% of the ball's box).
    const centre = Offset(60, 34);
    const radius = 13.0;
    final box = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.38 * 2 - 1, 0.30 * 2 - 1),
          radius: 0.75,
          colors: const [_light, _gold, Color(0xFF5E3D0C)],
          stops: const [0, 0.45, 1],
        ).createShader(box),
    );

    final relief = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = _shade.withValues(alpha: 0.45);
    canvas.drawLine(const Offset(47.5, 34), const Offset(72.5, 34), relief);
    canvas.drawPath(
      Path()
        ..moveTo(50, 30)
        ..quadraticBezierTo(58, 22, 70, 29)
        ..moveTo(49, 39)
        ..quadraticBezierTo(60, 44, 71, 38),
      relief,
    );

    final joint = Paint()..color = _gold;
    canvas.drawCircle(const Offset(72, 30), 2.2, joint);
    canvas.drawCircle(const Offset(48, 30), 2.2, joint);
    canvas.restore();
  }

  /// One wing, rotated about its root at (72, 30).
  void _wing(Canvas canvas) {
    canvas.save();
    canvas.translate(72, 30);
    canvas.rotate(wingRadians);
    canvas.translate(-72, -30);

    final sail = Path()
      ..moveTo(72, 30)
      ..quadraticBezierTo(96, 29, 116, 7)
      ..quadraticBezierTo(102.14, 32.74, 85.06, 36.99)
      ..quadraticBezierTo(77.39, 39.1, 72, 30)
      ..close();
    canvas.drawPath(sail, Paint()..color = _light.withValues(alpha: 0.14));

    final rib = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = _light.withValues(alpha: 0.75);
    for (final r in _ribs) {
      canvas.drawLine(Offset(r[0], r[1]), Offset(r[2], r[3]), rib);
    }

    canvas.drawPath(
      Path()
        ..moveTo(72, 30)
        ..quadraticBezierTo(96, 29, 116, 7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = _edge,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SnitchPainter old) => old.wingRadians != wingRadians;
}
