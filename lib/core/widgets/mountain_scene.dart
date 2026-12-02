import 'package:flutter/material.dart';

/// CAIRN brand colours. Use these everywhere so the app looks consistent.
class CairnColors {
  CairnColors._();

  static const forest = Color(0xFF1F3D2B);
  static const moss = Color(0xFF3E6B48);
  static const sand = Color(0xFFF4EFE6);
  static const stone = Color(0xFFE2DACB);
  static const sunset = Color(0xFFD9692E);
  static const ink = Color(0xFF26302A);
}

/// Dawn sky with three mountain ranges. Fills whatever space it is given.
class MountainPainter extends CustomPainter {
  const MountainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C5545), Color(0xFF6E9A7A), Color(0xFFF2B880)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    canvas.drawCircle(
      Offset(w * 0.78, h * 0.6),
      26,
      Paint()..color = const Color(0xFFFFE3B3),
    );

    _range(canvas, size, const Color(0xFF9DB8A0),
        [0.70, 0.55, 0.64, 0.52, 0.62, 0.56, 0.72]);
    _range(canvas, size, CairnColors.moss,
        [0.82, 0.66, 0.76, 0.62, 0.74, 0.68, 0.80]);
    _range(canvas, size, CairnColors.forest,
        [0.93, 0.82, 0.88, 0.80, 0.90, 0.84, 0.92]);

    final ground = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.97)
      ..quadraticBezierTo(w * 0.5, h * 0.92, w, h * 0.97)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(ground, Paint()..color = CairnColors.sand);
  }

  void _range(Canvas canvas, Size size, Color color, List<double> peaks) {
    final path = Path()..moveTo(0, size.height);
    for (var i = 0; i < peaks.length; i++) {
      path.lineTo(size.width * i / (peaks.length - 1), size.height * peaks[i]);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The CAIRN logo: a small stack of stones.
class CairnLogo extends StatelessWidget {
  const CairnLogo({super.key, this.size = 40, this.color = Colors.white});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 0.85,
      height: size,
      child: CustomPaint(painter: _CairnLogoPainter(color)),
    );
  }
}

class _CairnLogoPainter extends CustomPainter {
  const _CairnLogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const stones = [(1.0, 0.28), (0.78, 0.25), (0.58, 0.23), (0.38, 0.21)];
    var y = size.height;
    for (final (widthFactor, heightFactor) in stones) {
      final stoneHeight = size.height * heightFactor;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, y - stoneHeight / 2),
          width: size.width * widthFactor,
          height: stoneHeight,
        ),
        paint,
      );
      y -= stoneHeight * 0.92;
    }
  }

  @override
  bool shouldRepaint(covariant _CairnLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}