import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

class TimeDial extends StatelessWidget {
  final double currentTime; // in minutes
  final int maxTime; // e.g., 60 minutes
  final ValueChanged<double> onTimeChanged;

  const TimeDial({
    super.key,
    required this.currentTime,
    required this.maxTime,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dialSize = math.min(constraints.maxWidth, constraints.maxHeight) * 0.8;
        final center = Offset(dialSize / 2, dialSize / 2);
        final radius = dialSize / 2;
        // Angle mapping: 0 mins at top (12 o'clock), going clockwise.
        // (currentTime / maxTime) gives the fraction of the circle.
        // Multiply by 2*pi for radians.
        // Subtract pi/2 to shift 0 to the top.
        double angle = (currentTime / maxTime) * 2 * math.pi - (math.pi / 2);

        return GestureDetector(
          onPanUpdate: (details) {
            final touchPositionFromCenter = details.localPosition - center;
            // atan2 returns angle from positive x-axis. Add pi/2 to make 0 at top.
            double newAngle = math.atan2(touchPositionFromCenter.dy, touchPositionFromCenter.dx) + math.pi / 2;
            if (newAngle < 0) newAngle += 2 * math.pi; // Normalize to 0-2pi

            double newTime = (newAngle / (2 * math.pi)) * maxTime;
            newTime = (newTime / 1).round() * 1.0; // Snap to nearest minute
            newTime = math.max(0, math.min(maxTime.toDouble(), newTime)); // Clamp between 0 and maxTime
            
            onTimeChanged(newTime);
          },
          child: CustomPaint(
            size: Size(dialSize, dialSize),
            painter: _TimeDialPainter(currentTime, maxTime, radius, angle),
          ),
        );
      },
    );
  }
}

class _TimeDialPainter extends CustomPainter {
  final double currentTime;
  final int maxTime;
  final double radius;
  final double angle;

  _TimeDialPainter(this.currentTime, this.maxTime, this.radius, this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Gradient background
    final bgRect = Rect.fromCircle(center: center, radius: radius);
    final gradient = RadialGradient(
      colors: [
        Colors.white.withAlpha((255 * 0.15).round()),
        Colors.white.withAlpha((255 * 0.1).round()),
      ],
    );
    final bgPaint = Paint()
      ..shader = gradient.createShader(bgRect)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Outer glow
    final outerGlowPaint = Paint()
      ..color = AppTheme.accentLight.withAlpha((255 * 0.1).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius - 4, outerGlowPaint);

    // Outer border
    final borderPaint = Paint()
      ..color = Colors.white.withAlpha((255 * 0.4).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius, borderPaint);

    // Inner circle
    final innerRadius = radius * 0.8;
    final innerCirclePaint = Paint()
      ..color = Colors.white.withAlpha((255 * 0.2).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, innerRadius, innerCirclePaint);

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    
    // Themed tick marks
    final tickPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5;
    final smallTickPaint = Paint()
      ..color = Colors.white.withAlpha((255 * 0.6).round())
      ..strokeWidth = 1.5;

    for (int i = 0; i <= maxTime; i++) {
      final markAngle = (i / maxTime) * 2 * math.pi - (math.pi / 2);
      final isMajorTick = i % 5 == 0;
      final tickStartRadius = isMajorTick ? radius * 0.85 : radius * 0.90;
      final tickEndRadius = radius * 0.95;

      if (i % (isMajorTick ? 1 : 2) == 0) {  // Draw fewer minor ticks
        final startX = center.dx + tickStartRadius * math.cos(markAngle);
        final startY = center.dy + tickStartRadius * math.sin(markAngle);
        final endX = center.dx + tickEndRadius * math.cos(markAngle);
        final endY = center.dy + tickEndRadius * math.sin(markAngle);

        canvas.drawLine(Offset(startX, startY), Offset(endX, endY), isMajorTick ? tickPaint : smallTickPaint);
      }

      if (isMajorTick && i != 0) {
        final displayNumber = i == maxTime ? 0 : i;
        textPainter.text = TextSpan(
          text: displayNumber.toString(),
          style: TextStyle(
            color: Colors.white.withAlpha((255 * 0.9).round()),
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
        );
        textPainter.layout();
        
        final textRadius = radius * 0.7;
        final textX = center.dx + textRadius * math.cos(markAngle) - textPainter.width / 2;
        final textY = center.dy + textRadius * math.sin(markAngle) - textPainter.height / 2;
        textPainter.paint(canvas, Offset(textX, textY));
      }
    }

    // Themed hand/pointer with gradient
    final handLength = radius * 0.75;
    final handStart = center;
    final handEnd = Offset(
      center.dx + handLength * math.cos(angle),
      center.dy + handLength * math.sin(angle),
    );

    final handGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        AppTheme.accent,
        AppTheme.accentLight,
      ],
    );
    final handPaint = Paint()
      ..shader = handGradient.createShader(Rect.fromPoints(handStart, handEnd))
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    // Hand glow effect
    final glowPaint = Paint()
      ..color = AppTheme.accentLight.withAlpha((255 * 0.3).round())
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(handStart, handEnd, glowPaint);
    canvas.drawLine(handStart, handEnd, handPaint);

    // Center dot with gradient
    final centerGradient = RadialGradient(
      colors: [
        AppTheme.accentLight,
        AppTheme.accent,
      ],
    );
    final centerDotPaint = Paint()
      ..shader = centerGradient.createShader(Rect.fromCircle(center: center, radius: 8))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 8, centerDotPaint);

    // Center dot border
    final centerDotBorderPaint = Paint()
      ..color = Colors.white.withAlpha((255 * 0.4).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, 8, centerDotBorderPaint);
  }

  @override
  bool shouldRepaint(_TimeDialPainter oldDelegate) {
    return oldDelegate.currentTime != currentTime || 
           oldDelegate.angle != angle || 
           oldDelegate.maxTime != maxTime || 
           oldDelegate.radius != radius;
  }
} 