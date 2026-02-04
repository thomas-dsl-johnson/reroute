import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'dart:async';
class BackendService {
  static const String baseUrl = 'https://drping-backend.onrender.com';
  
  // Test connection to backend
  static Future<Map<String, dynamic>?> testConnection() async {
    try {
      debugPrint('🔵 Testing connection to $baseUrl/test');
      final response = await http.get(Uri.parse('$baseUrl/test'));
      debugPrint('🔵 Test response: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('🟢 Test successful: $data');
        return data;
      } else {
        debugPrint('🔴 Test failed with status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('🔴 Test connection error: $e');
    }
    return null;
  }
  
  // Convert location name to coordinates
  static Future<Map<String, double>?> locatePlace(String placeName) async {
    try {
      debugPrint('🔵 Locating place: $placeName');
      debugPrint('🔵 Making POST request to: $baseUrl/locate');
      
      final response = await http.post(
        Uri.parse('$baseUrl/locate'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'name': placeName}),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('🔴 Locate request timed out after 30 seconds');
          throw TimeoutException('Request timed out', const Duration(seconds: 30));
        },
      );
      
      debugPrint('🔵 Locate response: ${response.statusCode}');
      debugPrint('🔵 Response headers: ${response.headers}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('🟢 Location found: $data');
        return {
          'lat': data['lat'].toDouble(),
          'long': data['long'].toDouble(),
        };
      } else {
        debugPrint('🔴 Locate failed: ${response.statusCode} - ${response.body}');
      }
    } on TimeoutException catch (e) {
      debugPrint('🔴 Locate timeout: $e');
    } on http.ClientException catch (e) {
      debugPrint('🔴 Locate ClientException (likely CORS/network): $e');
      debugPrint('🔴 This might be a CORS issue if running on web');
    } catch (e) {
      debugPrint('🔴 Locate error: $e');
    }
    return null;
  }
  
  // Get route using the new unified endpoint
  static Future<dynamic> getRoute(
    Map<String, double> start, 
    Map<String, double> end, 
    int totalTimeMinutes, 
    String format, {
    bool roundtrip = false,
    double greenPreference = 0.6, // Default to moderate green preference
  }) async {
    try {
      debugPrint('🔵 Getting route: $start to $end, total time: ${totalTimeMinutes}min, format: $format, roundtrip: $roundtrip, green_preference: $greenPreference');
      final requestBody = {
        'coords': [start, end],
        'total_time_min': totalTimeMinutes,
        'fmt': format,
        'roundtrip': roundtrip,
        'green_preference': greenPreference,
      };
      debugPrint('🔵 Request body: $requestBody');
      
      final response = await http.post(
        Uri.parse('$baseUrl/v2/route'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('🔴 Route request timed out after 30 seconds');
          throw TimeoutException('Request timed out', const Duration(seconds: 30));
        },
      );
      
      debugPrint('🔵 Route response: ${response.statusCode}');
      debugPrint('🔵 Response body length: ${response.body.length} chars');
      
      if (response.statusCode == 200) {
        if (format == 'json') {
          final data = json.decode(response.body);
          debugPrint('🟢 Route in JSON format retrieved successfully');
          debugPrint('🟢 Route: duration=${data['duration']}ms, distance=${data['distance']}m');
          
          return data;
        } else {
          // For GPX and KML, return raw string
          debugPrint('🟢 Route in $format format retrieved successfully');
          return response.body;
        }
      } else {
        debugPrint('🔴 Route failed: ${response.statusCode} - ${response.body}');
      }
    } on TimeoutException catch (e) {
      debugPrint('🔴 Route timeout: $e');
    } on http.ClientException catch (e) {
      debugPrint('🔴 Route ClientException: $e');
    } catch (e) {
      debugPrint('🔴 Route error: $e');
    }
    return null;
  }
  
  // Helper method to get direct journey time (using total_time_min = 1 for minimal route)
  static Future<int?> getDirectJourneyTime(
    Map<String, double> start, 
    Map<String, double> end, {
    bool roundtrip = false,
  }) async {
    try {
      debugPrint('🔵 Getting direct journey time from $start to $end, roundtrip: $roundtrip');
      final routeData = await getRoute(start, end, 1, 'json', roundtrip: roundtrip, greenPreference: 0.0);
      
      if (routeData != null) {
        final durationMs = routeData['duration'] as int;
        final durationMinutes = (durationMs / 60000).round();
        debugPrint('🟢 Direct journey time: $durationMinutes minutes');
        return durationMinutes;
      } else {
        debugPrint('🔴 Failed to get direct journey time');
      }
    } catch (e) {
      debugPrint('🔴 Direct journey time error: $e');
    }
    return null;
  }
  
  // Helper method to get route points from JSON response
  static List<LatLng> getRoutePointsFromJson(Map<String, dynamic> routeData) {
    try {
      final points = routeData['points'] as List?;
      if (points != null) {
        final routePoints = points.map<LatLng>((point) {
          return LatLng(
            point['lat'].toDouble(),
            point['long'].toDouble(),
          );
        }).toList();
        debugPrint('🟢 Extracted ${routePoints.length} route points from JSON');
        return routePoints;
      }
    } catch (e) {
      debugPrint('🔴 Error extracting route points: $e');
    }
    return [];
  }

  // Profile and stats endpoints
  
  // Get user's favorite routes
  static Future<List<Map<String, String>>?> getFavoriteRoutes() async {
    try {
      debugPrint('🔵 Getting favorite routes');
      final response = await http.get(Uri.parse('$baseUrl/v3/route'));
      
      debugPrint('🔵 Route response status: ${response.statusCode}');
      debugPrint('🔵 Route response body: ${response.body}');
      
      if (response.statusCode == 200) {
        // Handle both empty response and actual data
        if (response.body.trim().isEmpty) {
          debugPrint('🟡 Empty response, no routes saved yet');
          return [];
        }
        
        final data = json.decode(response.body);
        if (data is List) {
          // Deduplicate and limit to 5 routes here - prioritize unique destinations
          Set<String> seenDestinations = {};
          List<Map<String, String>> uniqueRoutes = [];
          
          for (var route in data) { // Start with most recent
            String from = route['start']?.toString() ?? 'Unknown';
            String to = route['end']?.toString() ?? 'Unknown';
            
            // Skip invalid/test routes (single characters or obvious test data)
            if (to.length <= 1 || to == 'Unknown' || to.trim().toLowerCase() == 'a') continue;
            
            // Only add if we haven't seen this destination before
            if (!seenDestinations.contains(to) && uniqueRoutes.length < 5) {
              seenDestinations.add(to);
              uniqueRoutes.add({
                'from': from,
                'to': to,
                'when': route['when']?.toString() ?? '', // Include timestamp
              });
            }
          }
          
          debugPrint('🟢 Got ${uniqueRoutes.length} unique favorite routes');
          debugPrint('🟢 Routes: ${uniqueRoutes.map((r) => '${r['from']} → ${r['to']}').join(', ')}');
          return uniqueRoutes;
        } else {
          debugPrint('🔴 Unexpected response format: $data');
          return [];
        }
      } else if (response.statusCode == 404) {
        debugPrint('🟡 No routes endpoint found or no routes saved yet');
        return [];
      } else {
        debugPrint('🔴 Failed to get favorite routes: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('🔴 Get favorite routes error: $e');
    }
    return [];
  }

  // Get actual journey data with durations and plant types
  static Future<List<Map<String, dynamic>>?> getActualJourneys() async {
    try {
      debugPrint('🔵 Getting actual journeys from journey endpoint');
      
      // Try to get from journey endpoint first (if it has GET method)
      final response = await http.get(Uri.parse('$baseUrl/v3/journey'));
      
      if (response.statusCode == 200) {
        if (response.body.trim().isEmpty) {
          return [];
        }
        
        try {
          final data = json.decode(response.body);
          if (data is List) {
            final journeys = data.map<Map<String, dynamic>>((journey) {
              // Handle MongoDB timestamp format
              String? timestamp;
              if (journey['when'] != null) {
                if (journey['when'] is Map && journey['when']['\$date'] != null) {
                  timestamp = journey['when']['\$date'];
                } else if (journey['when'] is String) {
                  timestamp = journey['when'];
                }
              }
              
              return {
                'duration': journey['duration'] ?? 30,
                'plant': journey['plant'] ?? 'Thyme',
                'distance': journey['distance'] ?? 1.0,
                'green_score': journey['green_score'] ?? 2.0,
                'completed': journey['completed'] ?? true,
                'when': timestamp,
              };
            }).toList();
            
            debugPrint('🟢 Got ${journeys.length} actual journeys');
            return journeys;
          }
        } catch (jsonError) {
          debugPrint('🔴 JSON parsing error: $jsonError');
          debugPrint('🔴 Response body: ${response.body}');
        }
      } else {
        debugPrint('🟡 Journey GET failed with status: ${response.statusCode}, body: ${response.body}');
      }
    } catch (e) {
      debugPrint('🔴 Get actual journeys error: $e');
    }
    return [];
  }

  // Cache a new route as favorite
  static Future<bool> saveFavoriteRoute(String start, String end) async {
    try {
      debugPrint('🔵 Saving favorite route: $start to $end');
      final response = await http.post(
        Uri.parse('$baseUrl/v3/route'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'start': start,
          'end': end,
        }),
      );
      
      if (response.statusCode == 200) {
        debugPrint('🟢 Favorite route saved successfully');
        return true;
      } else {
        debugPrint('🔴 Failed to save favorite route: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('🔴 Save favorite route error: $e');
    }
    return false;
  }

  // Register a completed journey
  static Future<bool> registerJourney({
    required int duration,
    required double distance,
    required String plant,
    required double greenScore,
    required bool completed,
  }) async {
    try {
      debugPrint('🔵 Registering journey: $plant, ${duration}min, ${distance}m');
      final response = await http.post(
        Uri.parse('$baseUrl/v3/journey'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'duration': duration,
          'distance': distance,
          'plant': plant,
          'green_score': greenScore,
          'completed': completed,
        }),
      );
      
      if (response.statusCode == 200) {
        debugPrint('🟢 Journey registered successfully');
        return true;
      } else {
        debugPrint('🔴 Failed to register journey: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('🔴 Register journey error: $e');
    }
    return false;
  }

  // Get user stats for the past 7 days
  static Future<Map<String, dynamic>?> getUserStats() async {
    try {
      debugPrint('🔵 Getting user stats');
      final response = await http.get(Uri.parse('$baseUrl/v3/stats'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('🟢 Got user stats: ${data['n_total']} journeys');
        return data;
      } else {
        debugPrint('🔴 Failed to get user stats: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('🔴 Get user stats error: $e');
    }
    return null;
  }


} 