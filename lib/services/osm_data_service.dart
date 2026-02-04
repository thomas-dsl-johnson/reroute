import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class OSMRoad {
  final String name;
  final String type;
  final List<LatLng> geometry;

  OSMRoad({
    required this.name,
    required this.type,
    required this.geometry,
  });
}

class OSMDataService {
  static List<OSMRoad> _cachedRoads = [];
  static LatLng? _cacheCenter;
  static double? _cacheRadius;
  
  // Download OSM road data for area between two points
  static Future<bool> downloadAreaData(LatLng fromCoords, LatLng toCoords) async {
    try {
      // Calculate midpoint and bounding box
      final midpoint = LatLng(
        (fromCoords.latitude + toCoords.latitude) / 2,
        (fromCoords.longitude + toCoords.longitude) / 2,
      );
      
      // Calculate distance between points and add buffer
      const distance = Distance();
      final directDistance = distance(fromCoords, toCoords);
      final radius = math.max(1000.0, directDistance / 2 + 150); // At least 1km, or half distance + 150m safety buffer
      
      debugPrint('🔵 Downloading OSM data for area: center=$midpoint, radius=${radius}m');
      
      // Calculate bounding box
      final bbox = _calculateBoundingBox(midpoint, radius);
      debugPrint('🔵 Bounding box: $bbox');
      
      // Overpass API query for roads/streets only
      final query = '''
[out:json][timeout:25];
(
  way["highway"]["name"]($bbox);
);
out geom;
''';
      
      debugPrint('🔵 Overpass query: $query');
      
      final response = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        body: query,
        headers: {'Content-Type': 'text/plain'},
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('🔴 OSM download timed out after 30 seconds');
          throw Exception('OSM download timeout');
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final elements = data['elements'] as List? ?? [];
        
        debugPrint('🟢 OSM download successful: ${elements.length} ways found');
        
        // Parse roads from response
        _cachedRoads = _parseRoadsFromOverpass(elements);
        _cacheCenter = midpoint;
        _cacheRadius = radius.toDouble();
        
        debugPrint('🟢 Cached ${_cachedRoads.length} roads with names');
        
        // Log some example roads
        for (int i = 0; i < math.min(5, _cachedRoads.length); i++) {
          final road = _cachedRoads[i];
          debugPrint('🟢 Example road ${i + 1}: "${road.name}" (${road.type}) - ${road.geometry.length} points');
        }
        
        return true;
      } else {
        debugPrint('🔴 OSM download failed: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('🔴 OSM download error: $e');
      return false;
    }
  }
  
  // Get street name for given coordinates
  static String? getStreetNameForCoordinate(LatLng coordinate) {
    if (_cachedRoads.isEmpty) {
      debugPrint('🔴 No cached OSM data available for street lookup');
      return null;
    }
    
    // Check if coordinate is within our cached area
    if (_cacheCenter != null && _cacheRadius != null) {
      const distance = Distance();
      final distanceFromCenter = distance(_cacheCenter!, coordinate);
      if (distanceFromCenter > _cacheRadius! * 1.1) { // 10% buffer
        debugPrint('🔴 Coordinate outside cached area: ${distanceFromCenter}m from center (radius: ${_cacheRadius}m)');
        return null;
      }
    }
    
    OSMRoad? closestRoad;
    double minDistance = double.infinity;
    
    // Find closest road to the coordinate
    for (final road in _cachedRoads) {
      final roadDistance = _distanceToRoad(coordinate, road);
      if (roadDistance < minDistance) {
        minDistance = roadDistance;
        closestRoad = road;
      }
    }
    
    if (closestRoad != null && minDistance < 100) { // Within 100m of a road
      debugPrint('🟢 Found street: "${closestRoad.name}" (${minDistance.toStringAsFixed(1)}m away)');
      return closestRoad.name;
    }
    
    debugPrint('🔴 No street found within 100m of coordinate');
    return null;
  }
  
  // Calculate distance from point to road (simplified)
  static double _distanceToRoad(LatLng point, OSMRoad road) {
    if (road.geometry.isEmpty) return double.infinity;
    
    const distance = Distance();
    double minDistance = double.infinity;
    
    // Check distance to each point in the road geometry
    for (final roadPoint in road.geometry) {
      final dist = distance(point, roadPoint);
      if (dist < minDistance) {
        minDistance = dist;
      }
    }
    
    return minDistance;
  }
  
  // Parse roads from Overpass API response
  static List<OSMRoad> _parseRoadsFromOverpass(List<dynamic> elements) {
    final roads = <OSMRoad>[];
    
    for (final element in elements) {
      if (element['type'] == 'way' && element['tags'] != null) {
        final tags = element['tags'] as Map<String, dynamic>;
        final name = tags['name'] as String?;
        final highway = tags['highway'] as String?;
        
        if (name != null && highway != null) {
          // Parse geometry
          final geometry = <LatLng>[];
          final nodeList = element['geometry'] as List? ?? [];
          
          for (final node in nodeList) {
            final lat = node['lat'] as double?;
            final lon = node['lon'] as double?;
            if (lat != null && lon != null) {
              geometry.add(LatLng(lat, lon));
            }
          }
          
          if (geometry.isNotEmpty) {
            roads.add(OSMRoad(
              name: name,
              type: highway,
              geometry: geometry,
            ));
          }
        }
      }
    }
    
    return roads;
  }
  
  // Calculate bounding box around center point with radius
  static String _calculateBoundingBox(LatLng center, double radiusMeters) {
    // Convert radius from meters to degrees (rough approximation)
    final latOffset = radiusMeters / 111000; // ~111km per degree of latitude
    final lonOffset = radiusMeters / (111000 * math.cos(center.latitude * math.pi / 180));
    
    final south = center.latitude - latOffset;
    final west = center.longitude - lonOffset;
    final north = center.latitude + latOffset;
    final east = center.longitude + lonOffset;
    
    return '$south,$west,$north,$east';
  }
  
  // Clear cached data
  static void clearCache() {
    _cachedRoads.clear();
    _cacheCenter = null;
    _cacheRadius = null;
    debugPrint('🟢 OSM cache cleared');
  }
  
  // Get cache info for debugging
  static Map<String, dynamic> getCacheInfo() {
    return {
      'roads_count': _cachedRoads.length,
      'center': _cacheCenter?.toString(),
      'radius': _cacheRadius,
      'has_data': _cachedRoads.isNotEmpty,
    };
  }
} 