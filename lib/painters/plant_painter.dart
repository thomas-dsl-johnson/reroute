import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../plant_selection_page.dart'; // Adjusted import path

class PlantPainter extends CustomPainter {
  final double growthProgress;
  final PlantType plantType;
  final bool isCompleted;

  PlantPainter(this.growthProgress, this.plantType, this.isCompleted);

  @override
  void paint(Canvas canvas, Size size) {
    
    // Cute terracotta pot
    final potPaint = Paint()
      ..color = const Color(0xFFB85450)
      ..style = PaintingStyle.fill;
    
    final potShadowPaint = Paint()
      ..color = const Color(0xFF8B4037)
      ..style = PaintingStyle.fill;
    
    // Pot shadow
    final potShadowRect = RRect.fromLTRBR(
      size.width * 0.18, size.height * 0.72,
      size.width * 0.82, size.height * 1.02,
      const Radius.circular(15),
    );
    canvas.drawRRect(potShadowRect, potShadowPaint);
    
    // Main pot
    final potRect = RRect.fromLTRBR(
      size.width * 0.2, size.height * 0.7,
      size.width * 0.8, size.height,
      const Radius.circular(12),
    );
    canvas.drawRRect(potRect, potPaint);
    
    // Pot rim
    final rimPaint = Paint()
      ..color = const Color(0xFFD4625E)
      ..style = PaintingStyle.fill;
    
    final rimRect = RRect.fromLTRBR(
      size.width * 0.18, size.height * 0.7,
      size.width * 0.82, size.height * 0.74,
      const Radius.circular(8),
    );
    canvas.drawRRect(rimRect, rimPaint);
    
    // Rich soil
    final soilPaint = Paint()
      ..color = const Color(0xFF4A3728)
      ..style = PaintingStyle.fill;
    
    final soilRect = RRect.fromLTRBR(
      size.width * 0.25, size.height * 0.74,
      size.width * 0.75, size.height * 0.94,
      const Radius.circular(8),
    );
    canvas.drawRRect(soilRect, soilPaint);
    
    // If not completed, just show empty soil bed
    if (!isCompleted || growthProgress <= 0) return;
    
    // Draw the selected plant type
    switch (plantType) {
      case PlantType.thyme:
        _drawThymePlant(canvas, size);
        break;
      case PlantType.sunflower:
        _drawSunflowerPlant(canvas, size);
        break;
      case PlantType.bonsai:
        _drawBonsaiPlant(canvas, size);
        break;
      case PlantType.cactus:
        _drawCactusPlant(canvas, size);
        break;
      case PlantType.rose:
        _drawRosePlant(canvas, size);
        break;
      case PlantType.lavender:
        _drawLavenderPlant(canvas, size);
        break;
      case PlantType.basil:
        _drawBasilPlant(canvas, size);
        break;
      case PlantType.mint:
        _drawMintPlant(canvas, size);
        break;
      case PlantType.oakTree:
        _drawOakTreePlant(canvas, size);
        break;
      case PlantType.cherryTree:
        _drawCherryTreePlant(canvas, size);
        break;
    }
  }

  void _drawThymePlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    final random = math.Random(42);
    final animTime = growthProgress * 2 * math.pi;
    
    final sprigPositions = [
      {'x': 0.5, 'height': 0.35, 'angle': 0.0},
      {'x': 0.45, 'height': 0.28, 'angle': -0.3},
      {'x': 0.55, 'height': 0.30, 'angle': 0.2},
      {'x': 0.42, 'height': 0.22, 'angle': -0.1},
      {'x': 0.58, 'height': 0.25, 'angle': 0.4},
      {'x': 0.48, 'height': 0.26, 'angle': -0.2},
      {'x': 0.52, 'height': 0.28, 'angle': 0.1},
      {'x': 0.40, 'height': 0.20, 'angle': -0.4},
      {'x': 0.60, 'height': 0.23, 'angle': 0.3},
    ];
    
    for (int sprigIndex = 0; sprigIndex < sprigPositions.length; sprigIndex++) {
      final sprig = sprigPositions[sprigIndex];
      final sprigProgress = math.max(0.0, (growthProgress - sprigIndex * 0.05) * 1.5);
      if (sprigProgress <= 0) continue;
      
      _drawMagicalThymeSprig(canvas, size, sprig['x']!, sprig['height']!, sprig['angle']!, sprigProgress, random, animTime + sprigIndex * 0.5);
    }
    
    if (growthProgress > 0.8) {
      _drawAromaticThymeMist(canvas, size, animTime);
    }
  }

  void _drawSunflowerPlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
  
    final animTime = growthProgress * 2 * math.pi;
    final sway = math.sin(animTime * 0.5) * 3;
    final breathe = math.sin(animTime * 2) * 0.05 + 1.0;
  
    final stemHeight = size.height * 0.4 * growthProgress * breathe;
    final stemStart = Offset(size.width * 0.5, size.height * 0.75);
    final stemEnd = Offset(size.width * 0.5 + sway, size.height * 0.75 - stemHeight);
    
    // Gorgeous gradient stem
    final stemGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF1B4D3E),
          const Color(0xFF52B788),
          const Color(0xFF74C69D),
        ],
      ).createShader(Rect.fromPoints(stemStart, stemEnd))
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(stemStart, stemEnd, stemGradient);
    
    // Animated swaying leaves
    if (growthProgress > 0.3) {
      final leftLeafPos = Offset(stemEnd.dx - 15 + sway * 0.5, stemEnd.dy + 40);
      final rightLeafPos = Offset(stemEnd.dx + 15 + sway * 0.3, stemEnd.dy + 60);
      _drawGlowingSunflowerLeaf(canvas, leftLeafPos, -0.5 + sway * 0.01, growthProgress, animTime);
      _drawGlowingSunflowerLeaf(canvas, rightLeafPos, 0.5 + sway * 0.01, growthProgress, animTime + 1);
    }
    
    // Magnificent animated sunflower head
    if (growthProgress > 0.7) {
      final headProgress = (growthProgress - 0.7) * 3.33;
      _drawMagicalSunflowerHead(canvas, stemEnd, headProgress, animTime);
    }
    
    // Golden sparkles around the sunflower
    if (growthProgress > 0.9) {
      _drawSparkles(canvas, size, animTime, const Color(0xFFFFD700));
    }
  }

  void _drawBonsaiPlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final breathe = math.sin(animTime * 1.5) * 0.03 + 1.0;
    final gentleSway = math.sin(animTime * 0.3) * 1;
    
    final stemHeight = size.height * 0.35 * growthProgress * breathe;
    final stemStart = Offset(size.width * 0.5, size.height * 0.75);
    final stemEnd = Offset(size.width * 0.5 + gentleSway, size.height * 0.75 - stemHeight);
    
    // Artistic gradient trunk
    final trunkGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF3E2723),
          const Color(0xFF8B4513),
          const Color(0xFFA1887F),
        ],
      ).createShader(Rect.fromPoints(stemStart, stemEnd))
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(stemStart, stemEnd, trunkGradient);
    
    // Zen-like animated branches
    if (growthProgress > 0.4) {
      _drawZenBonsaiBranch(canvas, stemEnd, -0.7 + gentleSway * 0.01, 0.25, growthProgress, animTime);
      _drawZenBonsaiBranch(canvas, stemEnd, 0.7 + gentleSway * 0.01, 0.2, growthProgress, animTime + 1);
      _drawZenBonsaiBranch(canvas, Offset(stemEnd.dx, stemEnd.dy + 20), -0.3, 0.15, growthProgress, animTime + 2);
    }
    
    // Floating zen leaves
    if (growthProgress > 0.8) {
      _drawFloatingZenLeaves(canvas, size, animTime);
    }
  }

  void _drawCactusPlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final breathe = math.sin(animTime * 1.8) * 0.04 + 1.0;
    final random = math.Random(789);
    final mainHeight = size.height * 0.4 * growthProgress * breathe;
    final centerX = size.width * 0.5;
    final baseY = size.height * 0.75;
    
    // Gorgeous gradient cactus body
    final cactusRect = RRect.fromLTRBR(
      centerX - 18, baseY - mainHeight,
      centerX + 18, baseY,
      const Radius.circular(18),
    );
    
    final cactusGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF66BB6A),
          const Color(0xFF43A047),
          const Color(0xFF2E7D32),
        ],
      ).createShader(cactusRect.outerRect)
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(cactusRect, cactusGradient);
    
    // Animated cactus arms with breathing
    if (growthProgress > 0.5) {
      final armBreathe = math.sin(animTime * 2.5) * 0.05 + 1.0;
      _drawMagicalCactusArm(canvas, Offset(centerX - 18, baseY - mainHeight * 0.6), -1, growthProgress, armBreathe, animTime);
      _drawMagicalCactusArm(canvas, Offset(centerX + 18, baseY - mainHeight * 0.4), 1, growthProgress, armBreathe, animTime + 1);
    }
    
    // Magical blooming flower on top
    if (growthProgress > 0.8) {
      _drawMagicalCactusFlower(canvas, Offset(centerX, baseY - mainHeight), growthProgress, animTime);
    }
    
    // Sparkling spines
    _drawSparklingCactusSpines(canvas, cactusRect, random, animTime);
    
    // Desert sparkles
    if (growthProgress > 0.9) {
      _drawSparkles(canvas, size, animTime, const Color(0xFF43A047));
    }
  }





  // New gorgeous animated plant drawing methods
  void _drawMagicalThymeSprig(Canvas canvas, Size size, double xPos, double maxHeight, double baseAngle, double progress, math.Random random, double animTime) {
    final sway = math.sin(animTime * 0.8) * 3 * progress;
    final breathe = math.sin(animTime * 2.5) * 0.05 + 1.0;

    final stemHeight = size.height * maxHeight * progress * breathe;
    final stemStart = Offset(size.width * xPos, size.height * 0.75);
    final stemEnd = Offset(
      stemStart.dx + stemHeight * math.sin(baseAngle) + sway,
      stemStart.dy - stemHeight * math.cos(baseAngle)
    );

    final stemGradient = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFF1B5E20), const Color(0xFF2D5A41)],
      ).createShader(Rect.fromPoints(stemStart, stemEnd))
      ..strokeWidth = 2.0 + random.nextDouble() * 0.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(stemStart, stemEnd, stemGradient);
    
    final leafColors = [
      const Color(0xFF52B788),
      const Color(0xFF74C69D),
      const Color(0xFF40916C),
    ];

    for (int i = 1; i <= 6; i++) {
      final t = i / 7.0;
      if (progress < t) continue;
      
      final leafCenter = Offset.lerp(stemStart, stemEnd, t)!;
      final leafSway = math.sin(animTime * 3 + i) * 2;

      _drawThymeLeafPair(canvas, leafCenter, baseAngle, progress, random, animTime + i, leafSway, leafColors);
    }
  }

  void _drawThymeLeafPair(Canvas canvas, Offset center, double angle, double progress, math.Random random, double animTime, double sway, List<Color> colors) {
    final leafBreathe = math.sin(animTime) * 0.3 + 1.0;
    final leafSize = (1.5 + random.nextDouble() * 0.5) * leafBreathe * progress;
    final leafColor = colors[random.nextInt(colors.length)];

    final leafPaint = Paint()
      ..color = leafColor.withAlpha(200)
      ..style = PaintingStyle.fill;
    
    // Left leaf
    final leftAngle = angle - math.pi / 2;
    final leftPos = Offset(
      center.dx + (4 + sway) * math.cos(leftAngle),
      center.dy + (4 + sway) * math.sin(leftAngle),
    );
    canvas.drawOval(Rect.fromCenter(center: leftPos, width: leafSize, height: leafSize * 2), leafPaint);

    // Right leaf
    final rightAngle = angle + math.pi / 2;
    final rightPos = Offset(
      center.dx + (4 + sway) * math.cos(rightAngle),
      center.dy + (4 + sway) * math.sin(rightAngle),
    );
    canvas.drawOval(Rect.fromCenter(center: rightPos, width: leafSize, height: leafSize * 2), leafPaint);
  }

  void _drawAromaticThymeMist(Canvas canvas, Size size, double animTime) {
    final mistParticles = [
      {'x': 0.3, 'y': 0.5, 'phase': 0.0},
      {'x': 0.7, 'y': 0.4, 'phase': 1.5},
      {'x': 0.5, 'y': 0.6, 'phase': 3.0},
    ];
    
    for (final particle in mistParticles) {
      final x = size.width * particle['x']! + math.sin(animTime * 1.5 + particle['phase']!) * 10;
      final y = size.height * particle['y']! - (animTime * 0.5 + particle['phase']! * 5) % (size.height * 0.3);
      final alpha = math.max(0.0, (math.sin(animTime * 2 + particle['phase']!) * 0.5 + 0.5) * 80);
      
      final mistPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF74C69D).withAlpha(alpha.round()),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset(x, y), radius: 15));
      
      canvas.drawCircle(Offset(x, y), 15, mistPaint);
    }
  }
  
  void _drawRosePlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final breathe = math.sin(animTime * 2) * 0.02 + 1.0;
    
    final stemHeight = size.height * 0.4 * growthProgress * breathe;
    final stemStart = Offset(size.width * 0.5, size.height * 0.75);
    final stemEnd = Offset(size.width * 0.5, size.height * 0.75 - stemHeight);
    
    // Elegant thorny stem with gradient
    final stemGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF1B4D3E),
          const Color(0xFF52B788),
        ],
      ).createShader(Rect.fromPoints(stemStart, stemEnd))
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(stemStart, stemEnd, stemGradient);
    
    // Animated leaves
    if (growthProgress > 0.3) {
      _drawAnimatedLeaves(canvas, stemStart, stemEnd, growthProgress);
    }
    
    // Gorgeous rose bloom with pulsing animation
    if (growthProgress > 0.6) {
      final bloomProgress = (growthProgress - 0.6) * 2.5;
      final pulseBreathe = math.sin(animTime * 3) * 0.1 + 1.0;
      _drawMagicalRoseBloom(canvas, stemEnd, bloomProgress * pulseBreathe, animTime);
    }
    
    // Sparkling effects
    if (growthProgress > 0.8) {
      _drawSparkles(canvas, size, animTime, const Color(0xFFE91E63));
    }
  }

  void _drawLavenderPlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final random = math.Random(123);
    
    for (int i = 0; i < 5; i++) {
      final sway = math.sin(animTime + i * 0.5) * 2;
      final stemX = size.width * (0.4 + i * 0.05) + sway;
      final stemHeight = size.height * (0.3 + random.nextDouble() * 0.1) * growthProgress;
      final stemStart = Offset(stemX, size.height * 0.75);
      final stemEnd = Offset(stemX, size.height * 0.75 - stemHeight);
      
      // Gradient stem
      final stemGradient = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFF1B4D3E),
            const Color(0xFF66BB6A),
          ],
        ).createShader(Rect.fromPoints(stemStart, stemEnd))
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(stemStart, stemEnd, stemGradient);
      
      if (growthProgress > 0.5) {
        _drawMagicalLavenderSpike(canvas, stemEnd, growthProgress, animTime + i);
      }
    }
    
    // Floating lavender scent particles
    if (growthProgress > 0.7) {
      _drawScentParticles(canvas, size, animTime, const Color(0xFF9C27B0));
    }
  }

  void _drawBasilPlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final breathe = math.sin(animTime * 1.6) * 0.03 + 1.0;
    final gentleSway = math.sin(animTime * 0.4) * 1.2;
    
    final stemHeight = size.height * 0.35 * growthProgress * breathe;
    final stemStart = Offset(size.width * 0.5, size.height * 0.75);
    final stemEnd = Offset(size.width * 0.5 + gentleSway, size.height * 0.75 - stemHeight);
    
    // Elegant gradient stem
    final stemGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF1B5E20),
          const Color(0xFF2D5A41),
          const Color(0xFF388E3C),
        ],
      ).createShader(Rect.fromPoints(stemStart, stemEnd))
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(stemStart, stemEnd, stemGradient);
    
    // Gorgeous dancing basil leaves
    if (growthProgress > 0.3) {
      for (int i = 1; i <= 4; i++) {
        final leafY = stemStart.dy - (stemHeight * i / 5);
        final leafSway = math.sin(animTime * 2 + i) * 2;
        _drawMagicalBasilLeaf(canvas, Offset(stemEnd.dx - 12 + leafSway, leafY), -0.3, growthProgress, animTime + i);
        _drawMagicalBasilLeaf(canvas, Offset(stemEnd.dx + 12 + leafSway, leafY), 0.3, growthProgress, animTime + i + 1);
      }
    }
    
    // Aromatic sparkles
    if (growthProgress > 0.8) {
      _drawBasilAroma(canvas, size, animTime);
    }
  }

  void _drawMintPlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final breathe = math.sin(animTime * 1.4) * 0.03 + 1.0;
    final gentleSway = math.sin(animTime * 0.5) * 1.5;
    
    final stemHeight = size.height * 0.38 * growthProgress * breathe;
    final stemStart = Offset(size.width * 0.5, size.height * 0.75);
    final stemEnd = Offset(size.width * 0.5 + gentleSway, size.height * 0.75 - stemHeight);
    
    // Elegant mint green gradient stem
    final stemGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF1B5E20),
          const Color(0xFF26A69A),
          const Color(0xFF4DB6AC),
        ],
      ).createShader(Rect.fromPoints(stemStart, stemEnd))
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(stemStart, stemEnd, stemGradient);
    
    // Serrated mint leaves with animation
    if (growthProgress > 0.3) {
      for (int i = 1; i <= 4; i++) {
        final leafY = stemStart.dy - (stemHeight * i / 5);
        final leafDance = math.sin(animTime * 2.5 + i) * 2.5;
        _drawMagicalMintLeaf(canvas, Offset(stemEnd.dx - 14 + leafDance, leafY), -0.3, growthProgress, animTime + i);
        _drawMagicalMintLeaf(canvas, Offset(stemEnd.dx + 14 + leafDance, leafY), 0.3, growthProgress, animTime + i + 1.5);
      }
    }
    
    // Magical mint flowers
    if (growthProgress > 0.7) {
      final centerX = size.width * 0.5 + gentleSway;
      final topY = size.height * 0.75 - stemHeight;
      
      _drawMagicalMintFlowers(canvas, Offset(centerX, topY), growthProgress, animTime);
    }
    
    // Fresh mint sparkles
    if (growthProgress > 0.8) {
      _drawMintSparkles(canvas, size, animTime);
    }
  }

  void _drawOakTreePlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final breathe = math.sin(animTime * 0.8) * 0.02 + 1.0;
    final majestySway = math.sin(animTime * 0.2) * 0.8;
    
    final trunkHeight = size.height * 0.4 * growthProgress * breathe;
    final trunkStart = Offset(size.width * 0.5, size.height * 0.75);
    final trunkEnd = Offset(size.width * 0.5 + majestySway, size.height * 0.75 - trunkHeight);
    
    // Majestic gradient trunk with texture
    final trunkGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF3E2723),
          const Color(0xFF8B4513),
          const Color(0xFFA1887F),
        ],
      ).createShader(Rect.fromPoints(trunkStart, trunkEnd))
      ..strokeWidth = 7.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(trunkStart, trunkEnd, trunkGradient);
    
    // Add bark texture
    _drawBarkTexture(canvas, trunkStart, trunkEnd, animTime);
    
    if (growthProgress > 0.4) {
      _drawMajesticOakCanopy(canvas, trunkEnd, growthProgress, animTime);
    }
    
    // Falling autumn leaves
    if (growthProgress > 0.8) {
      _drawFallingLeaves(canvas, size, animTime);
    }
  }

  void _drawCherryTreePlant(Canvas canvas, Size size) {
    if (growthProgress <= 0) return;
    
    final animTime = growthProgress * 2 * math.pi;
    final breathe = math.sin(animTime * 1.2) * 0.03 + 1.0;
    final gentleSway = math.sin(animTime * 0.3) * 1.2;
    
    final trunkHeight = size.height * 0.35 * growthProgress * breathe;
    final trunkStart = Offset(size.width * 0.5, size.height * 0.75);
    final trunkEnd = Offset(size.width * 0.5 + gentleSway, size.height * 0.75 - trunkHeight);
    
    // Elegant cherry tree trunk
    final trunkGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF3E2723),
          const Color(0xFF6D4C41),
          const Color(0xFF8D6E63),
        ],
      ).createShader(Rect.fromPoints(trunkStart, trunkEnd))
      ..strokeWidth = 5.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(trunkStart, trunkEnd, trunkGradient);
    
    if (growthProgress > 0.5) {
      _drawMagicalCherryBlossoms(canvas, trunkEnd, growthProgress, animTime);
    }
    
    // Floating petals in the breeze
    if (growthProgress > 0.8) {
      _drawFloatingCherryPetals(canvas, size, animTime);
    }
  }





  // Beautiful animation methods
  void _drawAnimatedLeaves(Canvas canvas, Offset stemStart, Offset stemEnd, double progress) {
    final animTime = progress * 2 * math.pi;
    final leafPositions = [0.3, 0.5, 0.7];
    
    for (int i = 0; i < leafPositions.length; i++) {
      final t = leafPositions[i];
      final leafCenter = Offset.lerp(stemStart, stemEnd, t)!;
      final sway = math.sin(animTime + i) * 3;
      final leafPos = Offset(leafCenter.dx + sway, leafCenter.dy);
      
      _drawMagicalLeaf(canvas, leafPos, progress, i);
    }
  }

  void _drawMagicalLeaf(Canvas canvas, Offset center, double progress, int index) {
    final leafPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF66BB6A),
          const Color(0xFF2E7D32),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 10))
      ..style = PaintingStyle.fill;
    
    final leafPath = Path();
    leafPath.addOval(Rect.fromCenter(center: center, width: 8, height: 12));
    canvas.drawPath(leafPath, leafPaint);
    
    // Leaf highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha(60)
      ..style = PaintingStyle.fill;
    leafPath.reset();
    leafPath.addOval(Rect.fromCenter(center: Offset(center.dx - 1, center.dy - 2), width: 3, height: 6));
    canvas.drawPath(leafPath, highlightPaint);
  }

  void _drawMagicalRoseBloom(Canvas canvas, Offset center, double progress, double animTime) {
    final colors = [
      const Color(0xFFE91E63),
      const Color(0xFFC2185B),
      const Color(0xFFAD1457),
    ];
    
    // Multiple petal layers with rotation animation
    for (int layer = 0; layer < 4; layer++) {
      final layerRadius = (20 - layer * 3) * progress;
      final rotation = animTime * 0.1 + layer * 0.5;
      
      for (int i = 0; i < 8; i++) {
        final angle = (i / 8.0) * 2 * math.pi + rotation;
        final petalPos = Offset(
          center.dx + layerRadius * math.cos(angle) * 0.8,
          center.dy + layerRadius * math.sin(angle) * 0.8,
        );
        
        _drawGlowingPetal(canvas, petalPos, layerRadius * 0.4, colors[layer % colors.length], progress);
      }
    }
    
    // Center with golden glow
    final centerGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD700),
          const Color(0xFFFFB700),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 8))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6 * progress, centerGlow);
  }

  void _drawGlowingPetal(Canvas canvas, Offset center, double radius, Color color, double progress) {
    // Outer glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withAlpha(80),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 2))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 1.5, glowPaint);
    
    // Petal body
    final petalPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withAlpha(200),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, petalPaint);
    
    // Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha((60 * progress).round())
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx - radius * 0.3, center.dy - radius * 0.3), radius * 0.3, highlightPaint);
  }

  void _drawSparkles(Canvas canvas, Size size, double animTime, Color color) {
    final sparklePositions = [
      {'x': 0.2, 'y': 0.3, 'phase': 0.0},
      {'x': 0.8, 'y': 0.4, 'phase': 1.0},
      {'x': 0.3, 'y': 0.6, 'phase': 2.0},
      {'x': 0.7, 'y': 0.2, 'phase': 3.0},
      {'x': 0.5, 'y': 0.8, 'phase': 4.0},
    ];
    
    for (final sparkle in sparklePositions) {
      final x = size.width * sparkle['x']!;
      final y = size.height * sparkle['y']!;
      final phase = sparkle['phase']!;
      
      final opacity = (math.sin(animTime * 2 + phase) * 0.5 + 0.5) * 0.8;
      final sparkleSize = 2 + math.sin(animTime * 3 + phase) * 1;
      
      final sparklePaint = Paint()
        ..color = color.withAlpha((255 * opacity).round())
        ..style = PaintingStyle.fill;
      
      // Draw star sparkle
      _drawStar(canvas, Offset(x, y), sparkleSize, sparklePaint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final angle = (i * 2 * math.pi / 5) - math.pi / 2;
      final outerRadius = size;
      final innerRadius = size * 0.4;
      
      if (i == 0) {
        path.moveTo(
          center.dx + outerRadius * math.cos(angle),
          center.dy + outerRadius * math.sin(angle),
        );
      } else {
        path.lineTo(
          center.dx + outerRadius * math.cos(angle),
          center.dy + outerRadius * math.sin(angle),
        );
      }
      
      final innerAngle = angle + math.pi / 5;
      path.lineTo(
        center.dx + innerRadius * math.cos(innerAngle),
        center.dy + innerRadius * math.sin(innerAngle),
      );
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawMagicalLavenderSpike(Canvas canvas, Offset base, double progress, double animTime) {
    // Glowing purple flowers with breathing animation
    final breathe = math.sin(animTime * 2) * 0.1 + 1.0;
    
    for (int i = 0; i < 10; i++) {
      final y = base.dy - i * 4 * progress;
      final flowerSize = (2.0 + math.sin(animTime * 3 + i * 0.5) * 0.5) * breathe;
      
      // Outer glow
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF9C27B0).withAlpha(100),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset(base.dx, y), radius: flowerSize * 2))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(base.dx, y), flowerSize * 2, glowPaint);
      
      // Flower body
      final flowerPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF9C27B0),
            const Color(0xFF7B1FA2),
          ],
        ).createShader(Rect.fromCircle(center: Offset(base.dx, y), radius: flowerSize))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(base.dx, y), flowerSize, flowerPaint);
      
      // Tiny highlight
      final highlightPaint = Paint()
        ..color = Colors.white.withAlpha(120)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(base.dx - 0.5, y - 0.5), flowerSize * 0.3, highlightPaint);
    }
  }

  void _drawScentParticles(Canvas canvas, Size size, double animTime, Color color) {
    final particles = [
      {'x': 0.3, 'y': 0.4, 'phase': 0.0, 'speed': 1.0},
      {'x': 0.7, 'y': 0.5, 'phase': 1.5, 'speed': 0.8},
      {'x': 0.5, 'y': 0.3, 'phase': 3.0, 'speed': 1.2},
      {'x': 0.4, 'y': 0.6, 'phase': 4.5, 'speed': 0.9},
    ];
    
    for (final particle in particles) {
      final baseX = size.width * particle['x']!;
      final baseY = size.height * particle['y']!;
      final phase = particle['phase']!;
      final speed = particle['speed']!;
      
      final floatY = baseY - (animTime * speed * 20) % (size.height * 0.4);
      final sway = math.sin(animTime * 2 + phase) * 8;
      final opacity = math.max(0.0, 1.0 - ((baseY - floatY) / (size.height * 0.4))) * 0.6;
      
      final particlePaint = Paint()
        ..color = color.withAlpha((255 * opacity).round())
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(Offset(baseX + sway, floatY), 1.5, particlePaint);
    }
  }

  void _drawGlowingSunflowerLeaf(Canvas canvas, Offset position, double angle, double progress, double animTime) {
    final breathe = math.sin(animTime * 2) * 0.1 + 1.0;
    final leafSize = 25 * progress * breathe;
    
    // Outer glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF66BB6A).withAlpha(60),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: position, radius: leafSize * 1.5))
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: position, width: leafSize * 2, height: leafSize * 1.3),
      glowPaint,
    );
    
    // Main leaf body with gradient
    final leafGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF66BB6A),
          const Color(0xFF2E7D32),
          const Color(0xFF1B5E20),
        ],
      ).createShader(Rect.fromCenter(center: position, width: leafSize, height: leafSize * 0.7))
      ..style = PaintingStyle.fill;
    
    final leafPath = Path();
    final tipX = position.dx + leafSize * math.cos(angle);
    final tipY = position.dy + leafSize * math.sin(angle);
    
    leafPath.moveTo(position.dx, position.dy);
    leafPath.quadraticBezierTo(
      position.dx + (leafSize * 0.7) * math.cos(angle - 0.5),
      position.dy + (leafSize * 0.7) * math.sin(angle - 0.5),
      tipX, tipY
    );
    leafPath.quadraticBezierTo(
      position.dx + (leafSize * 0.7) * math.cos(angle + 0.5),
      position.dy + (leafSize * 0.7) * math.sin(angle + 0.5),
      position.dx, position.dy
    );
    
    canvas.drawPath(leafPath, leafGradient);
    
    // Leaf vein highlight
    final veinPaint = Paint()
      ..color = Colors.white.withAlpha(40)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(position, Offset(tipX * 0.8 + position.dx * 0.2, tipY * 0.8 + position.dy * 0.2), veinPaint);
  }

  void _drawMagicalSunflowerHead(Canvas canvas, Offset center, double progress, double animTime) {
    final headRadius = 30 * progress;
    final rotation = animTime * 0.05; // Gentle rotation to follow the sun
    
    // Outer golden glow
    final outerGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD700).withAlpha(80),
          const Color(0xFFFFB700).withAlpha(40),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: headRadius * 2))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, headRadius * 1.8, outerGlowPaint);
    
    // Animated petals with breathing effect
    final breathe = math.sin(animTime * 2) * 0.1 + 1.0;
    for (int i = 0; i < 16; i++) {
      final angle = (i / 16.0) * 2 * math.pi + rotation;
      final petalLength = headRadius * (0.8 + math.sin(animTime * 3 + i * 0.3) * 0.2) * breathe;
      final petalPos = Offset(
        center.dx + petalLength * math.cos(angle),
        center.dy + petalLength * math.sin(angle),
      );
      
      _drawGoldenPetal(canvas, center, petalPos, headRadius * 0.3, progress);
    }
    
    // Center disk with seed pattern
    _drawSunflowerCenter(canvas, center, headRadius * 0.6, animTime, progress);
  }

  void _drawGoldenPetal(Canvas canvas, Offset stemPoint, Offset tipPoint, double width, double progress) {
    final petalGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFFD700),
          const Color(0xFFFFB700),
          const Color(0xFFF57F17),
        ],
      ).createShader(Rect.fromPoints(stemPoint, tipPoint))
      ..style = PaintingStyle.fill;
    
    final petalPath = Path();
    petalPath.moveTo(stemPoint.dx, stemPoint.dy);
    
    final midPoint = Offset.lerp(stemPoint, tipPoint, 0.7)!;
    petalPath.quadraticBezierTo(
      midPoint.dx - width/2, midPoint.dy,
      tipPoint.dx, tipPoint.dy
    );
    petalPath.quadraticBezierTo(
      midPoint.dx + width/2, midPoint.dy,
      stemPoint.dx, stemPoint.dy
    );
    
    canvas.drawPath(petalPath, petalGradient);
    
    // Petal highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha((60 * progress).round())
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.lerp(stemPoint, tipPoint, 0.4)!, width: width * 0.3, height: width * 0.1),
      highlightPaint,
    );
  }

  void _drawSunflowerCenter(Canvas canvas, Offset center, double radius, double animTime, double progress) {
    // Brown center with spiral seed pattern
    final centerGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF3E2723),
          const Color(0xFF5D4037),
          const Color(0xFF8D6E63),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, centerGradient);
    
    // Animated spiral seed pattern
    final seedPaint = Paint()
      ..color = const Color(0xFF2E2E2E)
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < 30; i++) {
      final spiralAngle = i * 0.618 * 2 * math.pi + animTime * 0.2; // Golden ratio spiral
      final spiralRadius = (i / 30.0) * radius * 0.8;
      final seedPos = Offset(
        center.dx + spiralRadius * math.cos(spiralAngle),
        center.dy + spiralRadius * math.sin(spiralAngle),
      );
      
      final seedSize = 1.5 + math.sin(animTime * 4 + i * 0.2) * 0.3;
      canvas.drawCircle(seedPos, seedSize * progress, seedPaint);
    }
  }

  // Gorgeous Bonsai methods
  void _drawZenBonsaiBranch(Canvas canvas, Offset start, double angle, double length, double progress, double animTime) {
    final branchBreathe = math.sin(animTime * 1.5) * 0.05 + 1.0;
    final branchGradient = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF8B4513),
          const Color(0xFFA1887F),
        ],
      ).createShader(Rect.fromCircle(center: start, radius: 50))
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final branchLength = length * 80 * progress * branchBreathe;
    final end = Offset(
      start.dx + branchLength * math.cos(angle),
      start.dy + branchLength * math.sin(angle),
    );
    
    canvas.drawLine(start, end, branchGradient);
    
    // Magical leaf clusters with glow
    _drawMagicalLeafCluster(canvas, end, progress, animTime);
  }

  void _drawMagicalLeafCluster(Canvas canvas, Offset center, double progress, double animTime) {
    final leafColors = [
      const Color(0xFF2E7D32),
      const Color(0xFF388E3C),
      const Color(0xFF43A047),
    ];
    
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + animTime * 0.2;
      final leafBreathe = math.sin(animTime * 3 + i * 0.5) * 0.3 + 1.0;
      final leafPos = Offset(
        center.dx + 8 * math.cos(angle) * leafBreathe,
        center.dy + 8 * math.sin(angle) * leafBreathe,
      );
      
      // Leaf glow
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            leafColors[i % leafColors.length].withAlpha(60),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: leafPos, radius: 6))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(leafPos, 5 * progress, glowPaint);
      
      // Leaf body
      final leafPaint = Paint()
        ..color = leafColors[i % leafColors.length]
        ..style = PaintingStyle.fill;
      canvas.drawCircle(leafPos, 3 * progress * leafBreathe, leafPaint);
    }
  }

  void _drawFloatingZenLeaves(Canvas canvas, Size size, double animTime) {
    final floatingLeaves = [
      {'x': 0.2, 'y': 0.3, 'phase': 0.0},
      {'x': 0.8, 'y': 0.4, 'phase': 2.0},
      {'x': 0.4, 'y': 0.2, 'phase': 4.0},
    ];
    
    for (final leaf in floatingLeaves) {
      final x = size.width * leaf['x']! + math.sin(animTime + leaf['phase']!) * 10;
      final y = size.height * leaf['y']! + math.cos(animTime * 0.7 + leaf['phase']!) * 5;
      
      final leafPaint = Paint()
        ..color = const Color(0xFF43A047).withAlpha(120)
        ..style = PaintingStyle.fill;
      
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 4, height: 6), leafPaint);
    }
  }

  // Magical Cactus methods
  void _drawMagicalCactusArm(Canvas canvas, Offset start, int direction, double progress, double breathe, double animTime) {
    final armLength = 25 * progress * breathe;
    final armGradient = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF66BB6A),
          const Color(0xFF43A047),
        ],
      ).createShader(Rect.fromLTRB(
        start.dx + (direction > 0 ? 0 : -armLength),
        start.dy - 8,
        start.dx + (direction > 0 ? armLength : 0),
        start.dy + 8,
      ))
      ..style = PaintingStyle.fill;
    
    final armRect = RRect.fromLTRBR(
      start.dx + (direction > 0 ? 0 : -armLength),
      start.dy - 8,
      start.dx + (direction > 0 ? armLength : 0),
      start.dy + 8,
      const Radius.circular(8),
    );
    
    canvas.drawRRect(armRect, armGradient);
    
    // Upward bend with animation
    final bendStart = Offset(start.dx + direction * armLength, start.dy);
    final bendHeight = 18 * progress * breathe;
    final bendEnd = Offset(bendStart.dx, bendStart.dy - bendHeight);
    
    final bendRect = RRect.fromLTRBR(
      bendStart.dx - 8, bendEnd.dy,
      bendStart.dx + 8, bendStart.dy,
      const Radius.circular(8),
    );
    canvas.drawRRect(bendRect, armGradient);
  }

  void _drawMagicalCactusFlower(Canvas canvas, Offset center, double progress, double animTime) {
    final flowerBreathe = math.sin(animTime * 3) * 0.2 + 1.0;
    
    // Outer glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE91E63).withAlpha(100),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 15))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 12 * progress * flowerBreathe, glowPaint);
    
    // Rotating petals
    for (int i = 0; i < 8; i++) {
      final angle = (i / 8.0) * 2 * math.pi + animTime * 0.5;
      final petalPos = Offset(
        center.dx + 8 * math.cos(angle) * flowerBreathe,
        center.dy + 8 * math.sin(angle) * flowerBreathe,
      );
      
      final petalGradient = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE91E63),
            const Color(0xFFC2185B),
          ],
        ).createShader(Rect.fromCircle(center: petalPos, radius: 4))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(petalPos, 3 * progress, petalGradient);
    }
    
    // Golden center
    final centerPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 2 * progress, centerPaint);
  }

  void _drawSparklingCactusSpines(Canvas canvas, RRect cactusBody, math.Random random, double animTime) {
    final spinePaint = Paint()
      ..color = Colors.white.withAlpha(200)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    
    // Animated spines with subtle glow
    for (int i = 0; i < 15; i++) {
      final x = cactusBody.left + random.nextDouble() * cactusBody.width;
      final y = cactusBody.top + random.nextDouble() * cactusBody.height;
      final spineGlow = math.sin(animTime * 4 + i) * 0.3 + 0.7;
      
      spinePaint.color = Colors.white.withAlpha((150 * spineGlow).round());
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 3, y - 3),
        spinePaint,
      );
    }
  }

  // Magical Basil methods
  void _drawMagicalBasilLeaf(Canvas canvas, Offset position, double angle, double progress, double animTime) {
    final leafBreathe = math.sin(animTime * 2) * 0.15 + 1.0;
    final leafSize = 10 * progress * leafBreathe;
    
    // Outer glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF66BB6A).withAlpha(80),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: position, radius: leafSize + 2))
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: position, width: leafSize + 3, height: (leafSize + 3) * 0.7),
      glowPaint,
    );
    
    // Main leaf
    final leafGradient = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF66BB6A),
          const Color(0xFF388E3C),
        ],
      ).createShader(Rect.fromCenter(center: position, width: leafSize, height: leafSize * 0.7))
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: position, width: leafSize, height: leafSize * 0.7),
      leafGradient,
    );
    
    // Leaf vein
    final veinPaint = Paint()
      ..color = const Color(0xFF2E7D32).withAlpha(120)
      ..strokeWidth = 0.5;
    canvas.drawLine(
      Offset(position.dx, position.dy - leafSize * 0.3),
      Offset(position.dx, position.dy + leafSize * 0.3),
      veinPaint,
    );
  }

  void _drawBasilAroma(Canvas canvas, Size size, double animTime) {
    final aromaParticles = [
      {'x': 0.3, 'y': 0.5, 'phase': 0.0},
      {'x': 0.7, 'y': 0.4, 'phase': 1.5},
      {'x': 0.5, 'y': 0.3, 'phase': 3.0},
    ];
    
    for (final particle in aromaParticles) {
      final x = size.width * particle['x']! + math.sin(animTime * 2 + particle['phase']!) * 8;
      final y = size.height * particle['y']! + math.cos(animTime * 1.5 + particle['phase']!) * 6;
      final alpha = (math.sin(animTime * 3 + particle['phase']!) * 0.4 + 0.6) * 120;
      
      final aromaPaint = Paint()
        ..color = const Color(0xFF66BB6A).withAlpha(alpha.round())
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(Offset(x, y), 2, aromaPaint);
    }
  }

  // Magical Mint methods
  void _drawMagicalMintLeaf(Canvas canvas, Offset position, double angle, double progress, double animTime) {
    final leafBreathe = math.sin(animTime * 2.5) * 0.12 + 1.0;
    final leafSize = 11 * progress * leafBreathe;
    
    // Mint leaf glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF26A69A).withAlpha(90),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: position, radius: leafSize + 2))
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: position, width: leafSize + 3, height: (leafSize + 3) * 0.6),
      glowPaint,
    );
    
    // Serrated mint leaf
    final leafPath = Path();
    final center = position;
    final width = leafSize;
    final height = leafSize * 0.6;
    
    // Create serrated edge
    leafPath.moveTo(center.dx - width * 0.5, center.dy);
    for (int i = 0; i < 6; i++) {
      final t = i / 5.0;
      final x = center.dx - width * 0.5 + width * t;
      final y = center.dy - height * 0.5 + (i % 2 == 0 ? -2 : 2);
      leafPath.lineTo(x, y);
    }
    leafPath.lineTo(center.dx + width * 0.5, center.dy + height * 0.5);
    leafPath.lineTo(center.dx - width * 0.5, center.dy + height * 0.5);
    leafPath.close();
    
    final leafGradient = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF4DB6AC),
          const Color(0xFF26A69A),
        ],
      ).createShader(Rect.fromCenter(center: position, width: leafSize, height: leafSize * 0.6))
      ..style = PaintingStyle.fill;
    canvas.drawPath(leafPath, leafGradient);
  }

  void _drawMagicalMintFlowers(Canvas canvas, Offset center, double progress, double animTime) {
    final flowerBreathe = math.sin(animTime * 2.5) * 0.2 + 1.0;
    
    // Flower spike
    for (int i = 0; i < 6; i++) {
      final y = center.dy - i * 3;
      final flowerPulse = math.sin(animTime * 3 + i * 0.5) * 0.3 + 1.0;
      
      final flowerGradient = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF80CBC4),
            const Color(0xFF26A69A),
          ],
        ).createShader(Rect.fromCircle(center: Offset(center.dx, y), radius: 2))
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(center.dx, y),
        1.5 * progress * flowerBreathe * flowerPulse,
        flowerGradient,
      );
    }
  }

  void _drawMintSparkles(Canvas canvas, Size size, double animTime) {
    final sparkles = [
      {'x': 0.2, 'y': 0.3, 'phase': 0.0},
      {'x': 0.8, 'y': 0.5, 'phase': 2.0},
      {'x': 0.6, 'y': 0.2, 'phase': 4.0},
    ];
    
    for (final sparkle in sparkles) {
      final x = size.width * sparkle['x']! + math.sin(animTime * 1.5 + sparkle['phase']!) * 12;
      final y = size.height * sparkle['y']! + math.cos(animTime + sparkle['phase']!) * 8;
      final twinkle = math.sin(animTime * 4 + sparkle['phase']!) * 0.5 + 0.5;
      
      final sparklePaint = Paint()
        ..color = const Color(0xFF4DB6AC).withAlpha((150 * twinkle).round())
      ..style = PaintingStyle.fill;
    
      canvas.drawCircle(Offset(x, y), 1.5, sparklePaint);
    }
  }

  // Majestic Oak Tree methods
  void _drawBarkTexture(Canvas canvas, Offset start, Offset end, double animTime) {
    final texturePaint = Paint()
      ..color = const Color(0xFF3E2723).withAlpha(80)
      ..strokeWidth = 1.0;
    
    // Animated bark lines for texture
    for (int i = 0; i < 5; i++) {
      final t = (i + 1) / 6.0;
      final pos = Offset.lerp(start, end, t)!;
      final offset = math.sin(animTime + i) * 1.5;
      canvas.drawLine(
        Offset(pos.dx - 3 + offset, pos.dy),
        Offset(pos.dx + 3 + offset, pos.dy),
        texturePaint,
      );
    }
  }

  void _drawMajesticOakCanopy(Canvas canvas, Offset trunkTop, double progress, double animTime) {
    final canopyBreathe = math.sin(animTime * 0.8) * 0.05 + 1.0;
    
    // Main canopy with gradient
    final mainCanopyGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF43A047),
          const Color(0xFF2E7D32),
          const Color(0xFF1B5E20),
        ],
      ).createShader(Rect.fromCircle(center: trunkTop, radius: 35))
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(trunkTop, 30 * progress * canopyBreathe, mainCanopyGradient);
    
    // Side canopies with subtle animation
    final leftSway = math.sin(animTime * 0.6) * 2;
    final rightSway = math.sin(animTime * 0.6 + 1) * 2;
    
    final sideCanopyGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF388E3C),
          const Color(0xFF2E7D32),
        ],
      ).createShader(Rect.fromCircle(center: trunkTop, radius: 25))
      ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
      Offset(trunkTop.dx - 15 + leftSway, trunkTop.dy + 10),
      20 * progress * canopyBreathe,
      sideCanopyGradient,
    );
    canvas.drawCircle(
      Offset(trunkTop.dx + 15 + rightSway, trunkTop.dy + 10),
      20 * progress * canopyBreathe,
      sideCanopyGradient,
    );
    
    // Twinkling light through leaves
    _drawCanopyTwinkles(canvas, trunkTop, progress, animTime);
  }

  void _drawCanopyTwinkles(Canvas canvas, Offset center, double progress, double animTime) {
    final twinklePositions = [
      {'dx': -10, 'dy': -5, 'phase': 0.0},
      {'dx': 8, 'dy': -8, 'phase': 1.5},
      {'dx': -5, 'dy': 3, 'phase': 3.0},
      {'dx': 12, 'dy': 5, 'phase': 4.5},
    ];
    
    for (final twinkle in twinklePositions) {
      final pos = Offset(center.dx + twinkle['dx']!, center.dy + twinkle['dy']!);
      final alpha = (math.sin(animTime * 2 + twinkle['phase']!) * 0.5 + 0.5) * 100;
      
      final twinklePaint = Paint()
        ..color = const Color(0xFFFFEB3B).withAlpha(alpha.round())
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(pos, 1.5 * progress, twinklePaint);
    }
  }

  void _drawFallingLeaves(Canvas canvas, Size size, double animTime) {
    final leaves = [
      {'x': 0.3, 'y': 0.2, 'phase': 0.0, 'color': const Color(0xFFFF8F00)},
      {'x': 0.7, 'y': 0.4, 'phase': 2.0, 'color': const Color(0xFFFF6F00)},
      {'x': 0.5, 'y': 0.6, 'phase': 4.0, 'color': const Color(0xFFE65100)},
    ];
    
    for (final leaf in leaves) {
      final x = size.width * (leaf['x']! as double) + math.sin(animTime + (leaf['phase']! as double)) * 15;
      final y = size.height * (leaf['y']! as double) + math.cos(animTime * 0.8 + (leaf['phase']! as double)) * 10;
      final rotation = animTime * 2 + (leaf['phase']! as double);
      
      final leafPaint = Paint()
        ..color = (leaf['color']! as Color).withAlpha(180)
        ..style = PaintingStyle.fill;
      
      canvas.save();
      canvas.translate(x.toDouble(), y.toDouble());
      canvas.rotate(rotation.toDouble());
      canvas.drawOval(const Rect.fromLTRB(-3, -5, 3, 5), leafPaint);
      canvas.restore();
    }
  }

  // Magical Cherry Tree methods
  void _drawMagicalCherryBlossoms(Canvas canvas, Offset trunkTop, double progress, double animTime) {
    final random = math.Random(456);
    final blossomBreathe = math.sin(animTime * 1.5) * 0.1 + 1.0;
    
    // Gorgeous scattered pink blossoms with glow
    for (int i = 0; i < 15; i++) {
      final x = trunkTop.dx + (random.nextDouble() - 0.5) * 60;
      final y = trunkTop.dy + (random.nextDouble() - 0.5) * 40;
      final blossomPos = Offset(x, y);
      final individualPulse = math.sin(animTime * 3 + i * 0.5) * 0.2 + 1.0;
      
      // Outer glow
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFEC407A).withAlpha(100),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: blossomPos, radius: 8))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(blossomPos, 6 * progress * blossomBreathe, glowPaint);
      
      // Main blossom
      final blossomGradient = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFCDD2),
            const Color(0xFFEC407A),
          ],
        ).createShader(Rect.fromCircle(center: blossomPos, radius: 4))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(blossomPos, 3 * progress * blossomBreathe * individualPulse, blossomGradient);
      
      // Tiny center
      final centerPaint = Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(blossomPos, 0.8 * progress, centerPaint);
    }
  }

  void _drawFloatingCherryPetals(Canvas canvas, Size size, double animTime) {
    final petals = [
      {'x': 0.2, 'y': 0.3, 'phase': 0.0},
      {'x': 0.8, 'y': 0.2, 'phase': 1.5},
      {'x': 0.4, 'y': 0.5, 'phase': 3.0},
      {'x': 0.6, 'y': 0.1, 'phase': 4.5},
      {'x': 0.9, 'y': 0.4, 'phase': 6.0},
    ];
    
    for (final petal in petals) {
      final x = size.width * petal['x']! + math.sin(animTime * 0.8 + petal['phase']!) * 20;
      final y = size.height * petal['y']! + math.cos(animTime * 0.6 + petal['phase']!) * 15;
      final rotation = animTime * 1.5 + petal['phase']!;
      final alpha = (math.sin(animTime * 2 + petal['phase']!) * 0.4 + 0.6) * 150;
      
      final petalPaint = Paint()
        ..color = const Color(0xFFEC407A).withAlpha(alpha.round())
        ..style = PaintingStyle.fill;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      // Draw petal shape
      final petalPath = Path();
      petalPath.addOval(const Rect.fromLTRB(-2, -4, 2, 4));
      canvas.drawPath(petalPath, petalPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PlantPainter oldDelegate) {
    return oldDelegate.growthProgress != growthProgress ||
           oldDelegate.plantType != plantType ||
           oldDelegate.isCompleted != isCompleted;
  }
} 