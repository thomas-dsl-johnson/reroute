import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GeocodingService {
  static const String _nominatimBaseUrl = 'https://nominatim.openstreetmap.org/search';
  

  // Convert location name to coordinates using OpenStreetMap Nominatim
  static Future<Map<String, double>?> locatePlace(String placeName) async {
    try {
      debugPrint('🔵 Frontend geocoding: $placeName');
      
      final uri = Uri.parse(_nominatimBaseUrl).replace(queryParameters: {
        'q': placeName,
        'format': 'json',
        'limit': '1',
        'addressdetails': '1',
      });
      
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'ReRoute-App/1.0.0 (Flutter Walking App)', // Required by Nominatim
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          debugPrint('🔴 Geocoding request timed out after 15 seconds');
          throw Exception('Geocoding timeout');
        },
      );
      
      debugPrint('🔵 Geocoding response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        
        if (data.isNotEmpty) {
          final result = data.first;
          final lat = double.tryParse(result['lat'] ?? '');
          final lon = double.tryParse(result['lon'] ?? '');
          
          if (lat != null && lon != null) {
            debugPrint('🟢 Frontend geocoding successful: lat=$lat, lon=$lon');
            debugPrint('🟢 Display name: ${result['display_name']}');
            return {
              'lat': lat,
              'long': lon, // Keep 'long' for consistency with backend format
            };
          }
        }
        
        debugPrint('🔴 No results found for: $placeName');
      } else {
        debugPrint('🔴 Geocoding failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('🔴 Frontend geocoding error: $e');
    }
    return null;
  }
  
  // Reverse geocoding - get place name from coordinates
  static Future<String?> reverseGeocode(double lat, double lon) async {
    try {
      debugPrint('🔵 Reverse geocoding: $lat, $lon');
      
      final uri = Uri.parse('https://nominatim.openstreetmap.org/reverse').replace(queryParameters: {
        'lat': lat.toString(),
        'lon': lon.toString(),
        'format': 'json',
        'addressdetails': '1',
      });
      
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'ReRoute-App/1.0.0 (Flutter Walking App)',
        },
      ).timeout(
        const Duration(seconds: 10),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final displayName = data['display_name'] as String?;
        debugPrint('🟢 Reverse geocoding successful: $displayName');
        return displayName;
      }
    } catch (e) {
      debugPrint('🔴 Reverse geocoding error: $e');
    }
    return null;
  }
} 