import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RouteMapWidget extends StatefulWidget {
  final List<LatLng> routePoints;
  final List<LatLng> completedPoints;
  final LatLng currentPosition;
  final double animationValue;
  final bool isNavigationStarted;
  final double currentBearing;
  final bool showCurrentPosition;
  final double? mapZoom;
  final bool fitBounds;
  final bool showCurrentLocationPin;
  final MapController? mapController;

  const RouteMapWidget({
    super.key,
    required this.routePoints,
    this.completedPoints = const [],
    required this.currentPosition,
    this.animationValue = 0.0,
    this.isNavigationStarted = false,
    this.currentBearing = 0.0,
    this.showCurrentPosition = true,
    this.mapZoom = 17.0,
    this.fitBounds = false,
    this.showCurrentLocationPin = false,
    this.mapController,
  });

  @override
  State<RouteMapWidget> createState() => _RouteMapWidgetState();
}

class _RouteMapWidgetState extends State<RouteMapWidget> {
  late MapController _mapController;
  bool _isMapReady = false;

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();
    
    // Center map on route after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateMapView();
      // Consider map ready after a short delay
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() {
            _isMapReady = true;
          });
        }
      });
    });
  }

  @override
  void didUpdateWidget(RouteMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Update map view if route points changed
    if (oldWidget.routePoints != widget.routePoints && widget.routePoints.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateMapView();
      });
    }
    
    // Follow current position during navigation
    if (widget.isNavigationStarted && 
        oldWidget.currentPosition != widget.currentPosition) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          if (mounted) {
            _mapController.move(widget.currentPosition, widget.mapZoom ?? 17.0);
          }
        } catch (e) {
          debugPrint('🔴 Failed to follow position: $e');
        }
      });
    }
  }

  void _updateMapView() {
    if (widget.routePoints.isNotEmpty && mounted) {
      // Ensure MapController is ready before using it
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          if (widget.fitBounds && widget.routePoints.length > 1) {
            _fitMapToBounds();
          } else {
            try {
              _mapController.move(widget.currentPosition, widget.mapZoom ?? 17.0);
            } catch (e) {
              debugPrint('🔴 MapController not ready: $e');
              // Retry after a longer delay
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  try {
                    _mapController.move(widget.currentPosition, widget.mapZoom ?? 17.0);
                  } catch (e) {
                    debugPrint('🔴 MapController still not ready: $e');
                  }
                }
              });
            }
          }
        }
      });
    }
  }

  void _fitMapToBounds() {
    if (widget.routePoints.isEmpty) return;
    
    debugPrint('🔵 Fitting map to bounds for ${widget.routePoints.length} points');
    
    // Calculate bounds of the route
    double minLat = widget.routePoints.first.latitude;
    double maxLat = widget.routePoints.first.latitude;
    double minLng = widget.routePoints.first.longitude;
    double maxLng = widget.routePoints.first.longitude;
    
    for (final point in widget.routePoints) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }
    
    debugPrint('🔵 Route bounds: lat($minLat, $maxLat), lng($minLng, $maxLng)');
    
    // Add padding (larger padding for better visibility)
    const padding = 0.002; // Roughly 200m
    minLat -= padding;
    maxLat += padding;
    minLng -= padding;
    maxLng += padding;
    
    // Calculate center and zoom level
    final centerLat = (minLat + maxLat) / 2;
    final centerLng = (minLng + maxLng) / 2;
    final center = LatLng(centerLat, centerLng);
    
    // Calculate appropriate zoom level based on bounds
    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final maxDiff = math.max(latDiff, lngDiff);
    
    // Improved zoom calculation for better route visibility
    double zoom = 16.0; // Default zoom
    if (maxDiff > 0.05) {
      zoom = 11.0; // Very wide area (>5km)
    } else if (maxDiff > 0.03) {
      zoom = 12.0; // Wide area (3-5km)
    } else if (maxDiff > 0.02) {
      zoom = 13.0; // Medium-wide area (2-3km)  
    } else if (maxDiff > 0.015) {
      zoom = 14.0; // Medium area (1.5-2km)
    } else if (maxDiff > 0.01) {
      zoom = 15.0; // Close area (1-1.5km)
    } else if (maxDiff > 0.005) {
      zoom = 16.0; // Very close area (0.5-1km)
    } else if (maxDiff > 0.002) {
      zoom = 17.0; // Extremely close (200-500m)
    } else {
      zoom = 18.0; // Ultra close (<200m)
    }
    
    debugPrint('🟢 Setting map center: $center, zoom: $zoom (maxDiff: $maxDiff)');
    
    // Safely move map with error handling
    try {
      _mapController.move(center, zoom);
      
      // Give tiles a moment to load to prevent white background
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) {
          try {
            _mapController.move(center, zoom);
          } catch (e) {
            debugPrint('🔴 Second move failed: $e');
          }
        }
      });
    } catch (e) {
      debugPrint('🔴 Initial move failed: $e');
      // Retry after delay
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          try {
            _mapController.move(center, zoom);
          } catch (e) {
            debugPrint('🔴 Retry move failed: $e');
          }
        }
      });
    }
  }

  @override
  void dispose() {
    if (widget.mapController == null) {
      _mapController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: widget.currentPosition,
            initialZoom: widget.mapZoom ?? 17.0,
            minZoom: 10.0,
            maxZoom: 19.0,
            backgroundColor: const Color(0xFFF8F9FA),
          ),
          children: [
            // High-quality CartoDB Voyager tiles
            TileLayer(
              urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.example.drping',
              maxZoom: 19,
              retinaMode: RetinaMode.isHighDensity(context),
              additionalOptions: const {
                'attribution': '© OpenStreetMap contributors © CARTO',
              },
            ),
            
            // Full route
            if (widget.routePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  // White outline for contrast
                  Polyline(
                    points: widget.routePoints,
                    strokeWidth: 12.0,
                    color: Colors.white.withValues(alpha: 0.8),
                    strokeCap: StrokeCap.round,
                    strokeJoin: StrokeJoin.round,
                  ),
                  // Main route line
                  Polyline(
                    points: widget.routePoints,
                    strokeWidth: 8.0,
                    color: const Color(0xFF607D8B),
                    strokeCap: StrokeCap.round,
                    strokeJoin: StrokeJoin.round,
                  ),
                ],
              ),
            
            // Completed route
            if (widget.completedPoints.length > 1)
              PolylineLayer(
                polylines: [
                  // White outline for visibility
                  Polyline(
                    points: widget.completedPoints,
                    strokeWidth: 14.0,
                    color: Colors.white,
                    strokeCap: StrokeCap.round,
                    strokeJoin: StrokeJoin.round,
                  ),
                  // Main completed route
                  Polyline(
                    points: widget.completedPoints,
                    strokeWidth: 10.0,
                    color: const Color(0xFF00E676),
                    strokeCap: StrokeCap.round,
                    strokeJoin: StrokeJoin.round,
                  ),
                ],
              ),
            
            // Markers
            MarkerLayer(
              markers: [
                // Current location pin (show when not navigating and showCurrentLocationPin is true)
                if (widget.showCurrentLocationPin && !widget.isNavigationStarted)
                  Marker(
                    point: widget.currentPosition,
                    width: 40,
                    height: 50,
                    child: _buildCurrentLocationPin(),
                  ),
                
                // Route markers (only show if we have an actual route with multiple points)
                if (widget.routePoints.length > 1) ...[
                  // Start marker (pin icon)
                  Marker(
                    point: widget.routePoints.first,
                    width: 40,
                    height: 50,
                    child: _buildStartPin(),
                  ),
                  
                  // End marker (flag icon)
                  Marker(
                    point: widget.routePoints.last,
                    width: 35,
                    height: 35,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF5722), Color(0xFFE64A19)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.flag,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
                
                // Current position marker (only show if enabled and navigating)
                if (widget.showCurrentPosition && widget.isNavigationStarted)
                  Marker(
                    point: widget.currentPosition,
                    width: 45,
                    height: 45,
                    child: _buildCurrentPositionMarker(),
                  ),
              ],
            ),
          ],
        ),
        
        // Loading overlay when map is not ready
        if (!_isMapReady)
          Container(
            color: const Color(0xFFF8F9FA),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF40916C).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.map,
                      color: Color(0xFF40916C),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(
                    color: Color(0xFF40916C),
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Loading map...',
                    style: TextStyle(
                      color: Color(0xFF40916C),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCurrentLocationPin() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.person,
        color: Colors.white,
        size: 16,
      ),
    );
  }

  Widget _buildStartPin() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00E676), Color(0xFF00C853)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.location_on,
        color: Colors.white,
        size: 16,
      ),
    );
  }

  Widget _buildCurrentPositionMarker() {
    final pulseScale = 1.0 + 0.2 * math.sin(widget.animationValue * 8);
    return Transform.scale(
      scale: pulseScale,
      child: Transform.rotate(
        angle: widget.isNavigationStarted ? widget.currentBearing * (math.pi / 180) : 0,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00BCD4).withValues(alpha: 0.5),
                blurRadius: 12,
                offset: const Offset(0, 0),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.navigation,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
} 