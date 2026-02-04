import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'osm_data_service.dart';

enum TurnType {
  straight,
  slightLeft,
  left,
  sharpLeft,
  slightRight,
  right,
  sharpRight,
  uTurn,
  destination,
}

class NavigationInstruction {
  final String instruction;
  final String streetName;
  final double distanceMeters;
  final TurnType turnType;
  final LatLng location;
  final int pointIndex;

  NavigationInstruction({
    required this.instruction,
    required this.streetName,
    required this.distanceMeters,
    required this.turnType,
    required this.location,
    required this.pointIndex,
  });

  String get distanceText {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()}m';
    } else {
      return '${(distanceMeters / 1000).toStringAsFixed(1)}km';
    }
  }

  IconData get icon {
    switch (turnType) {
      case TurnType.straight:
        return Icons.straight;
      case TurnType.slightLeft:
        return Icons.turn_slight_left;
      case TurnType.left:
        return Icons.turn_left;
      case TurnType.sharpLeft:
        return Icons.turn_sharp_left;
      case TurnType.slightRight:
        return Icons.turn_slight_right;
      case TurnType.right:
        return Icons.turn_right;
      case TurnType.sharpRight:
        return Icons.turn_sharp_right;
      case TurnType.uTurn:
        return Icons.u_turn_left;
      case TurnType.destination:
        return Icons.flag;
    }
  }
}

class NavigationService {
  static List<NavigationInstruction> generateInstructions(List<LatLng> routePoints) {
    if (routePoints.length < 3) return [];

    final instructions = <NavigationInstruction>[];
    const distance = Distance();
    
    // Add start instruction
    instructions.add(NavigationInstruction(
      instruction: 'Head towards your destination',
      streetName: 'Route start',
      distanceMeters: 0,
      turnType: TurnType.straight,
      location: routePoints.first,
      pointIndex: 0,
    ));

    // Generate turns based on angle changes
    for (int i = 1; i < routePoints.length - 1; i++) {
      final prev = routePoints[i - 1];
      final current = routePoints[i];
      final next = routePoints[i + 1];

      final bearing1 = distance.bearing(prev, current);
      final bearing2 = distance.bearing(current, next);
      
      double angleDiff = bearing2 - bearing1;
      
      // Normalize angle to -180 to 180
      while (angleDiff > 180) {
        angleDiff -= 360;
      }
      while (angleDiff < -180) {
        angleDiff += 360;
      }

      // Only create instruction for significant turns (> 15 degrees)
      if (angleDiff.abs() > 15) {
        final turnType = _getTurnType(angleDiff);
        final distanceToNext = distance(current, next);
        
        instructions.add(NavigationInstruction(
          instruction: _getInstructionText(turnType),
          streetName: _generateStreetName(i, current),
          distanceMeters: distanceToNext,
          turnType: turnType,
          location: current,
          pointIndex: i,
        ));
      }
    }

    // Add destination instruction
    if (routePoints.length > 1) {
      final lastPoint = routePoints.last;
      instructions.add(NavigationInstruction(
        instruction: 'You have arrived at your destination',
        streetName: 'Destination',
        distanceMeters: 0,
        turnType: TurnType.destination,
        location: lastPoint,
        pointIndex: routePoints.length - 1,
      ));
    }

    return instructions;
  }

  static TurnType _getTurnType(double angleDiff) {
    if (angleDiff.abs() < 15) return TurnType.straight;
    if (angleDiff > 150) return TurnType.uTurn;
    if (angleDiff < -150) return TurnType.uTurn;
    if (angleDiff > 90) return TurnType.sharpLeft;
    if (angleDiff > 30) return TurnType.left;
    if (angleDiff > 0) return TurnType.slightLeft;
    if (angleDiff < -90) return TurnType.sharpRight;
    if (angleDiff < -30) return TurnType.right;
    return TurnType.slightRight;
  }

  static String _getInstructionText(TurnType turnType) {
    switch (turnType) {
      case TurnType.straight:
        return 'Continue straight';
      case TurnType.slightLeft:
        return 'Keep left';
      case TurnType.left:
        return 'Turn left';
      case TurnType.sharpLeft:
        return 'Turn sharp left';
      case TurnType.slightRight:
        return 'Keep right';
      case TurnType.right:
        return 'Turn right';
      case TurnType.sharpRight:
        return 'Turn sharp right';
      case TurnType.uTurn:
        return 'Make a U-turn';
      case TurnType.destination:
        return 'Arrive at destination';
    }
  }

  static String _generateStreetName(int index, LatLng? location) {
    // Don't automatically query OSM data - return empty string as placeholder
    // Real street names will be updated when OSM data is explicitly loaded
    return '';
  }

  static NavigationInstruction? getCurrentInstruction(
    List<NavigationInstruction> instructions,
    int currentPointIndex,
  ) {
    if (instructions.isEmpty) return null;
    
    // Find the next instruction after current position
    for (final instruction in instructions) {
      if (instruction.pointIndex >= currentPointIndex) {
        return instruction;
      }
    }
    
    // Return last instruction (destination)
    return instructions.last;
  }

  static List<NavigationInstruction> getUpcomingInstructions(
    List<NavigationInstruction> instructions,
    int currentPointIndex,
  ) {
    final upcoming = instructions
        .where((instruction) => instruction.pointIndex > currentPointIndex)
        .toList();
    
    return upcoming;
  }

  // Update existing instructions with real street names from OSM data
  static List<NavigationInstruction> updateInstructionsWithRealStreetNames(
    List<NavigationInstruction> instructions,
    List<LatLng> routePoints,
  ) {
    debugPrint('🔵 Updating ${instructions.length} instructions with real street names...');
    
    final updatedInstructions = <NavigationInstruction>[];
    
    for (final instruction in instructions) {
      // Get street name for where we're going after the turn, not the turn point itself
      LatLng lookupLocation;
      
      if (instruction.turnType == TurnType.destination) {
        // For destination, use the destination point
        lookupLocation = routePoints.last;
      } else if (instruction.pointIndex + 1 < routePoints.length) {
        // For turns, use a point ahead on the new street (not the turn point)
        final nextPointIndex = instruction.pointIndex + 1;
        lookupLocation = routePoints[nextPointIndex];
      } else {
        // Fallback to instruction location
        lookupLocation = instruction.location;
      }
      
      try {
        final realStreetName = OSMDataService.getStreetNameForCoordinate(lookupLocation);
        final streetName = (realStreetName != null && realStreetName.isNotEmpty) 
            ? realStreetName.toString().trim()
            : ''; // Use empty string if no real street name found
        
        updatedInstructions.add(NavigationInstruction(
          instruction: instruction.instruction,
          streetName: streetName,
          distanceMeters: instruction.distanceMeters,
          turnType: instruction.turnType,
          location: instruction.location,
          pointIndex: instruction.pointIndex,
        ));
      } catch (e) {
        debugPrint('🔴 Error getting street name for instruction: $e');
        updatedInstructions.add(instruction); // Keep original
      }
    }
    
    debugPrint('🟢 Updated navigation instructions with real street names');
    return updatedInstructions;
  }
} 