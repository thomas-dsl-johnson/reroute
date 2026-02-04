import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import 'package:flutter_map/flutter_map.dart';
import 'plant_selection_page.dart';
import 'theme/app_theme.dart';
import 'widgets/navigation_bottom_sheet.dart';
import 'widgets/route_map_widget.dart';

import 'services/navigation_service.dart';
import 'services/osm_data_service.dart';

class RouteMapPage extends StatefulWidget {
  const RouteMapPage({super.key});

  @override
  State<RouteMapPage> createState() => _RouteMapPageState();
}

class _RouteMapPageState extends State<RouteMapPage>
    with TickerProviderStateMixin {
  late AnimationController _routeController;
  late Animation<double> _routeAnimation;
  late MapController _mapController;
  
  PlantType? selectedPlant;
  Map<String, dynamic>? routeInfo;
  List<LatLng> routePoints = [];
  List<LatLng> completedPoints = [];
  LatLng currentPosition = LatLng(51.5074, -0.1278); // Default London
  bool isLoadingRoute = true;
  bool isLoadingOSMData = false;
  bool hasOSMData = false;
  int currentTimeMinutes = 0;
  bool isNavigationStarted = false;
  
  // Navigation mode toggle - true for GPS, false for animation
  // TOGGLE THIS VALUE: Change to true for real GPS navigation, false for animation demo
  bool useGPSNavigation = false;
  
  // GPS navigation state
  LatLng? _lastKnownGPSPosition;
  bool _isListeningToGPS = false;
  bool _isMapReady = false;
  
  // Camera animation
  late AnimationController _cameraMoveController;
  Animation<LatLng>? _cameraMoveAnimation;
  
  // Navigation state
  List<NavigationInstruction> navigationInstructions = [];
  NavigationInstruction? currentInstruction;
  List<NavigationInstruction> upcomingInstructions = [];
  int currentRouteIndex = 0;
  double currentBearing = 0.0; // Direction in degrees

  // Distance-based animation
  List<double> _cumulativeDistances = [];
  double _totalRouteDistance = 0.0;

  @override
  void initState() {
    super.initState();
    
    _mapController = MapController();
    
    // For animation-based navigation
    _routeController = AnimationController(
      duration: const Duration(seconds: 45), // 45 second animation
      vsync: this,
    );
    _routeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _routeController,
      curve: Curves.linear,
    ));
    _routeAnimation.addListener(_updateCurrentPosition);
    _routeController.addStatusListener(_onAnimationStatusChanged);

    // For smooth camera movement in GPS navigation
    _cameraMoveController = AnimationController(
      duration: const Duration(milliseconds: 800), // Smooth 800ms pan
      vsync: this,
    );
    _cameraMoveController.addListener(() {
      if (_cameraMoveAnimation != null && mounted) {
        // On each tick of the animation, move the map to the interpolated position
        _mapController.move(_cameraMoveAnimation!.value, _mapController.camera.zoom);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // This ensures the map widget is rendered before we try to control it
      if (mounted) {
        setState(() {
          _isMapReady = true;
        });
      }
    });
    
    // Route data will be loaded from didChangeDependencies when arguments are available
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get the arguments from route
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    selectedPlant = args?['plantType'] as PlantType?;
    routeInfo = args?['routeInfo'] as Map<String, dynamic>?;
    
    // Use passed route data instead of loading static
    final passedRoutePoints = args?['routePoints'] as List<LatLng>?;
    final passedRouteData = args?['routeData'] as Map<String, dynamic>?;
    
    // Debug: Check what we're getting for navigation instructions
    debugPrint('🔵 Raw navigation instructions data: ${args?['navigationInstructions']?.runtimeType}');
    debugPrint('🔵 Navigation instructions value: ${args?['navigationInstructions']}');
    
    // Try to cast navigation instructions with better error handling
    List<NavigationInstruction>? passedNavigationInstructions;
    try {
      final rawInstructions = args?['navigationInstructions'];
      if (rawInstructions is List<NavigationInstruction>) {
        passedNavigationInstructions = rawInstructions;
        debugPrint('🟢 Successfully cast ${passedNavigationInstructions.length} navigation instructions');
      } else if (rawInstructions is List) {
        debugPrint('🔴 Navigation instructions is a List but not List<NavigationInstruction>, type: ${rawInstructions.runtimeType}');
        debugPrint('🔴 First item type: ${rawInstructions.isNotEmpty ? rawInstructions.first.runtimeType : 'empty list'}');
      } else {
        debugPrint('🔴 Navigation instructions is not a List: ${rawInstructions?.runtimeType}');
      }
    } catch (e) {
      debugPrint('🔴 Error casting navigation instructions: $e');
    }
    
    if (passedRoutePoints != null && passedRoutePoints.isNotEmpty) {
      setState(() {
        routePoints = passedRoutePoints;
        currentPosition = passedRoutePoints.first;
        isLoadingRoute = false;
      });
      
      // Calculate cumulative distances for uniform animation speed
      _calculateCumulativeDistances(passedRoutePoints);
      
      // Use pre-generated navigation instructions if available
      if (passedNavigationInstructions != null && passedNavigationInstructions.isNotEmpty) {
        debugPrint('🟢 Using pre-generated navigation instructions with real street names!');
        debugPrint('🟢 Found ${passedNavigationInstructions.length} pre-generated instructions');
        debugPrint('🟢 First instruction: "${passedNavigationInstructions.first.instruction}" on "${passedNavigationInstructions.first.streetName}"');
        setState(() {
          navigationInstructions = passedNavigationInstructions!;
          currentInstruction = passedNavigationInstructions.first;
          upcomingInstructions = NavigationService.getUpcomingInstructions(passedNavigationInstructions, 0);
          isLoadingOSMData = false;
          hasOSMData = true;
        });
      } else {
        // Fallback: Check if OSM data is already available
        final osmCacheInfo = OSMDataService.getCacheInfo();
        final hasPreloadedOSM = osmCacheInfo['has_data'] == true;
        
        if (hasPreloadedOSM) {
          debugPrint('🟢 OSM data already available from pre-loading!');
          // Generate initial instructions with fallback names
          final initialInstructions = NavigationService.generateInstructions(passedRoutePoints);
          // Then immediately update them with real street names from pre-loaded OSM data
          final instructionsWithRealNames = NavigationService.updateInstructionsWithRealStreetNames(
            initialInstructions,
            passedRoutePoints,
          );
          setState(() {
            navigationInstructions = instructionsWithRealNames;
            currentInstruction = instructionsWithRealNames.isNotEmpty ? instructionsWithRealNames.first : null;
            upcomingInstructions = NavigationService.getUpcomingInstructions(instructionsWithRealNames, 0);
            isLoadingOSMData = false;
            hasOSMData = true;
          });
          debugPrint('🟢 Navigation instructions generated with pre-loaded real street names!');
        } else {
          debugPrint('🔵 OSM data not yet loaded, showing loading state...');
          setState(() {
            isLoadingOSMData = true;
            hasOSMData = false;
          });
          
          // Generate initial navigation instructions (without real street names)
          final initialInstructions = NavigationService.generateInstructions(passedRoutePoints);
          setState(() {
            navigationInstructions = initialInstructions;
            currentInstruction = initialInstructions.isNotEmpty ? initialInstructions.first : null;
            upcomingInstructions = NavigationService.getUpcomingInstructions(initialInstructions, 0);
          });
          
          // Wait for OSM data or download it if not started
          _waitForOrDownloadOSMData(passedRoutePoints);
        }
      }
      
      // Center map on route after a delay to ensure widget is rendered
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
                      try {
              _mapController.move(passedRoutePoints.first, 17.0);
            } catch (e) {
              debugPrint('🔴 Failed to center map: $e');
              // Retry after a longer delay
              Future.delayed(const Duration(milliseconds: 1000), () {
                if (mounted) {
                  try {
                    _mapController.move(passedRoutePoints.first, 17.0);
                  } catch (e) {
                    debugPrint('🔴 Failed to center map on retry: $e');
                  }
                }
              });
            }
        }
      });
      
      debugPrint('🟢 Route loaded from passed data: ${passedRoutePoints.length} points');
      if (passedRouteData != null) {
        debugPrint('🟢 Route metadata: duration=${passedRouteData['duration']}ms, distance=${passedRouteData['distance']}m');
      }
    } else {
      // No route data passed - this shouldn't happen in normal flow
      debugPrint('🔴 No route data passed, cannot display route');
      setState(() {
        isLoadingRoute = false;
      });
    }
  }

  @override
  void dispose() {
    _routeController.removeStatusListener(_onAnimationStatusChanged);
    _routeController.dispose();
    _cameraMoveController.dispose(); // Dispose the new controller
    _stopGPSNavigation(); // Stop GPS tracking when disposing
    super.dispose();
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      debugPrint('🎉 Journey animation completed! Auto-completing...');
      
      // Auto-complete the journey as successful after a short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _completeJourney(true); // Automatically complete as successful
        }
      });
    }
  }

  void _startNavigation() async {
    setState(() {
      isNavigationStarted = true;
    });
    
    if (useGPSNavigation) {
      // Start GPS-based navigation
      await _startGPSNavigation();
      debugPrint('🟢 GPS Navigation started!');
    } else {
      // Start animation-based navigation
      if (mounted) {
        _routeController.forward();
      }
      debugPrint('🟢 Animation Navigation started!');
    }
  }

  void _completeJourney(bool completed) {
    Navigator.pushReplacementNamed(
      context, 
      '/journey_complete',
      arguments: {
        'completed': completed,
        'plantType': selectedPlant ?? PlantType.thyme,
        'routeInfo': routeInfo,
      },
    );
  }

  String _getGrowthStageText() {
    if (useGPSNavigation) {
      // GPS-based navigation status
      if (currentRouteIndex == 0) {
        return 'GPS navigation started 📍';
      } else if (currentRouteIndex < routePoints.length * 0.25) {
        return 'Following your path 🌱';
      } else if (currentRouteIndex < routePoints.length * 0.5) {
        return 'Making good progress 🌿';
      } else if (currentRouteIndex < routePoints.length * 0.75) {
        return 'Almost halfway there 🌳';
      } else if (currentRouteIndex < routePoints.length - 1) {
        return 'Nearly at destination! 🌟';
      } else {
        return 'Arriving at destination! 🎯';
      }
    } else {
      // Animation-based navigation status  
      final progress = _routeAnimation.value;
      
      if (progress < 0.1) {
        return 'Your seed has been planted 🌱';
      } else if (progress < 0.25) {
        return 'First sprouts are appearing 🌱';
      } else if (progress < 0.4) {
        return 'Your plant is taking root 🌿';
      } else if (progress < 0.6) {
        return 'Healthy growth in progress 🌿';
      } else if (progress < 0.8) {
        return 'Your plant is flourishing 🌳';
      } else if (progress < 0.95) {
        return 'Almost a fully grown plant! 🌳';
      } else {
        return 'Beautiful, healthy plant ready! 🌟';
      }
    }
  }

  String _getNavigationProgressText() {
    if (navigationInstructions.isEmpty) {
      return 'Following your route...';
    }
    
    // Find how many instructions have been passed based on current route index
    int completedInstructions = 0;
    for (final instruction in navigationInstructions) {
      if (instruction.pointIndex <= currentRouteIndex) {
        completedInstructions++;
      } else {
        break;
      }
    }
    
    // Don't count the destination instruction in total
    final totalTurns = math.max(1, navigationInstructions.length - 1);
    final completedTurns = math.min(completedInstructions, totalTurns);
    
    if (completedTurns >= totalTurns) {
      return 'Almost there! Following final approach';
    }
    
    return 'Turn $completedTurns of $totalTurns completed';
  }

  // Wait for OSM data if it's being loaded, or start loading if it's not
  Future<void> _waitForOrDownloadOSMData(List<LatLng> routePoints) async {
    // First, wait up to 10 seconds for OSM data to arrive (if it's being downloaded)
    for (int i = 0; i < 50; i++) { // Check every 200ms for 10 seconds
      await Future.delayed(const Duration(milliseconds: 200));
      
      if (!mounted) return;
      
      final osmCacheInfo = OSMDataService.getCacheInfo();
      if (osmCacheInfo['has_data'] == true) {
        debugPrint('🟢 OSM data became available while waiting!');
        _updateInstructionsWithOSMData(routePoints);
        return;
      }
    }
    
    // If still no OSM data after 10 seconds, start downloading it ourselves
    debugPrint('🔵 OSM data not available after waiting, downloading now...');
    await _downloadOSMDataForNavigation(routePoints);
  }

  // Update instructions when OSM data becomes available
  void _updateInstructionsWithOSMData(List<LatLng> routePoints) {
    if (!mounted) return;
    
    try {
      // Use the new method to update existing instructions with real street names
      final updatedInstructions = NavigationService.updateInstructionsWithRealStreetNames(
        navigationInstructions,
        routePoints,
      );
      
      setState(() {
        navigationInstructions = updatedInstructions;
        currentInstruction = updatedInstructions.isNotEmpty ? updatedInstructions.first : null;
        upcomingInstructions = NavigationService.getUpcomingInstructions(updatedInstructions, currentRouteIndex);
        isLoadingOSMData = false;
        hasOSMData = true;
      });
      
      debugPrint('🟢 Navigation instructions updated with real street names!');
    } catch (e) {
      debugPrint('🔴 Error updating instructions with OSM data: $e');
      setState(() {
        isLoadingOSMData = false;
        hasOSMData = false;
      });
    }
  }

  // Download OSM data for the route area and regenerate instructions with real street names
  Future<void> _downloadOSMDataForNavigation(List<LatLng> routePoints) async {
    debugPrint('🔵 Downloading OSM data for turn-by-turn navigation...');
    
    try {
      final osmSuccess = await OSMDataService.downloadAreaData(
        routePoints.first, 
        routePoints.last
      );
      
      if (osmSuccess) {
        debugPrint('🟢 OSM data downloaded successfully for navigation');
        
        // Small delay to show loading animation
        await Future.delayed(const Duration(milliseconds: 500));
        
        // Use the helper method to update instructions
        _updateInstructionsWithOSMData(routePoints);
      } else {
        debugPrint('🔴 Failed to download OSM data, using fallback street names');
        if (mounted) {
          setState(() {
            isLoadingOSMData = false;
            hasOSMData = false;
          });
        }
      }
    } catch (e) {
      debugPrint('🔴 Error downloading OSM data: $e');
      if (mounted) {
        setState(() {
          isLoadingOSMData = false;
          hasOSMData = false;
        });
      }
    }
  }

  void _calculateCumulativeDistances(List<LatLng> points) {
    if (points.length < 2) {
      _cumulativeDistances = [];
      _totalRouteDistance = 0;
      return;
    }

    _cumulativeDistances = [0.0];
    _totalRouteDistance = 0.0;
    
    for (int i = 1; i < points.length; i++) {
      final distance = Geolocator.distanceBetween(
        points[i - 1].latitude,
        points[i - 1].longitude,
        points[i].latitude,
        points[i].longitude,
      );
      _totalRouteDistance += distance;
      _cumulativeDistances.add(_totalRouteDistance);
    }
    
    debugPrint('🔵 Calculated route distances: ${_cumulativeDistances.length} segments, total: ${_totalRouteDistance.toStringAsFixed(0)}m');
  }

  // GPS Navigation Methods
  Future<void> _startGPSNavigation() async {
    try {
      // Check permission first
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('🔴 Location permissions denied');
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        debugPrint('🔴 Location permissions permanently denied');
        return;
      }

      // Get initial position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      
      _lastKnownGPSPosition = LatLng(position.latitude, position.longitude);
      setState(() {
        currentPosition = _lastKnownGPSPosition!;
      });
      
      // Start listening to position updates
      _isListeningToGPS = true;
      _listenToGPSUpdates();
      
      debugPrint('🟢 GPS navigation started at: $_lastKnownGPSPosition');
    } catch (e) {
      debugPrint('🔴 Failed to start GPS navigation: $e');
    }
  }

  void _listenToGPSUpdates() {
    if (!_isListeningToGPS) return;
    
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 5, // Update every 5 meters
    );

    Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (Position position) {
        if (!mounted || !isNavigationStarted || !useGPSNavigation) return;
        
        final newPosition = LatLng(position.latitude, position.longitude);
        _updateGPSPosition(newPosition);
      },
      onError: (error) {
        debugPrint('🔴 GPS position stream error: $error');
      },
    );
  }

  void _updateGPSPosition(LatLng newPosition) {
    if (!mounted || routePoints.isEmpty) return;
    
    setState(() {
      _lastKnownGPSPosition = newPosition;
      currentPosition = newPosition;
      
      // Find closest point on route and update progress
      _updateGPSProgress(newPosition);
      
      // Update bearing based on movement (only if we've moved significantly)
      if (_lastKnownGPSPosition != null) {
        final distanceMoved = Geolocator.distanceBetween(
          _lastKnownGPSPosition!.latitude,
          _lastKnownGPSPosition!.longitude,
          newPosition.latitude,
          newPosition.longitude,
        );
        
        if (distanceMoved > 2) { // Only update bearing if moved more than 2 meters
          const distance = Distance();
          currentBearing = distance.bearing(_lastKnownGPSPosition!, newPosition);
        }
      }
    });
    
    // Follow current position with camera during GPS navigation
    if (_isMapReady && mounted) {
      // Animate the camera smoothly to the new position
      final currentCenter = _mapController.camera.center;
      _cameraMoveAnimation = LatLngTween(
        begin: currentCenter,
        end: newPosition,
      ).animate(CurvedAnimation(
        parent: _cameraMoveController,
        curve: Curves.easeInOut,
      ));
      _cameraMoveController.forward(from: 0.0);
    }
  }

  void _updateGPSProgress(LatLng gpsPosition) {
    if (routePoints.isEmpty) return;
    
    // Find the closest point on the route
    double minDistance = double.infinity;
    int closestIndex = 0;
    
    for (int i = 0; i < routePoints.length; i++) {
      final distance = Geolocator.distanceBetween(
        gpsPosition.latitude,
        gpsPosition.longitude,
        routePoints[i].latitude,
        routePoints[i].longitude,
      );
      
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }
    
    // Update current route index and completed points
    currentRouteIndex = closestIndex;
    completedPoints = routePoints.take(closestIndex + 1).toList();
    
    // Update navigation instructions based on GPS position
    if (navigationInstructions.isNotEmpty) {
      currentInstruction = NavigationService.getCurrentInstruction(
        navigationInstructions, 
        currentRouteIndex,
      );
      upcomingInstructions = NavigationService.getUpcomingInstructions(
        navigationInstructions, 
        currentRouteIndex,
      );
    }
    
    // Calculate estimated time based on progress
    final progress = closestIndex / (routePoints.length - 1);
    final totalTime = routeInfo?['totalTime'] ?? 60;
    currentTimeMinutes = (progress * totalTime).round();
    
    debugPrint('🔵 GPS Progress: $closestIndex/${routePoints.length} (${(progress * 100).toStringAsFixed(1)}%)');
  }

  void _stopGPSNavigation() {
    _isListeningToGPS = false;
    debugPrint('🔴 GPS navigation stopped');
  }

  void _updateCurrentPosition() {
    if (routePoints.isEmpty || !isNavigationStarted || _cumulativeDistances.length < 2) return;
    
    // Only update position via animation if not using GPS navigation
    if (useGPSNavigation) return;
    
    final progress = _routeAnimation.value;
    final totalTime = routeInfo?['totalTime'] ?? 60; // Actual total journey time in minutes
    
    setState(() {
      currentTimeMinutes = (progress * totalTime).round();
      
      // Calculate current position along the route using distance-based progress
      if (progress <= 0) {
        currentPosition = routePoints.first;
        completedPoints = [];
        currentRouteIndex = 0;
        // Initial bearing from first point to second
        if (routePoints.length > 1) {
          const distance = Distance();
          currentBearing = distance.bearing(routePoints[0], routePoints[1]);
        }
      } else if (progress >= 1) {
        currentPosition = routePoints.last;
        completedPoints = List.from(routePoints);
        currentRouteIndex = routePoints.length - 1;
        // Final bearing from second-to-last to last point
        if (routePoints.length > 1) {
          const distance = Distance();
          currentBearing = distance.bearing(routePoints[routePoints.length - 2], routePoints.last);
        }
      } else {
        // Distance-based interpolation for uniform speed
        final targetDistance = progress * _totalRouteDistance;
        
        // Find which segment contains this distance
        final segmentIndex = _cumulativeDistances.lastIndexWhere((d) => d <= targetDistance);
        
        currentRouteIndex = segmentIndex;
        final nextIndex = (segmentIndex + 1).clamp(0, routePoints.length - 1);
        
        // Calculate progress within this segment
        final segmentStartDistance = _cumulativeDistances[segmentIndex];
        final segmentEndDistance = _cumulativeDistances[nextIndex];
        final segmentLength = segmentEndDistance - segmentStartDistance;
        final segmentProgress = (segmentLength > 0.1) 
            ? (targetDistance - segmentStartDistance) / segmentLength 
            : 0.0;
        
        // Interpolate between points based on actual progress within segment
        final current = routePoints[segmentIndex];
        final next = routePoints[nextIndex];
        
        final lat = current.latitude + (next.latitude - current.latitude) * segmentProgress;
        final lng = current.longitude + (next.longitude - current.longitude) * segmentProgress;
        
        currentPosition = LatLng(lat, lng);
        completedPoints = routePoints.take(segmentIndex + 1).toList();
        if (segmentProgress > 0) {
          completedPoints.add(currentPosition);
        }
        
        // Calculate bearing for icon rotation
        if (nextIndex < routePoints.length) {
          const distance = Distance();
          currentBearing = distance.bearing(current, next);
        }
      }
      
      // Update navigation instructions
      if (navigationInstructions.isNotEmpty) {
        currentInstruction = NavigationService.getCurrentInstruction(
          navigationInstructions, 
          currentRouteIndex,
        );
        upcomingInstructions = NavigationService.getUpcomingInstructions(
          navigationInstructions, 
          currentRouteIndex,
        );
      }
      
      // Follow current position with camera during navigation
      if (isNavigationStarted && mounted) {
        try {
          _mapController.move(currentPosition, 17.0); // Use fixed zoom instead of camera.zoom
        } catch (e) {
          2+2;
        }
      }
    });
  }

  Widget _buildFlutterMap() {
    return RouteMapWidget(
      mapController: _mapController,
      routePoints: routePoints,
      completedPoints: completedPoints,
      currentPosition: currentPosition,
      animationValue: _routeAnimation.value,
      isNavigationStarted: isNavigationStarted,
      currentBearing: currentBearing,
      showCurrentPosition: true,
      mapZoom: 17.0,
    );
  }

  Widget _buildTopStatusCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Status icon with animation
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: isLoadingOSMData
                    ? SizedBox(
                        key: const ValueKey('loading'),
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Icon(
                        key: ValueKey(isNavigationStarted ? 'navigation' : 'route'),
                        isNavigationStarted ? Icons.navigation : Icons.route,
                        color: Colors.white,
                        size: 20,
                      ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Text(
                    key: ValueKey('${isLoadingOSMData}_${isNavigationStarted}_${hasOSMData}_${_routeAnimation.value.toStringAsFixed(2)}'),
                    isLoadingOSMData
                        ? 'Preparing your growing journey...'
                        : isNavigationStarted
                            ? _getGrowthStageText()
                            : hasOSMData
                                ? 'Perfect conditions for growth 🌿'
                                : 'Ready to plant your seed 🌱',
                    style: AppTheme.titleMedium.copyWith(fontSize: 14),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  key: ValueKey('${isNavigationStarted}_$currentTimeMinutes'),
                  isNavigationStarted
                      ? '$currentTimeMinutes/${routeInfo?['totalTime'] ?? 60} min'
                      : isLoadingOSMData
                          ? 'Loading...'
                          : 'Ready',
                  style: AppTheme.titleMedium.copyWith(color: AppTheme.accentLight),
                ),
              ),
            ],
          ),
          // Navigation progress info with animation
          if (routePoints.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppTheme.spacingXS),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  key: ValueKey('${isNavigationStarted}_${hasOSMData}_${navigationInstructions.length}_$currentRouteIndex'),
                  isLoadingOSMData
                      ? 'Finding the best soil for your plant...'
                      : isNavigationStarted
                          ? _getNavigationProgressText()
                          : '${navigationInstructions.length} turns ahead • Ready to grow',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Full screen map as background
          isLoadingRoute
              ? Container(
                  color: AppTheme.primaryDark,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryMedium,
                    ),
                  ),
                )
              : _buildFlutterMap(),

          // Top status card overlay
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                child: _buildTopStatusCard(),
              ),
            ),
          ),

          // Navigation bottom sheet overlay
          NavigationBottomSheet(
            currentInstruction: currentInstruction,
            upcomingInstructions: upcomingInstructions,
            onStop: () => _completeJourney(false),
            onComplete: () => _completeJourney(true),
            onStart: _startNavigation,
            isNavigationStarted: isNavigationStarted,
            isLoadingOSMData: isLoadingOSMData,
          ),
        ],
      ),
    );
  }
}

// Custom Tween for animating LatLng positions
class LatLngTween extends Tween<LatLng> {
  LatLngTween({required LatLng begin, required LatLng end})
      : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) {
    return LatLng(
      begin!.latitude + (end!.latitude - begin!.latitude) * t,
      begin!.longitude + (end!.longitude - begin!.longitude) * t,
    );
  }
} 