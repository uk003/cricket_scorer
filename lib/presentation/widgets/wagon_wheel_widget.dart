import 'package:flutter/material.dart';
import '../../domain/entities/ball.dart';

class WagonWheelWidget extends StatelessWidget {
  final List<Ball> balls;
  final bool showRunsOnly;

  const WagonWheelWidget({
    super.key,
    required this.balls,
    this.showRunsOnly = true,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(painter: _WagonWheelPainter(balls, showRunsOnly)),
    );
  }
}

class _WagonWheelPainter extends CustomPainter {
  final List<Ball> balls;
  final bool showRunsOnly;

  _WagonWheelPainter(this.balls, this.showRunsOnly);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Draw Field
    final fieldPaint = Paint()
      ..color = Colors.green.shade800
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fieldPaint);

    final boundaryPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius, boundaryPaint);

    // Inner Circle (approx 30 yards)
    final innerRadius = radius * 0.4;
    final innerCirclePaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..style = PaintingStyle
          .stroke // intended dash effect but solid for now
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, innerRadius, innerCirclePaint);

    // Pitch
    final pitchRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.05,
      height: size.height * 0.15,
    );
    final pitchPaint = Paint()..color = Colors.brown.shade300;
    canvas.drawRect(pitchRect, pitchPaint);

    // 2. Draw Shots
    final shotPaint = Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (var ball in balls) {
      if (showRunsOnly && ball.runValue == 0 && !ball.isWicket) continue;
      if (ball.fieldX == null || ball.fieldY == null) continue;

      // fieldX/Y are 0.0-1.0 normalized
      final endPoint = Offset(
        ball.fieldX! * size.width,
        ball.fieldY! * size.height,
      );

      // Color coding
      if (ball.isWicket) {
        shotPaint.color = Colors.red;
      } else if (ball.runValue >= 4) {
        shotPaint.color = Colors.purpleAccent;
      } else if (ball.runValue >= 1) {
        shotPaint.color = Colors.yellow;
      } else {
        shotPaint.color = Colors.white30; // dots
      }

      // Draw line from center (or pitch end?) to point
      // Usually Wagon Wheel lines start from striker's end.
      // For simplicity, center is fine.
      canvas.drawLine(center, endPoint, shotPaint);

      // Draw dot at end
      canvas.drawCircle(endPoint, 2.0, shotPaint..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
