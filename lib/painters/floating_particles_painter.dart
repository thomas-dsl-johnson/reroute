import 'package:flutter/material.dart';
import 'dart:math' as math;

class FloatingParticlesPainter extends CustomPainter {
  final double animationValue;

  FloatingParticlesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final sparkleParticles = [
      _Particle(0.2, 0.3, 0.0),
      _Particle(0.8, 0.4, 0.3),
      _Particle(0.3, 0.6, 0.6),
      _Particle(0.7, 0.2, 0.2),
      _Particle(0.5, 0.8, 0.8),
      _Particle(0.1, 0.7, 0.5),
      _Particle(0.9, 0.6, 0.1),
      _Particle(0.4, 0.1, 0.7),
    ];
    
    for (final particle in sparkleParticles) {
      final adjustedTime = (animationValue + particle.offset) % 1.0;
      final opacity = math.sin(adjustedTime * math.pi);
      final currentPaint = Paint()
        ..color = Colors.white.withAlpha((255 * opacity * 0.8).round()) // Used withAlpha
        ..style = PaintingStyle.fill;
      
      final x = size.width * particle.x;
      final y = size.height * particle.y + math.sin(adjustedTime * 2 * math.pi) * 20;
      
      canvas.drawCircle(Offset(x, y), 2, currentPaint);
      
      // Draw sparkle effect
      final sparkleSize = 1 + opacity * 2;
      canvas.drawCircle(Offset(x, y), sparkleSize, currentPaint);
    }
  }

  @override
  bool shouldRepaint(FloatingParticlesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class _Particle {
  final double x;
  final double y;
  final double offset;

  _Particle(this.x, this.y, this.offset);
} 