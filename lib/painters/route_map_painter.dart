import 'package:flutter/material.dart';
import 'dart:math' as math;

class RouteMapPainter extends CustomPainter {
  final double animationValue;
  final List<Offset>? routePoints;
  final List<POIMarker>? pois;

  RouteMapPainter(this.animationValue, {this.routePoints, this.pois});

  @override
  void paint(Canvas canvas, Size size) {
    _drawMapBackground(canvas, size);
    _drawStreetGrid(canvas, size);
    _drawPOIs(canvas, size);
    _drawRoute(canvas, size);
    _drawCurrentPosition(canvas, size);
  }

  void _drawMapBackground(Canvas canvas, Size size) {
    // Clean light background that stands out from green app theme
    final backgroundPaint = Paint()
      ..color = const Color(0xFFF8F9FA); // Very light gray-white
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);
    
    // Subtle border
    final borderPaint = Paint()
      ..color = const Color(0xFFE9ECEF)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), borderPaint);
  }

  void _drawStreetGrid(Canvas canvas, Size size) {
    final streetPaint = Paint()
      ..color = const Color(0xFFE9ECEF)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final mainStreetPaint = Paint()
      ..color = const Color(0xFFDEE2E6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    // Subtle grid lines
    for (int i = 1; i < 6; i++) {
      final x = size.width * i / 6;
      final y = size.height * i / 6;
      
      // Vertical lines
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), 
                     i == 2 || i == 4 ? mainStreetPaint : streetPaint);
      
      // Horizontal lines  
      canvas.drawLine(Offset(0, y), Offset(size.width, y),
                     i == 2 || i == 4 ? mainStreetPaint : streetPaint);
    }
  }

  void _drawPOIs(Canvas canvas, Size size) {
    // Sample POIs for demonstration
    final samplePOIs = [
      POIMarker('Park', Offset(size.width * 0.15, size.height * 0.25), POIType.park),
      POIMarker('Museum', Offset(size.width * 0.75, size.height * 0.35), POIType.museum),
      POIMarker('Café', Offset(size.width * 0.45, size.height * 0.65), POIType.cafe),
      POIMarker('Station', Offset(size.width * 0.85, size.height * 0.75), POIType.transit),
    ];

    for (final poi in samplePOIs) {
      _drawPOI(canvas, poi);
    }
  }

  void _drawPOI(Canvas canvas, POIMarker poi) {
    final bgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final iconPaint = Paint()
      ..color = poi.type.color
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = poi.type.color.withValues(alpha: 0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Background circle
    canvas.drawCircle(poi.position, 12, bgPaint);
    canvas.drawCircle(poi.position, 12, borderPaint);
    
    // Icon (simplified)
    canvas.drawCircle(poi.position, 6, iconPaint);
  }

  void _drawRoute(Canvas canvas, Size size) {
    // Use real route points if provided, otherwise create demo path
    final routePath = routePoints != null 
        ? _createPathFromPoints(routePoints!, size)
        : _createRoutePath(size);
    
    // Route shadow for depth
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Main route
    final routePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF40916C), // AppTheme.primaryMedium
          const Color(0xFF52B788), // AppTheme.primaryLight
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Animated route drawing
    final pathMetric = routePath.computeMetrics().first;
    final animatedLength = pathMetric.length * animationValue;
    final animatedPath = pathMetric.extractPath(0, animatedLength);

    // Draw shadow slightly offset
    canvas.save();
    canvas.translate(1, 2);
    canvas.drawPath(animatedPath, shadowPaint);
    canvas.restore();
    
    // Draw main route
    canvas.drawPath(animatedPath, routePaint);

    // Draw start and end markers
    _drawStartEndMarkers(canvas, routePath);
  }

  Path _createRoutePath(Size size) {
    final path = Path();
    
    // Start point (bottom left area)
    final start = Offset(size.width * 0.15, size.height * 0.8);
    
    // Route through some interesting points
    final points = [
      start,
      Offset(size.width * 0.25, size.height * 0.65), // Up and right
      Offset(size.width * 0.45, size.height * 0.55), // Through POI area
      Offset(size.width * 0.6, size.height * 0.4),   // Curve upward
      Offset(size.width * 0.75, size.height * 0.25), // Near museum
      Offset(size.width * 0.85, size.height * 0.15), // End point
    ];

    path.moveTo(points[0].dx, points[0].dy);
    
    // Create smooth curves between points
    for (int i = 1; i < points.length; i++) {
      if (i == points.length - 1) {
        path.lineTo(points[i].dx, points[i].dy);
      } else {
        final current = points[i];
        final next = points[i + 1];
        final controlPoint = Offset(
          current.dx + (next.dx - current.dx) * 0.5,
          current.dy,
        );
        path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, next.dx, next.dy);
      }
    }
    
    return path;
  }

  Path _createPathFromPoints(List<Offset> points, Size size) {
    final path = Path();
    
    if (points.isEmpty) return path;
    
    debugPrint('🟢 Creating path from ${points.length} real GPS points');
    
    path.moveTo(points.first.dx, points.first.dy);
    
    // Connect all points with smooth curves
    for (int i = 1; i < points.length; i++) {
      if (i == points.length - 1) {
        // Last point - straight line
        path.lineTo(points[i].dx, points[i].dy);
      } else {
        // Smooth curve to next point
        final current = points[i];
        final next = i + 1 < points.length ? points[i + 1] : current;
        
        // Create a subtle curve
        final controlX = current.dx + (next.dx - current.dx) * 0.3;
        final controlY = current.dy + (next.dy - current.dy) * 0.3;
        
        path.quadraticBezierTo(controlX, controlY, current.dx, current.dy);
      }
    }
    
    return path;
  }

  void _drawStartEndMarkers(Canvas canvas, Path routePath) {
    final pathMetric = routePath.computeMetrics().first;
    
    // Start marker
    final startPoint = pathMetric.getTangentForOffset(0)?.position;
    if (startPoint != null) {
      _drawMarker(canvas, startPoint, const Color(0xFF40916C), Icons.home, true);
    }
    
    // End marker  
    final endPoint = pathMetric.getTangentForOffset(pathMetric.length)?.position;
    if (endPoint != null) {
      _drawMarker(canvas, endPoint, const Color(0xFFE74C3C), Icons.place, false);
    }
  }

  void _drawMarker(Canvas canvas, Offset position, Color color, IconData icon, bool isStart) {
    // Marker background
    final bgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final colorPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw marker
    canvas.drawCircle(position, 14, bgPaint);
    canvas.drawCircle(position, 14, borderPaint);
    canvas.drawCircle(position, 8, colorPaint);
  }

  void _drawCurrentPosition(Canvas canvas, Size size) {
    if (animationValue <= 0) return;
    
    final routePath = routePoints != null 
        ? _createPathFromPoints(routePoints!, size)
        : _createRoutePath(size);
    final pathMetric = routePath.computeMetrics().first;
    final currentPos = pathMetric.getTangentForOffset(pathMetric.length * animationValue)?.position;
    
    if (currentPos != null) {
      // Pulsing outer circle
      final pulseRadius = 16 + 6 * math.sin(animationValue * 8);
      final pulsePaint = Paint()
        ..color = const Color(0xFF40916C).withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      
      // Current position marker
      final positionPaint = Paint()
        ..color = const Color(0xFF40916C)
        ..style = PaintingStyle.fill;
      
      final whiteBgPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      // Draw pulsing effect
      canvas.drawCircle(currentPos, pulseRadius, pulsePaint);
      
      // Draw position marker
      canvas.drawCircle(currentPos, 12, whiteBgPaint);
      canvas.drawCircle(currentPos, 8, positionPaint);
    }
  }

  @override
  bool shouldRepaint(RouteMapPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class POIMarker {
  final String name;
  final Offset position;
  final POIType type;
  
  POIMarker(this.name, this.position, this.type);
}

enum POIType {
  park,
  museum, 
  cafe,
  transit,
}

extension POITypeExtension on POIType {
  Color get color {
    switch (this) {
      case POIType.park:
        return const Color(0xFF52B788);
      case POIType.museum:
        return const Color(0xFF9C27B0);
      case POIType.cafe:
        return const Color(0xFFFF9800);
      case POIType.transit:
        return const Color(0xFF2196F3);
    }
  }
} 