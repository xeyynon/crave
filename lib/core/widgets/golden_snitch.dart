import 'package:flutter/material.dart';

/// The golden snitch from kindofUI's footer, redrawn with the same viewBox
/// coordinates and dark-theme colours.
class GoldenSnitch extends StatelessWidget {
  const GoldenSnitch({super.key, required this.flapping});

  final bool flapping;

  /// Drawn size (the original's 48 x 16 px).
  static const size = Size(48, 16);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: GoldenSnitch.size,
      painter: _SnitchPainter(),
    );
  }
}

class _SnitchPainter extends CustomPainter {
  static const _gold = Color(0xFFD8A94A);
  static const _light = Color(0xFFFFE7B3);
  static const _shade = Color(0xFF0B0C0F);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120, size.height / 40);
    canvas.translate(0, -4);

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

  @override
  bool shouldRepaint(_SnitchPainter old) => false;
}