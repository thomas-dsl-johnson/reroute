import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Get current location of the user
  static Future<Map<String, dynamic>?> getCurrentLocation() async {
    try {
      debugPrint('🔵 Getting current location...');
      
      // Check if location services are enabled first
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('🔴 Location services are disabled - asking user to enable');
        // Try to open location settings
        serviceEnabled = await Geolocator.openLocationSettings();
        if (!serviceEnabled) {
          debugPrint('🔴 User did not enable location services');
          return null;
        }
      }

      // Check current permission status
      LocationPermission permission = await Geolocator.checkPermission();
      debugPrint('🔵 Current permission status: $permission');
      
      // Request permission if needed
      if (permission == LocationPermission.denied) {
        debugPrint('🔵 Requesting location permission...');
        permission = await Geolocator.requestPermission();
        debugPrint('🔵 Permission after request: $permission');
        
        if (permission == LocationPermission.denied) {
          debugPrint('🔴 Location permissions denied by user');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('🔴 Location permissions permanently denied - opening settings');
        await Geolocator.openAppSettings();
        return null;
      }

      // At this point we should have permission, try to get location
      debugPrint('🔵 Getting current position with permission: $permission');
      
      // Try to get last known position first (faster on mobile)
      Position? lastPosition = await Geolocator.getLastKnownPosition();
      if (lastPosition != null) {
        final age = DateTime.now().difference(lastPosition.timestamp);
        if (age.inMinutes < 5) {
          debugPrint('🟢 Using recent cached location (${age.inMinutes} min old)');
          return {
            'lat': lastPosition.latitude,
            'long': lastPosition.longitude,
            'address': 'Current Location',
          };
        }
      }
      
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 30), // Longer timeout for mobile
      );

      debugPrint('🟢 Current location obtained: ${position.latitude}, ${position.longitude}');

      // Don't do reverse geocoding - just return coordinates with simple address
      return {
        'lat': position.latitude,
        'long': position.longitude,
        'address': 'Current Location',
      };
    } catch (e) {
      debugPrint('🔴 Error getting current location: $e');
      // Add more specific error handling
      if (e.toString().contains('location_service_disabled')) {
        debugPrint('🔴 Location service is disabled');
      } else if (e.toString().contains('permission_denied')) {
        debugPrint('🔴 Location permission denied');
      } else if (e.toString().contains('timeout')) {
        debugPrint('🔴 Location request timed out');
      }
      return null;
    }
  }

  /// Get a simplified address for display
  static String simplifyAddress(String? fullAddress) {
    if (fullAddress == null || fullAddress.isEmpty) {
      return 'Current Location';
    }

    // Split by commas and take the first few meaningful parts
    final parts = fullAddress.split(',');
    if (parts.length >= 2) {
      // Return the first two parts (usually street and area)
      return '${parts[0].trim()}, ${parts[1].trim()}';
    }
    
    return fullAddress.length > 50 
        ? '${fullAddress.substring(0, 47)}...'
        : fullAddress;
  }
} 