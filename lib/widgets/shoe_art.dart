import 'package:flutter/material.dart';

enum ShoeKind { sneaker, running, formal, sandal }

ShoeKind shoeKindFor(String category) {
  switch (category) {
    case 'Running':
      return ShoeKind.running;
    case 'Formal':
      return ShoeKind.formal;
    case 'Sandal':
      return ShoeKind.sandal;
    default:
      return ShoeKind.sneaker;
  }
}

/// Ilustrasi sepatu vektor yang digambar dengan CustomPainter
/// (tidak butuh file gambar / internet).
class ShoeArt extends StatelessWidget {
  final Color color;
  final Color soleColor;
  final ShoeKind kind;
  final double? width;

  const ShoeArt({
    super.key,
    required this.color,
    this.kind = ShoeKind.sneaker,
    this.soleColor = Colors.white,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final art = AspectRatio(
      aspectRatio: 1.5,
      child: CustomPaint(painter: _ShoePainter(color, soleColor, kind)),
    );
    return width == null ? art : SizedBox(width: width, child: art);
  }
}

class _ShoePainter extends CustomPainter {
  final Color color;
  final Color sole;
  final ShoeKind kind;

  _ShoePainter(this.color, this.sole, this.kind);

  Color _shade(Color c, double delta) {
    final hsl = HSLColor.fromColor(c);
    final l = (hsl.lightness + delta).clamp(0.0, 1.0).toDouble();
    return hsl.withLightness(l).toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bayangan di lantai
    canvas.drawOval(
      Rect.fromLTRB(0.08 * w, 0.76 * h, 0.98 * w, 0.92 * h),
      Paint()..color = Colors.black.withOpacity(0.14),
    );

    switch (kind) {
      case ShoeKind.sneaker:
        _sneaker(canvas, w, h, thick: false);
        break;
      case ShoeKind.running:
        _sneaker(canvas, w, h, thick: true);
        break;
      case ShoeKind.formal:
        _formal(canvas, w, h);
        break;
      case ShoeKind.sandal:
        _sandal(canvas, w, h);
        break;
    }
  }

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _sneaker(Canvas canvas, double w, double h, {required bool thick}) {
    final dark = _shade(color, -0.14);
    final light = _shade(color, 0.12);

    final upper = Path()
      ..moveTo(0.08 * w, 0.66 * h)
      ..lineTo(0.06 * w, 0.32 * h)
      ..quadraticBezierTo(0.06 * w, 0.22 * h, 0.16 * w, 0.22 * h)
      ..quadraticBezierTo(0.26 * w, 0.27 * h, 0.34 * w, 0.18 * h)
      ..lineTo(0.42 * w, 0.28 * h)
      ..cubicTo(0.54 * w, 0.36 * h, 0.68 * w, 0.38 * h, 0.80 * w, 0.46 * h)
      ..quadraticBezierTo(0.97 * w, 0.53 * h, 0.95 * w, 0.66 * h)
      ..lineTo(0.08 * w, 0.66 * h)
      ..close();
    canvas.drawPath(
      upper,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light, color],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Bagian tumit
    final heel = Path()
      ..moveTo(0.08 * w, 0.66 * h)
      ..lineTo(0.06 * w, 0.32 * h)
      ..quadraticBezierTo(0.06 * w, 0.22 * h, 0.16 * w, 0.22 * h)
      ..lineTo(0.20 * w, 0.30 * h)
      ..quadraticBezierTo(0.15 * w, 0.36 * h, 0.17 * w, 0.66 * h)
      ..close();
    canvas.drawPath(heel, _fill(dark));

    // Ujung sepatu
    final toe = Path()
      ..moveTo(0.70 * w, 0.42 * h)
      ..cubicTo(0.84 * w, 0.46 * h, 0.96 * w, 0.52 * h, 0.95 * w, 0.66 * h)
      ..lineTo(0.72 * w, 0.66 * h)
      ..quadraticBezierTo(0.74 * w, 0.52 * h, 0.70 * w, 0.42 * h)
      ..close();
    canvas.drawPath(toe, _fill(dark));

    // Garis samping (swoosh)
    final swoosh = Path()
      ..moveTo(0.22 * w, 0.58 * h)
      ..quadraticBezierTo(0.48 * w, 0.62 * h, 0.66 * w, 0.46 * h);
    canvas.drawPath(swoosh, _stroke(Colors.white.withOpacity(0.92), 0.045 * h));

    // Tali sepatu
    final lace = _stroke(Colors.white.withOpacity(0.95), 0.028 * h);
    for (var i = 0; i < 4; i++) {
      final x = 0.40 + i * 0.075;
      final y = 0.27 + i * 0.03;
      canvas.drawLine(
        Offset(x * w, y * h),
        Offset((x + 0.035) * w, (y + 0.075) * h),
        lace,
      );
    }

    // Sol
    final top = thick ? 0.60 : 0.62;
    final bottom = thick ? 0.79 : 0.77;
    canvas.drawRRect(
      RRect.fromLTRBR(
          0.05 * w, top * h, 0.97 * w, bottom * h, Radius.circular(0.07 * h)),
      _fill(sole),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(0.05 * w, (bottom - 0.05) * h, 0.97 * w, bottom * h,
          Radius.circular(0.04 * h)),
      _fill(_shade(sole, -0.18)),
    );
    if (thick) {
      canvas.drawLine(
        Offset(0.12 * w, 0.69 * h),
        Offset(0.90 * w, 0.69 * h),
        _stroke(color, 0.022 * h),
      );
    }
  }

  void _formal(Canvas canvas, double w, double h) {
    final dark = _shade(color, -0.12);
    final light = _shade(color, 0.10);
    final soleDark = _shade(color, -0.25);

    final upper = Path()
      ..moveTo(0.08 * w, 0.66 * h)
      ..lineTo(0.08 * w, 0.38 * h)
      ..quadraticBezierTo(0.09 * w, 0.32 * h, 0.18 * w, 0.33 * h)
      ..lineTo(0.38 * w, 0.36 * h)
      ..cubicTo(0.55 * w, 0.40 * h, 0.72 * w, 0.46 * h, 0.88 * w, 0.54 * h)
      ..quadraticBezierTo(0.97 * w, 0.58 * h, 0.95 * w, 0.66 * h)
      ..close();
    canvas.drawPath(
      upper,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light, color],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Kilau
    final shine = Path()
      ..moveTo(0.14 * w, 0.37 * h)
      ..cubicTo(0.35 * w, 0.40 * h, 0.60 * w, 0.46 * h, 0.82 * w, 0.54 * h);
    canvas.drawPath(shine, _stroke(Colors.white.withOpacity(0.28), 0.025 * h));

    // Garis ujung (toe cap)
    final cap = Path()
      ..moveTo(0.74 * w, 0.49 * h)
      ..quadraticBezierTo(0.69 * w, 0.57 * h, 0.72 * w, 0.65 * h);
    canvas.drawPath(cap, _stroke(dark, 0.022 * h));

    // Tali
    final lace = _stroke(Colors.white.withOpacity(0.85), 0.022 * h);
    for (var i = 0; i < 3; i++) {
      final x = 0.40 + i * 0.075;
      final y = 0.40 + i * 0.03;
      canvas.drawLine(
        Offset(x * w, y * h),
        Offset((x + 0.04) * w, (y + 0.06) * h),
        lace,
      );
    }

    // Sol dan hak
    canvas.drawRRect(
      RRect.fromLTRBR(
          0.06 * w, 0.64 * h, 0.96 * w, 0.72 * h, Radius.circular(0.03 * h)),
      _fill(soleDark),
    );
    canvas.drawRect(
      Rect.fromLTRB(0.07 * w, 0.70 * h, 0.30 * w, 0.78 * h),
      _fill(soleDark),
    );
  }

  void _sandal(Canvas canvas, double w, double h) {
    final slab = _shade(color, -0.20);
    final footbed = _shade(color, 0.16);

    canvas.drawRRect(
      RRect.fromLTRBR(
          0.06 * w, 0.56 * h, 0.96 * w, 0.74 * h, Radius.circular(0.09 * h)),
      _fill(slab),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
          0.08 * w, 0.52 * h, 0.94 * w, 0.64 * h, Radius.circular(0.06 * h)),
      _fill(footbed),
    );

    final strap1 = Path()
      ..moveTo(0.30 * w, 0.56 * h)
      ..quadraticBezierTo(0.42 * w, 0.14 * h, 0.60 * w, 0.56 * h);
    final strap2 = Path()
      ..moveTo(0.58 * w, 0.56 * h)
      ..quadraticBezierTo(0.74 * w, 0.26 * h, 0.88 * w, 0.56 * h);
    canvas.drawPath(strap1, _stroke(color, 0.11 * h));
    canvas.drawPath(strap2, _stroke(color, 0.11 * h));
    canvas.drawPath(strap1, _stroke(Colors.white.withOpacity(0.25), 0.025 * h));
    canvas.drawPath(strap2, _stroke(Colors.white.withOpacity(0.25), 0.025 * h));
  }

  @override
  bool shouldRepaint(covariant _ShoePainter old) =>
      old.color != color || old.sole != sole || old.kind != kind;
}
