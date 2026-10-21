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
      painter: _SnitchPainter(wingRadians: 0),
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
    canvas.save();
    canvas.scale(size.width / 120, size.height / 40);
    canvas.translate(0, -4);

    _wing(canvas);
    canvas.save();
    canvas.translate(120, 0);
    canvas.scale(-1, 1);
    _wing(canvas);
    canvas.restore();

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