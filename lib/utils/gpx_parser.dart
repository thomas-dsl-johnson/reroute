import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class GPXParser {
  static List<LatLng> parseGPXToCoordinates(String gpxContent) {
    final coordinates = <LatLng>[];
    
    // Extract latitude and longitude from trkpt elements
    final trkptRegex = RegExp(r'<trkpt lat="([^"]+)" lon="([^"]+)">');
    final matches = trkptRegex.allMatches(gpxContent);
    
    for (final match in matches) {
      final lat = double.parse(match.group(1)!);
      final lng = double.parse(match.group(2)!);
      coordinates.add(LatLng(lat, lng));
    }
    
    debugPrint('🟢 Parsed ${coordinates.length} coordinates from GPX');
    return coordinates;
  }
  
  // Get the center point of the route
  static LatLng getRouteCenter(List<LatLng> coordinates) {
    if (coordinates.isEmpty) return LatLng(51.5074, -0.1278); // Default to London
    
    double totalLat = 0;
    double totalLng = 0;
    
    for (final coord in coordinates) {
      totalLat += coord.latitude;
      totalLng += coord.longitude;
    }
    
    return LatLng(totalLat / coordinates.length, totalLng / coordinates.length);
  }
  
  // Get bounds of the route
  static List<LatLng> getRouteBounds(List<LatLng> coordinates) {
    if (coordinates.isEmpty) return [];
    
    double minLat = coordinates.first.latitude;
    double maxLat = coordinates.first.latitude;
    double minLng = coordinates.first.longitude;
    double maxLng = coordinates.first.longitude;
    
    for (final coord in coordinates) {
      minLat = math.min(minLat, coord.latitude);
      maxLat = math.max(maxLat, coord.latitude);
      minLng = math.min(minLng, coord.longitude);
      maxLng = math.max(maxLng, coord.longitude);
    }
    
    return [LatLng(minLat, minLng), LatLng(maxLat, maxLng)];
  }
}

 