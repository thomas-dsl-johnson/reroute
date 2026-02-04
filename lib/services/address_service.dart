import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AddressService {
  static const String _homeAddressKey = 'home_address';
  static const String _workAddressKey = 'work_address';
  static const String _homeLatKey = 'home_lat';
  static const String _homeLngKey = 'home_lng';
  static const String _workLatKey = 'work_lat';
  static const String _workLngKey = 'work_lng';

  // Default addresses
  static const String _defaultHomeAddress = 'North Acton, London';
  static const String _defaultWorkAddress = 'South Kensington, London';

  static const double _defaultHomeLat = 51.523611;
  static const double _defaultHomeLng = -0.259722;

  static const double _defaultWorkLat = 51.494100;
  static const double _defaultWorkLng = -0.173800;


  /// Get home address
  static Future<String> getHomeAddress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_homeAddressKey) ?? _defaultHomeAddress;
    } catch (e) {
      debugPrint('🔴 Error getting home address: $e');
      return _defaultHomeAddress;
    }
  }

  /// Get work address
  static Future<String> getWorkAddress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_workAddressKey) ?? _defaultWorkAddress;
    } catch (e) {
      debugPrint('🔴 Error getting work address: $e');
      return _defaultWorkAddress;
    }
  }

  /// Get home coordinates
  static Future<Map<String, double>> getHomeCoordinates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble(_homeLatKey) ?? _defaultHomeLat;
      final lng = prefs.getDouble(_homeLngKey) ?? _defaultHomeLng;
      return {'lat': lat, 'lng': lng};
    } catch (e) {
      debugPrint('🔴 Error getting home coordinates: $e');
      return {'lat': _defaultHomeLat, 'lng': _defaultHomeLng};
    }
  }

  /// Get work coordinates
  static Future<Map<String, double>> getWorkCoordinates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble(_workLatKey) ?? _defaultWorkLat;
      final lng = prefs.getDouble(_workLngKey) ?? _defaultWorkLng;
      return {'lat': lat, 'lng': lng};
    } catch (e) {
      debugPrint('🔴 Error getting work coordinates: $e');
      return {'lat': _defaultWorkLat, 'lng': _defaultWorkLng};
    }
  }

  /// Set home address and coordinates
  static Future<void> setHomeAddress(String address, double lat, double lng) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_homeAddressKey, address);
      await prefs.setDouble(_homeLatKey, lat);
      await prefs.setDouble(_homeLngKey, lng);
      debugPrint('🟢 Home address saved: $address ($lat, $lng)');
    } catch (e) {
      debugPrint('🔴 Error saving home address: $e');
    }
  }

  /// Set work address and coordinates
  static Future<void> setWorkAddress(String address, double lat, double lng) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_workAddressKey, address);
      await prefs.setDouble(_workLatKey, lat);
      await prefs.setDouble(_workLngKey, lng);
      debugPrint('🟢 Work address saved: $address ($lat, $lng)');
    } catch (e) {
      debugPrint('🔴 Error saving work address: $e');
    }
  }

  /// Initialize default addresses if not set
  static Future<void> initializeDefaults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Set home defaults if not exists
      if (!prefs.containsKey(_homeAddressKey)) {
        await setHomeAddress(_defaultHomeAddress, _defaultHomeLat, _defaultHomeLng);
      }
      
      // Set work defaults if not exists
      if (!prefs.containsKey(_workAddressKey)) {
        await setWorkAddress(_defaultWorkAddress, _defaultWorkLat, _defaultWorkLng);
      }
      
      debugPrint('🟢 Address defaults initialized');
    } catch (e) {
      debugPrint('🔴 Error initializing address defaults: $e');
    }
  }

  /// Force reset all addresses to defaults (clears any wrong cached coordinates)
  static Future<void> resetToDefaults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Clear existing entries
      await prefs.remove(_homeAddressKey);
      await prefs.remove(_homeLatKey);
      await prefs.remove(_homeLngKey);
      await prefs.remove(_workAddressKey);
      await prefs.remove(_workLatKey);
      await prefs.remove(_workLngKey);
      
      // Set fresh defaults
      await setHomeAddress(_defaultHomeAddress, _defaultHomeLat, _defaultHomeLng);
      await setWorkAddress(_defaultWorkAddress, _defaultWorkLat, _defaultWorkLng);
      
      debugPrint('🟢 Address defaults reset successfully');
      debugPrint('🟢 Home: $_defaultHomeAddress ($_defaultHomeLat, $_defaultHomeLng)');
      debugPrint('🟢 Work: $_defaultWorkAddress ($_defaultWorkLat, $_defaultWorkLng)');
    } catch (e) {
      debugPrint('🔴 Error resetting address defaults: $e');
    }
  }
} 