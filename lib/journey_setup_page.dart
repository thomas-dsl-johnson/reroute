import 'package:flutter/material.dart';
import 'dart:async';
import 'package:latlong2/latlong.dart';
import 'widgets/horizontal_time_picker.dart';
import 'widgets/route_map_widget.dart';
import 'widgets/location_autocomplete_field.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'services/backend_service.dart';
import 'services/geocoding_service.dart';
import 'services/osm_data_service.dart';
import 'services/navigation_service.dart';
import 'services/location_service.dart';
import 'painters/floating_particles_painter.dart';
import 'services/address_service.dart';

class JourneySetupPage extends StatefulWidget {
  const JourneySetupPage({super.key});

  @override
  State<JourneySetupPage> createState() => _JourneySetupPageState();
}

class _JourneySetupPageState extends State<JourneySetupPage> with TickerProviderStateMixin {
  double _selectedTime = 0.0; // Default to 0 minutes
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  int? _actualJourneyMinutes;
  int? _currentBackendJourneyMinutes; // Actual time from backend for current route
  bool _isCalculatingJourney = false;
  bool _isCalculatingRoute = false;
  bool _isLoadingCurrentLocation = false;
  Map<String, double>? _fromCoords;
  Map<String, double>? _toCoords;
  String _currentLocationAddress = 'Getting location...';
  
  // Track backend addresses (display text is in controllers)
  String _fromBackendAddress = '';
  String _toBackendAddress = '';
  
  List<LatLng> _routePoints = [];
  Map<String, dynamic>? _currentRouteData;
  bool _isRoundtrip = false; // Add roundtrip state
  
  final FocusNode _fromFocusNode = FocusNode();
  final FocusNode _toFocusNode = FocusNode();
  Timer? _debounceTimer;

  late AnimationController _particleController;

  // Backend integration flag - set to false to use static data
  static const bool _useBackend = true;

  @override
  void initState() {
    super.initState();
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    
    if (_useBackend) {
    _testBackendConnection();
    }
    _getCurrentLocation();
    

    _toFocusNode.addListener(() {
      if (!_toFocusNode.hasFocus && _toController.text.trim().isNotEmpty) {
        _onToFieldCompleted();
      }
    });
    
    // Auto-fill will be called after location is obtained
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _fromFocusNode.dispose();
    _toFocusNode.dispose();
    _debounceTimer?.cancel();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _testBackendConnection() async {
    debugPrint('🔵 Testing backend connection on app start...');
    final result = await BackendService.testConnection();
    if (result != null) {
      debugPrint('🟢 Backend is reachable and responding');
    } else {
      debugPrint('🔴 Backend connection test failed - check network/CORS');
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingCurrentLocation = true;
      _currentLocationAddress = 'Getting location...';
    });

    try {
      final locationData = await LocationService.getCurrentLocation();
      
      if (locationData != null && mounted) {
        setState(() {
          _fromCoords = {
            'lat': locationData['lat'],
            'long': locationData['long'],
          };
        });
        
        // Try to get a simplified address using Nominatim (minimal API call)
        try {
          final address = await GeocodingService.reverseGeocode(
            locationData['lat'], 
            locationData['long']
          );
          
          if (mounted && address != null && address.isNotEmpty) {
            final simplifiedAddress = LocationService.simplifyAddress(address);
            setState(() {
              _currentLocationAddress = simplifiedAddress;
              // Auto-populate the from field if it's empty
              if (_fromController.text.isEmpty) {
                _fromController.text = 'Current Location';
                _fromBackendAddress = simplifiedAddress;
              }
            });
            debugPrint('🟢 Current location address: $simplifiedAddress');
          } else {
            // No valid address returned
            if (mounted) {
              setState(() {
                _currentLocationAddress = ''; // Don't show location card
              });
            }
            debugPrint('🟡 No valid address from reverse geocoding');
          }
        } catch (e) {
          // If reverse geocoding fails, just use coordinates without address
          debugPrint('🔴 Reverse geocoding failed: $e');
          if (mounted) {
            setState(() {
              _currentLocationAddress = ''; // Don't show location card
            });
          }
        }
      } else if (mounted) {
        // Show permission dialog and fallback to London
        setState(() {
          _fromCoords = {'lat': 51.5074, 'long': -0.1278};
          _currentLocationAddress = 'London, UK (Default)';
          // Auto-populate the from field if it's empty
          if (_fromController.text.isEmpty) {
            _fromController.text = 'Current Location';
            _fromBackendAddress = 'London, UK (Default)';
          }
        });
        
        debugPrint('🔴 Failed to get location, using London fallback');
      }
    } catch (e) {
      debugPrint('🔴 Error getting current location: $e');
      if (mounted) {
        // Fallback to London with error message
        setState(() {
          _fromCoords = {'lat': 51.5074, 'long': -0.1278};
          _currentLocationAddress = 'London, UK (Default)';
          // Auto-populate the from field if it's empty
          if (_fromController.text.isEmpty) {
            _fromController.text = 'Current Location';
            _fromBackendAddress = 'London, UK (Default)';
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCurrentLocation = false;
        });
        
        // If roundtrip is enabled and we have coordinates, calculate the route
        if (_isRoundtrip && _fromCoords != null) {
          _calculateRoundtripRoute();
        }
        
        // Smart auto-fill based on time of day - AFTER we have location
        if (!_isRoundtrip && _fromCoords != null) {
          _autoFillDestination();
        }
      }
    }
  }

  void _onToFieldCompleted() async {
    if (_fromCoords == null || _toController.text.trim().isEmpty) {
      return;
    }

    debugPrint('🔵 "To" field completed, calculating initial route...');
    
    await _calculateInitialRoute();
  }

  Future<void> _calculateInitialRoute() async {
    if (_isCalculatingJourney) return;
    
    setState(() {
      _isCalculatingJourney = true;
    });

    try {
      // Check if user has manually entered a "From" location
      Map<String, double>? fromCoords = _fromCoords;
      
      if (_fromController.text.trim().isNotEmpty && 
          _fromController.text.trim() != _currentLocationAddress && 
          _fromController.text.trim() != 'Current Location') {
        // User has manually entered a from location, geocode it
        debugPrint('🔵 User entered manual from location: ${_fromController.text.trim()}');
        fromCoords = await GeocodingService.locatePlace(_fromController.text.trim());
        if (fromCoords != null) {
          _fromCoords = fromCoords;
          debugPrint('🟢 Manual from location geocoded successfully');
        } else {
          debugPrint('🔴 Failed to geocode manual from location');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not find location: ${_fromController.text.trim()}')),
            );
          }
          return;
        }
      } else if (_fromController.text.trim().isEmpty && _fromCoords != null) {
        // Use current location coordinates if from field is empty
        debugPrint('🔵 Using current location coordinates');
        fromCoords = _fromCoords;
      }

      // Coordinates should already be set from location selection
      if (fromCoords != null && _toCoords != null) {
        debugPrint('🟢 Using coordinates - calculating initial journey');
        
        // Get direct journey time using minimal route (1 minute)
        final journeyTime = await BackendService.getDirectJourneyTime(fromCoords, _toCoords!, roundtrip: _isRoundtrip);
        
        if (journeyTime != null) {
          setState(() {
            _actualJourneyMinutes = journeyTime;
            _currentBackendJourneyMinutes = journeyTime; // Initialize with base time
          });
          
          // Get initial route with 0 extra time (direct route)
          await _updateRouteWithTime(0);
          
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not calculate journey time')),
            );
          }
        }
      } else {
        // Fallback: geocode if coordinates are missing
        debugPrint('🔴 Coordinates missing, falling back to geocoding');
        final toCoords = await GeocodingService.locatePlace(_toController.text.trim());
        
        if (fromCoords != null && toCoords != null) {
          _fromCoords = fromCoords;
          _toCoords = toCoords;
          
          final journeyTime = await BackendService.getDirectJourneyTime(fromCoords, toCoords, roundtrip: _isRoundtrip);
                     if (journeyTime != null) {
             setState(() {
               _actualJourneyMinutes = journeyTime;
               _currentBackendJourneyMinutes = journeyTime; // Initialize with base time
             });
             await _updateRouteWithTime(0);
           }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not find one or both locations')),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('🔴 Initial route calculation error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error calculating route: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCalculatingJourney = false;
        });
      }
    }
  }

  Future<void> _updateRouteWithTime(int extraMinutes) async {
    if (_fromCoords == null || _toCoords == null) return;
    
    setState(() {
      _isCalculatingRoute = true;
    });

    try {
      // For roundtrip, subtract 10 minutes from extra time when sending to backend
      final backendExtraMinutes = _isRoundtrip ? (extraMinutes - 10).clamp(0, extraMinutes) : extraMinutes;
      final totalTimeMinutes = (_actualJourneyMinutes ?? 20) + backendExtraMinutes;
      
      debugPrint('🔵 Updating route with $extraMinutes extra minutes (backend: $backendExtraMinutes, total: $totalTimeMinutes)');
      if (_isRoundtrip) {
        debugPrint('🔵 Roundtrip: Reducing extra time by 10 mins for backend call');
      }
      
      // Get route in JSON format first for route points
      // Use green_preference: 0 for direct routes (when extraMinutes is 0)
      final greenPreference = extraMinutes == 0 ? 0.0 : 0.6;
      final routeData = await BackendService.getRoute(
        _fromCoords!,
        _toCoords!,
        totalTimeMinutes,
        'json',
        roundtrip: _isRoundtrip,
        greenPreference: greenPreference,
      );
      
      if (routeData != null) {
        debugPrint('🟢 Got route data, extracting coordinates');
        
        final routePoints = BackendService.getRoutePointsFromJson(routeData);
        
        // Extract actual journey time from backend response
        final durationMs = routeData['duration'] as int?;
        final backendJourneyMinutes = durationMs != null ? (durationMs / 60000).round() : null;
        
        if (routePoints.isNotEmpty) {
          setState(() {
            _routePoints = routePoints;
            _currentRouteData = routeData;
            _currentBackendJourneyMinutes = backendJourneyMinutes; // Store actual backend time
          });
          
          debugPrint('🟢 Route updated with ${routePoints.length} points');
          debugPrint('🟢 Backend journey time: $backendJourneyMinutes minutes');
          debugPrint('🟢 First point: ${routePoints.first}');
          debugPrint('🟢 Last point: ${routePoints.last}');
        }
      } else {
        debugPrint('🔴 Failed to get route data');
      }
    } catch (e) {
      debugPrint('🔴 Route update error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isCalculatingRoute = false;
        });
      }
    }
  }

  void _onTimeChanged(double newTime) {
    setState(() {
      _selectedTime = newTime;
    });
  }

  void _onTimeChangeEnd() {
    // Debounce the route update
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _updateRouteWithTime(_selectedTime.toInt());
    });
  }

  Future<void> _saveFavoriteRoute() async {
    if (_useBackend) {
      final fromAddress = _fromBackendAddress.isNotEmpty ? _fromBackendAddress : 
                          (_currentLocationAddress.isNotEmpty ? _currentLocationAddress : 'Current Location');
      
      if (_isRoundtrip) {
        // For roundtrips, save as "from → from (Roundtrip)"
        debugPrint('🔵 Saving roundtrip route: $fromAddress to $fromAddress (Roundtrip)');
        await BackendService.saveFavoriteRoute(fromAddress, '$fromAddress (Roundtrip)');
      } else if (_toBackendAddress.isNotEmpty) {
        // Regular journey
        debugPrint('🔵 Saving favorite route: $fromAddress to $_toBackendAddress');
        await BackendService.saveFavoriteRoute(fromAddress, _toBackendAddress);
      } else {
        debugPrint('🔵 Missing destination address: $_toBackendAddress');
      }
    } else {
      debugPrint('🔵 Backend disabled - not saving favorite route');
    }
  }

  Widget _buildFromFieldWithRoundtrip() {
    return Row(
      children: [
        Expanded(
          child: _buildLocationInput('From...', _fromController, _fromFocusNode),
        ),
        const SizedBox(width: AppTheme.spacingS),
        _buildSwapButton(),
      ],
    );
  }

  Widget _buildToFieldWithHeart() {
    return GestureDetector(
      onTap: _isRoundtrip ? () {
        setState(() {
          _isRoundtrip = false;
          _toController.clear();
          _toCoords = null;
          _actualJourneyMinutes = null;
          _currentBackendJourneyMinutes = null;
          _routePoints = [];
        });
      } : null,
      child: AbsorbPointer(
        absorbing: _isRoundtrip,
        child: Opacity(
          opacity: _isRoundtrip ? 0.5 : 1.0,
          child: _buildLocationInput(
            _isRoundtrip ? 'Roundtrip mode' : 'Where to?',
            _toController,
            _toFocusNode,
          ),
        ),
      ),
    );
  }

  Widget _buildSwapButton() {
    return GestureDetector(
      onTap: () {
        // Only allow swap if we have both from and to locations
        if (_fromController.text.trim().isNotEmpty && _toController.text.trim().isNotEmpty) {
        setState(() {
            // Swap the text fields
            final temp = _fromController.text;
            _fromController.text = _toController.text;
            _toController.text = temp;
            
            // Swap the coordinates
            final tempCoords = _fromCoords;
            _fromCoords = _toCoords;
            _toCoords = tempCoords;
        });
          
          // Recalculate route with swapped locations
          if (_actualJourneyMinutes != null) {
            _onTimeChangeEnd();
          }
        }
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: (_fromController.text.trim().isNotEmpty && _toController.text.trim().isNotEmpty)
            ? Colors.white.withAlpha((255 * 0.15).round())
            : Colors.white.withAlpha((255 * 0.08).round()),
          shape: BoxShape.circle,
          border: Border.all(
            color: (_fromController.text.trim().isNotEmpty && _toController.text.trim().isNotEmpty)
              ? Colors.white.withAlpha((255 * 0.25).round())
              : Colors.white.withAlpha((255 * 0.15).round()),
            width: 1,
          ),
        ),
        child: Icon(
          Icons.swap_vert,
          color: (_fromController.text.trim().isNotEmpty && _toController.text.trim().isNotEmpty)
            ? Colors.white70
            : Colors.white38,
          size: 18,
        ),
      ),
    );
  }

  String _calculateArrivalTime() {
    final now = DateTime.now();
    // Use actual backend journey time if available, otherwise fallback to base time
    final journeyTime = _currentBackendJourneyMinutes ?? _actualJourneyMinutes ?? 20;
    final arrivalTime = now.add(Duration(minutes: journeyTime));
    return TimeOfDay.fromDateTime(arrivalTime).format(context);
  }

  void _goToPlantSelection() async {
    if (_fromCoords == null || 
        (_actualJourneyMinutes == null) ||
        (_currentRouteData == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for route calculation to complete')),
      );
      return;
    }

    // For roundtrip, we don't need a "to" destination
    if (!_isRoundtrip && (_toController.text.isEmpty || _toCoords == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a destination')),
      );
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Preparing perfect growing conditions...'),
            const Text(
              'This may take a minute...',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );

    try {
      // Start loading OSM data and wait for it to complete
      debugPrint('🔵 Starting OSM data loading and waiting for completion...');
      final osmSuccess = await _loadOSMDataInBackground();
      
      if (!osmSuccess) {
        debugPrint('🔴 OSM data loading failed, proceeding with fallback street names');
      }

      // Generate navigation instructions with real street names (if OSM data loaded)
      debugPrint('🔵 Generating navigation instructions with street names...');
      final navigationInstructions = NavigationService.generateInstructions(_routePoints);
      
      // Update instructions with real street names if OSM data is available
      final updatedInstructions = NavigationService.updateInstructionsWithRealStreetNames(
        navigationInstructions,
        _routePoints,
      );

      debugPrint('🟢 Generated ${updatedInstructions.length} navigation instructions');
      
      // Debug: Check if instructions have real street names
      for (int i = 0; i < updatedInstructions.length && i < 3; i++) {
        final instruction = updatedInstructions[i];
        debugPrint('🟢 Instruction $i: "${instruction.instruction}" on "${instruction.streetName}"');
      }

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Save this route as a favorite
      await _saveFavoriteRoute();

      // Navigate with all the data including navigation instructions
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/plant_selection',
          arguments: {
            'time': _selectedTime,
            'from': _fromBackendAddress.isNotEmpty 
                ? _fromBackendAddress 
                : (_currentLocationAddress.isNotEmpty ? _currentLocationAddress : 'Current Location'),
            'to': _isRoundtrip 
                ? 'Roundtrip Journey' 
                : (_toBackendAddress.isNotEmpty ? _toBackendAddress : _toController.text),
            'fromCoords': _fromCoords,
            'toCoords': _toCoords,
            'journeyTime': _actualJourneyMinutes,
            'totalTime': _currentBackendJourneyMinutes ?? (_actualJourneyMinutes! + _selectedTime.toInt()),
            'arrivalTime': _calculateArrivalTime(),
            'routeData': _currentRouteData,
            'routePoints': _routePoints,
            'navigationInstructions': updatedInstructions,
            'isRoundtrip': _isRoundtrip,
          },
        );
      }
    } catch (e) {
      debugPrint('🔴 Error during OSM loading: $e');
      
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        
        // Show error and continue anyway
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load street data, using generic names')),
        );
        
        // Generate basic instructions and continue
        final basicInstructions = NavigationService.generateInstructions(_routePoints);
        
        Navigator.pushNamed(
          context,
          '/plant_selection',
          arguments: {
            'time': _selectedTime,
            'from': _fromBackendAddress.isNotEmpty 
                ? _fromBackendAddress 
                : (_currentLocationAddress.isNotEmpty ? _currentLocationAddress : 'Current Location'),
            'to': _toBackendAddress.isNotEmpty ? _toBackendAddress : _toController.text,
            'fromCoords': _fromCoords,
            'toCoords': _toCoords,
            'journeyTime': _actualJourneyMinutes,
            'totalTime': _currentBackendJourneyMinutes ?? (_actualJourneyMinutes! + _selectedTime.toInt()),
            'arrivalTime': _calculateArrivalTime(),
            'routeData': _currentRouteData,
            'routePoints': _routePoints,
            'navigationInstructions': basicInstructions,
            'isRoundtrip': _isRoundtrip,
          },
        );
      }
    }
  }

  Future<bool> _loadOSMDataInBackground() async {
    try {
      debugPrint('🔵 Starting OSM data download...');
      final osmSuccess = await OSMDataService.downloadAreaData(
        LatLng(_fromCoords!['lat']!, _fromCoords!['long']!),
        LatLng(_toCoords!['lat']!, _toCoords!['long']!),
      );
      
      if (osmSuccess) {
        debugPrint('🟢 OSM data pre-loaded successfully during journey start!');
        return true;
      } else {
        debugPrint('🔴 Failed to pre-load OSM data during journey start');
        return false;
      }
    } catch (e) {
      debugPrint('🔴 Error pre-loading OSM data: $e');
      return false;
    }
  }

  Widget _buildLocationInput(String placeholder, TextEditingController controller, FocusNode focusNode) {
    final isToField = controller == _toController;
    
    return LocationAutocompleteField(
      hintText: placeholder,
      controller: controller,
      focusNode: focusNode,
      isToField: isToField,
      onRoundtripSelected: isToField ? () {
        setState(() {
          _isRoundtrip = true;
          _toController.clear(); // Clear the to field
        });
        // Trigger roundtrip calculation if we have from location
        if (_fromCoords != null) {
          _calculateRoundtripRoute();
        }
      } : null,
      onLocationSelected: (suggestion) {
        // The suggestion from the autocomplete field now always includes coordinates.
        final coords = {
          'lat': suggestion.latitude,
          'long': suggestion.longitude,
        };

        // Handle display vs backend text for Home/Work
        String displayText = suggestion.placeName;
        String backendAddress = suggestion.context.isNotEmpty ? suggestion.context : suggestion.placeName;
        
        if (suggestion.placeName == 'Home' || suggestion.placeName == 'Work') {
          // Show "Home, Address" or "Work, Address" for display, use full address for backend
          displayText = '${suggestion.placeName}, ${suggestion.context.split(',').first}';
          backendAddress = suggestion.context;
        }

        if (controller == _fromController) {
          _fromCoords = coords;
          _fromBackendAddress = backendAddress;
          debugPrint('🟢 From location set: $displayText (backend: $backendAddress)');
          // If 'To' field is also filled, recalculate the route
          if (_toController.text.isNotEmpty && _toCoords != null) {
            _calculateInitialRoute();
          }
        } else if (controller == _toController) {
          _toCoords = coords;
          _toBackendAddress = backendAddress;
          debugPrint('🟢 To location set: $displayText (backend: $backendAddress)');
          // Trigger route calculation
          _calculateInitialRoute();
        }
      },
    );
  }

  Widget _buildRouteInfo() {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2), // Darker, less interactive look
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                _isCalculatingRoute ? Icons.hourglass_empty : Icons.route,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: Text(
                  _isCalculatingRoute
                      ? 'Updating journey...'
                      : (_currentBackendJourneyMinutes ?? _actualJourneyMinutes) != null 
                          ? '${_isRoundtrip ? 'Roundtrip' : 'Journey'}: ${_currentBackendJourneyMinutes ?? _actualJourneyMinutes} mins'
                          : 'Enter your destination',
                  style: AppTheme.titleMedium.copyWith(
                    color: (_currentBackendJourneyMinutes ?? _actualJourneyMinutes) != null ? Colors.white : Colors.white54,
                  ),
                ),
              ),
              if ((_currentBackendJourneyMinutes ?? _actualJourneyMinutes) != null)
                Text(
                  'Arrival: ${_calculateArrivalTime()}',
                  style: AppTheme.titleMedium.copyWith(color: AppTheme.accentLight),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapContainer() {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingXS),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        child: _routePoints.isNotEmpty
            ? RouteMapWidget(
                key: ValueKey('route_${_routePoints.length}_${_routePoints.first}_${_routePoints.last}'),
                routePoints: _routePoints,
                currentPosition: _routePoints.first,
                showCurrentPosition: false,
                mapZoom: null,
                fitBounds: true,
              )
            : RouteMapWidget(
                key: const ValueKey('default_map'),
                routePoints: _fromCoords != null 
                    ? [LatLng(_fromCoords!['lat']!, _fromCoords!['long']!)]
                    : [LatLng(51.5074, -0.1278)], // Fallback to London
                currentPosition: _fromCoords != null 
                    ? LatLng(_fromCoords!['lat']!, _fromCoords!['long']!)
                    : LatLng(51.5074, -0.1278),
                showCurrentPosition: false,
                showCurrentLocationPin: _fromCoords != null && !_isLoadingCurrentLocation,
                mapZoom: _fromCoords != null ? 16.0 : 12.0,
              ),
      ),
    );
  }

  Future<void> _calculateRoundtripRoute() async {
    if (_isCalculatingJourney || _fromCoords == null) return;
    
    setState(() {
      _isCalculatingJourney = true;
    });

    try {
      debugPrint('🔵 Calculating roundtrip route from: $_fromCoords');
      
      // For roundtrip, we use the same coordinates for start and end
      final journeyTime = await BackendService.getDirectJourneyTime(_fromCoords!, _fromCoords!, roundtrip: true);
      
      if (journeyTime != null) {
        setState(() {
          _actualJourneyMinutes = journeyTime;
          _currentBackendJourneyMinutes = journeyTime;
          // Clear any existing to coordinates since this is roundtrip
          _toCoords = _fromCoords; // Set to same as from for roundtrip
        });
        
        // Get initial roundtrip route with 0 extra time
        await _updateRouteWithTime(0);
        
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not calculate roundtrip time')),
          );
        }
      }
    } catch (e) {
      debugPrint('🔴 Roundtrip route calculation error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error calculating roundtrip route: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCalculatingJourney = false;
        });
      }
    }
  }

  void _autoFillDestination() async {
    final now = DateTime.now();
    final hour = now.hour;
    
    try {
      // Auto-fill logic:
      // 1 AM - 1 PM: Going to Work
      // 1 PM - 1 AM: Going Home
      String destinationAddress;
      Map<String, double> destinationCoords;
      
      if (hour >= 1 && hour < 13) {
        // Going to Work
        destinationAddress = await AddressService.getWorkAddress();
        final workCoords = await AddressService.getWorkCoordinates();
        destinationCoords = {
          'lat': workCoords['lat']!,
          'long': workCoords['lng']!,
        };
      } else {
        // Going Home
        destinationAddress = await AddressService.getHomeAddress();
        final homeCoords = await AddressService.getHomeCoordinates();
        destinationCoords = {
          'lat': homeCoords['lat']!,
          'long': homeCoords['lng']!,
        };
      }
      
      debugPrint('🔵 Auto-filling destination: $destinationAddress');
      debugPrint('🔵 Destination coords: $destinationCoords');
      
      // Set the destination in the To field and coordinates
      if (mounted && !_isRoundtrip) {
        final baseText = (hour >= 1 && hour < 13) ? 'Work' : 'Home';
        final displayText = '$baseText, ${destinationAddress.split(',').first}';
        setState(() {
          _toController.text = displayText;
          _toBackendAddress = destinationAddress;
          _toCoords = destinationCoords;
        });
        
        debugPrint('🔵 To field set to: ${_toController.text}');
        debugPrint('🔵 From coords available: ${_fromCoords != null}');
        debugPrint('🔵 To coords set: $_toCoords');
        
        // Wait a bit for UI to update, then trigger route calculation
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted && _fromCoords != null && _toCoords != null) {
            debugPrint('🔵 Triggering route calculation for auto-filled destination');
            _calculateInitialRoute();
          }
        });
      }
    } catch (e) {
      debugPrint('🔴 Error auto-filling destination: $e');
      // Don't auto-fill if there's an error getting addresses
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          AppBackground(
            child: Container(), // Empty container for base background
          ),
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: FloatingParticlesPainter(_particleController.value),
              );
            },
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppTheme.spacingM),
                
                // ReRooe branding header with profile button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXS),
                  child: Row(
                    children: [
                      // ReRoute Logo
                      SizedBox(
                        // This box defines the layout space in the Row.
                        // It's small so it doesn't push other elements down.
                        height: 32,
                        width: 165,
                        child: OverflowBox(
                          // This allows the child (the Image) to be larger
                          // than the SizedBox without being clipped and without
                          // affecting the layout of other widgets in the Row.
                          maxWidth: 200, // Let's give the logo image more space to render
                          maxHeight: 180,
                          child: Image.asset(
                            'assets/ReRoute White.png',
                            fit: BoxFit.contain, // The image will scale to fit the OverflowBox
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Location refresh button
                      GestureDetector(
                        onTap: _getCurrentLocation,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha((255 * 0.15).round()),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withAlpha((255 * 0.25).round()),
                              width: 1,
                            ),
                          ),
                          child: _isLoadingCurrentLocation
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppTheme.accentLight,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.my_location,
                                  color: Colors.white70,
                                  size: 20,
                                ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingS),
                      // Profile button
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/profile'),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha((255 * 0.15).round()),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withAlpha((255 * 0.25).round()),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white70,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: AppTheme.spacingM),
                
                // Location inputs
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXS),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        // From field with swap button
                        _buildFromFieldWithRoundtrip(),
                        const SizedBox(height: AppTheme.spacingS),
                        // Always show To field, but disable when roundtrip
                      _buildToFieldWithHeart(),
                      // Only show route info if journey time is calculated
                      if (_actualJourneyMinutes != null) ...[
                        const SizedBox(height: AppTheme.spacingS),
                        _buildRouteInfo(),
                      ],
                    ],
                  ),
                ),
                
                // Expanded map container - takes all available space
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXS),
                    child: _buildMapContainer(),
                  ),
                ),
                
                                 // Time picker - pinned at bottom
                 Padding(
                   padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXS),
                   child: HorizontalTimePicker(
                     currentTime: _selectedTime,
                     onTimeChanged: _onTimeChanged,
                     onTimeChangeEnd: _onTimeChangeEnd,
                     isEnabled: _actualJourneyMinutes != null,
                   ),
                 ),
                 
                 const SizedBox(height: AppTheme.spacingXS),
                 
                 // Main button - pinned at bottom
                 Padding(
                   padding: const EdgeInsets.fromLTRB(
                     AppTheme.spacingXS, 
                     0, 
                     AppTheme.spacingXS, 
                     AppTheme.spacingM
                   ),
                   child: PrimaryButton(
                       text: _actualJourneyMinutes != null 
                         ? 'Choose Plant & Start ${_isRoundtrip ? 'Roundtrip' : 'Journey'}!' 
                         : _isRoundtrip 
                           ? 'Enter starting location above'
                           : 'Enter destination above',
                     onPressed: _actualJourneyMinutes != null ? _goToPlantSelection : null,
                     isLoading: _isCalculatingJourney || _isCalculatingRoute,
                   ),
                 ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

