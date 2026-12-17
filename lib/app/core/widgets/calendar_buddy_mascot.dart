import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum MascotMood { happy, wink, sad, alert, neutral, proud }

class CalendarBuddyMascot extends StatelessWidget {
  final MascotMood mood;
  final double size;

  const CalendarBuddyMascot({
    super.key,
    this.mood = MascotMood.happy,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CalendarBuddyPainter(mood),
    );
  }
}

class _CalendarBuddyPainter extends CustomPainter {
  final MascotMood mood;

  _CalendarBuddyPainter(this.mood);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final bodyStroke = Paint()
      ..color = AppColors.slateBlueDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.055
      ..strokeJoin = StrokeJoin.round;

    final bodyRect = RRect.fromLTRBR(
      s * 0.08,
      s * 0.14,
      s * 0.92,
      s * 0.94,
      Radius.circular(s * 0.22),
    );

    canvas.drawRRect(
      bodyRect,
      Paint()..color = AppColors.paperCream,
    );

    // Top sky-blue calendar header band clipped to body top
    canvas.save();
    canvas.clipRRect(bodyRect);
    canvas.drawRect(
      Rect.fromLTRB(s * 0.08, s * 0.14, s * 0.92, s * 0.36),
      Paint()..color = AppColors.skyPowder,
    );
    canvas.restore();
    canvas.drawRRect(bodyRect, bodyStroke);

    // Top spiral rings
    for (final cx in [s * 0.30, s * 0.70]) {
      final ring = RRect.fromLTRBR(
        cx - s * 0.055,
        s * 0.04,
        cx + s * 0.055,
        s * 0.23,
        Radius.circular(s * 0.055),
      );
      canvas.drawRRect(ring, Paint()..color = AppColors.butterWarm);
      canvas.drawRRect(ring, bodyStroke..strokeWidth = s * 0.042);
    }

    // Cheek blush
    final blushPaint = Paint()..color = const Color(0xFFF4B6B6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.24, s * 0.62), width: s * 0.12, height: s * 0.07),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.76, s * 0.62), width: s * 0.12, height: s * 0.07),
      blushPaint,
    );

    final inkPaint = Paint()
      ..color = AppColors.inkCharcoal
      ..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = AppColors.inkCharcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.05
      ..strokeCap = StrokeCap.round;

    // Eyes
    if (mood == MascotMood.wink) {
      final path = Path()
        ..moveTo(s * 0.26, s * 0.50)
        ..lineTo(s * 0.36, s * 0.54)
        ..lineTo(s * 0.26, s * 0.58);
      canvas.drawPath(path, linePaint);
      canvas.drawCircle(Offset(s * 0.66, s * 0.54), s * 0.05, inkPaint);
    } else if (mood == MascotMood.alert) {
      canvas.drawLine(Offset(s * 0.25, s * 0.45), Offset(s * 0.39, s * 0.50), linePaint);
      canvas.drawLine(Offset(s * 0.75, s * 0.45), Offset(s * 0.61, s * 0.50), linePaint);
      canvas.drawCircle(Offset(s * 0.34, s * 0.56), s * 0.045, inkPaint);
      canvas.drawCircle(Offset(s * 0.66, s * 0.56), s * 0.045, inkPaint);
    } else {
      canvas.drawCircle(Offset(s * 0.33, s * 0.53), s * 0.055, inkPaint);
      canvas.drawCircle(Offset(s * 0.67, s * 0.53), s * 0.055, inkPaint);
    }

    // Mouth
    if (mood == MascotMood.sad || mood == MascotMood.alert) {
      final p = Path()
        ..moveTo(s * 0.39, s * 0.74)
        ..quadraticBezierTo(s * 0.50, s * 0.64, s * 0.61, s * 0.74);
      canvas.drawPath(p, linePaint);
    } else if (mood == MascotMood.neutral) {
      canvas.drawLine(Offset(s * 0.41, s * 0.70), Offset(s * 0.59, s * 0.70), linePaint);
    } else {
      final smile = Path()
        ..moveTo(s * 0.38, s * 0.66)
        ..quadraticBezierTo(s * 0.50, s * 0.79, s * 0.62, s * 0.66);
      canvas.drawPath(smile, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CalendarBuddyPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
