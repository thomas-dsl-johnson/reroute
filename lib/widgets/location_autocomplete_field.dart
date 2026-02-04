import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/address_service.dart';

class LocationSuggestion {
  final String placeName;
  final String context;
  final double longitude;
  final double latitude;

  LocationSuggestion({
    required this.placeName,
    required this.context,
    required this.longitude,
    required this.latitude,
  });

  String get displayName => placeName;
  String get simplifiedAddress {
    // Show main place name + area (first part of context)
    if (context.trim().isEmpty) {
      return placeName;
    }
    
    final contextParts = context.split(',');
    if (contextParts.isNotEmpty && contextParts.first.trim().isNotEmpty) {
      return '$placeName, ${contextParts.first.trim()}';
    }
    return placeName;
  }
}

class LocationAutocompleteField extends StatefulWidget {
  final String hintText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Function(LocationSuggestion)? onLocationSelected;
  final bool isToField;
  final VoidCallback? onRoundtripSelected;
  final Function(Function(List<LocationSuggestion>))? onRegisterShowSuggestions;

  const LocationAutocompleteField({
    super.key,
    required this.hintText,
    required this.controller,
    required this.focusNode,
    this.onLocationSelected,
    this.isToField = false,
    this.onRoundtripSelected,
    this.onRegisterShowSuggestions,
  });

  @override
  State<LocationAutocompleteField> createState() => _LocationAutocompleteFieldState();
}

class _LocationAutocompleteFieldState extends State<LocationAutocompleteField> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  List<LocationSuggestion> _suggestions = [];
  bool _isLoading = false;
  Timer? _debounceTimer;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    widget.focusNode.addListener(_onFocusChanged);
    
    // Register the showCustomSuggestions function with the parent
    widget.onRegisterShowSuggestions?.call(showCustomSuggestions);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _removeOverlay();
    widget.controller.removeListener(_onTextChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onTextChanged() {
    _debounceTimer?.cancel();
    
    final text = widget.controller.text.trim();
    
    if (text.isEmpty) {
      // Show home/work/roundtrip suggestions when field is empty
      setState(() {
        _isLoading = true;
      });
      
      _getHomeWorkSuggestionsAsync().then((suggestions) {
        if (mounted && widget.controller.text.trim().isEmpty) {
          setState(() {
            _suggestions = suggestions;
            _isLoading = false;
            _lastQuery = '';
          });
          if (widget.focusNode.hasFocus && _suggestions.isNotEmpty) {
            _showOverlay();
          } else {
            _removeOverlay();
          }
        }
      });
      return;
    }
    
    if (text.length < 2) {
      // Hide all suggestions when only 1 letter is typed
      setState(() {
        _suggestions = [];
        _isLoading = false;
        _lastQuery = '';
      });
      _removeOverlay();
      return;
    }

    // Don't make API call if query hasn't changed
    if (text == _lastQuery) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted || text != widget.controller.text.trim()) return;
      
      _lastQuery = text;
      // Only show API suggestions when 2+ letters are typed
      final apiSuggestions = await _getMapboxSuggestions(text);
      
      if (mounted && text == widget.controller.text.trim()) {
        setState(() {
          _suggestions = apiSuggestions.take(5).toList(); // Only API suggestions
          _isLoading = false;
        });

        if (_suggestions.isNotEmpty && widget.focusNode.hasFocus) {
          _showOverlay();
        } else {
          _removeOverlay();
        }
      }
    });
  }

  Future<List<LocationSuggestion>> _getHomeWorkSuggestionsAsync() async {
    try {
      final homeAddress = await AddressService.getHomeAddress();
      final workAddress = await AddressService.getWorkAddress();
      final homeCoords = await AddressService.getHomeCoordinates();
      final workCoords = await AddressService.getWorkCoordinates();
      
      final suggestions = <LocationSuggestion>[
        LocationSuggestion(
          placeName: 'Home',
          context: homeAddress,
          longitude: homeCoords['lng']!,
          latitude: homeCoords['lat']!,
        ),
        LocationSuggestion(
          placeName: 'Work',
          context: workAddress,
          longitude: workCoords['lng']!,
          latitude: workCoords['lat']!,
        ),
      ];
      
      // Add roundtrip option only for "To" field
      if (widget.isToField) {
        suggestions.insert(0, LocationSuggestion(
          placeName: 'Start a Roundtrip',
          context: '', // Empty context to avoid comma and extra text
          longitude: 0.0, // Dummy coordinates
          latitude: 0.0,
        ));
        
        // Add favorite destinations after Home and Work
        suggestions.addAll([
          LocationSuggestion(
            placeName: 'Hyde Park Corner',
            context: '',
            longitude: 0.0, // Will be geocoded when selected
            latitude: 0.0,
          ),
          LocationSuggestion(
            placeName: 'Oxford Circus',
            context: '',
            longitude: 0.0, // Will be geocoded when selected
            latitude: 0.0,
          ),
        ]);
      }
      
      return suggestions;
    } catch (e) {
      debugPrint('🔴 Error getting home/work suggestions: $e');
      return widget.isToField ? [
        LocationSuggestion(
          placeName: 'Start a Roundtrip',
          context: '', // Empty context to avoid comma and extra text
          longitude: 0.0, // Dummy coordinates
          latitude: 0.0,
        ),
        LocationSuggestion(
          placeName: 'Hyde Park Corner',
          context: '',
          longitude: 0.0, // Will be geocoded when selected
          latitude: 0.0,
        ),
        LocationSuggestion(
          placeName: 'Oxford Circus',
          context: '',
          longitude: 0.0, // Will be geocoded when selected
          latitude: 0.0,
        ),
      ] : [];
    }
  }

  Future<List<LocationSuggestion>> _getMapboxSuggestions(String query) async {
    try {
      const accessToken = 'pk.eyJ1IjoicHJ1bmV5ZSIsImEiOiJjbWJxazMyYXQwMDZmMmpzYXVlOXRpOGpxIn0.o7dTrJqarpbQfpC6Q8lwhA'; // Replace with your actual Mapbox token
      
      // London coordinates for proximity bias
      const londonLat = 51.5074;
      const londonLon = -0.1278;
      
             final url = Uri.parse(
         'https://api.mapbox.com/geocoding/v5/mapbox.places/${Uri.encodeComponent(query)}.json'
       ).replace(queryParameters: {
         'access_token': accessToken,
         'country': 'GB', // UK only
         'proximity': '$londonLon,$londonLat', // Bias towards London
         'limit': '5', // Only request 5 results
         // No 'types' restriction - allows ALL types including buildings, businesses, landmarks
       });

      debugPrint('🔵 Mapbox request: $url');

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List? ?? [];
        
        debugPrint('🟢 Mapbox response: ${features.length} suggestions');

        return features.map<LocationSuggestion>((feature) {
          final placeName = feature['place_name'] as String? ?? '';
          final context = feature['context'] as List? ?? [];
          final coordinates = feature['center'] as List? ?? [0.0, 0.0];
          
          // Extract area context (like "Westminster, London")
          String contextString = '';
          if (context.isNotEmpty) {
            final contextTexts = context
                .map((c) => c['text'] as String?)
                .where((text) => text != null)
                .cast<String>()
                .toList();
            contextString = contextTexts.join(', ');
          }

          return LocationSuggestion(
            placeName: _extractMainPlaceName(placeName),
            context: contextString,
            longitude: (coordinates[0] as num).toDouble(),
            latitude: (coordinates[1] as num).toDouble(),
          );
        }).toList();
      } else {
        debugPrint('🔴 Mapbox error: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('🔴 Mapbox request failed: $e');
      return [];
    }
  }

  String _extractMainPlaceName(String fullName) {
    // Extract just the main part before the first comma
    final parts = fullName.split(',');
    return parts.first.trim();
  }

  void _onFocusChanged() {
    if (!widget.focusNode.hasFocus) {
      // Add a small delay before removing overlay to allow tap events to be processed
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted && !widget.focusNode.hasFocus) {
          _removeOverlay();
        }
      });
    } else {
      // When field gets focus, show appropriate suggestions
      if (widget.controller.text.trim().isEmpty) {
        setState(() {
          _isLoading = true;
        });
        _getHomeWorkSuggestionsAsync().then((suggestions) {
          if (mounted && widget.focusNode.hasFocus) {
            setState(() {
              _suggestions = suggestions;
              _isLoading = false;
            });
            if (_suggestions.isNotEmpty) {
              _showOverlay();
            }
          }
        });
      } else if (_suggestions.isNotEmpty) {
        _showOverlay();
      }
    }
  }

  void _showOverlay() {
    _removeOverlay();
    
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Full screen overlay to capture taps outside
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                // Close overlay when tapping outside
                _removeOverlay();
                widget.focusNode.unfocus();
              },
              child: Container(color: Colors.transparent),
            ),
          ),
          // Suggestions dropdown
          Positioned(
            width: _getTextFieldWidth(),
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 60),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: _suggestions.length * 40.0 + (_suggestions.length - 1) * 1.0, // Dynamic height for exact items
                  constraints: const BoxConstraints(maxHeight: 200), // Cap at 5 items max
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(), // Disable scrolling
                      shrinkWrap: true, // Take only needed space
                      itemCount: _suggestions.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        thickness: 0.5,
                        color: Colors.grey.shade300,
                        indent: 40, // Indent to align with text
                        endIndent: 16,
                      ),
                      itemBuilder: (context, index) {
                        final suggestion = _suggestions[index];
                        // Choose appropriate icon based on suggestion type
                        IconData suggestionIcon;
                        Color iconColor = Colors.grey.shade600;
                        
                        if (suggestion.placeName == 'Start a Roundtrip') {
                          suggestionIcon = Icons.loop_rounded;
                          iconColor = Colors.orange.shade600;
                        } else if (suggestion.placeName == 'Home') {
                          suggestionIcon = Icons.home;
                          iconColor = Colors.blue.shade600;
                        } else if (suggestion.placeName == 'Work') {
                          suggestionIcon = Icons.work;
                          iconColor = Colors.purple.shade600;
                        } else if (suggestion.latitude == 0.0 && suggestion.longitude == 0.0 && suggestion.context.isEmpty) {
                          // This is a favorite destination
                          suggestionIcon = Icons.favorite;
                          iconColor = Colors.red.shade600;
                        } else {
                          suggestionIcon = Icons.location_on;
                        }
                        
                        return SizedBox(
                          height: 40,
                          child: GestureDetector(
                            onTap: () => _selectSuggestion(suggestion),
                            onTapDown: (_) => _selectSuggestion(suggestion),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              color: Colors.transparent,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      suggestionIcon,
                                      size: 16,
                                      color: iconColor,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        suggestion.simplifiedAddress,
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _selectSuggestion(LocationSuggestion suggestion) {
    // Update UI immediately and synchronously
    _removeOverlay();

    // Handle special roundtrip case
    if (suggestion.placeName == 'Start a Roundtrip') {
      widget.focusNode.unfocus();
      widget.onRoundtripSelected?.call();
      return;
    }

    // Determine display text immediately
    String displayText;
    if (suggestion.placeName == 'Home' || suggestion.placeName == 'Work') {
      displayText = suggestion.context; // Just the address
    } else {
      displayText = suggestion.simplifiedAddress; // Regular suggestions
    }

    // Temporarily remove listener to prevent firing a new search on selection
    widget.controller.removeListener(_onTextChanged);
    widget.controller.text = displayText;
    widget.controller.addListener(_onTextChanged);

    widget.focusNode.unfocus();

    // Handle geocoding and callback asynchronously without blocking UI
    _geocodeAndCallback(suggestion, displayText);
  }

  void _geocodeAndCallback(LocationSuggestion suggestion, String displayText) async {
    // Always use the Mapbox coordinates immediately for instant map updates
    // Mapbox coordinates are already accurate enough for route calculation
    final lat = suggestion.latitude;
    final lng = suggestion.longitude;
    
    debugPrint('🟢 Using Mapbox coordinates immediately: lat=$lat, lng=$lng');

    // Create suggestion with coordinates and call callback immediately
    final geocodedSuggestion = LocationSuggestion(
      placeName: suggestion.placeName,
      context: suggestion.context,
      longitude: lng,
      latitude: lat,
    );

    // Call the callback immediately for instant map updates
    widget.onLocationSelected?.call(geocodedSuggestion);
  }

  double _getTextFieldWidth() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      return renderBox.size.width;
    }
    return MediaQuery.of(context).size.width - 32;
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void showCustomSuggestions(List<LocationSuggestion> customSuggestions) {
    if (mounted) {
      setState(() {
        _suggestions = customSuggestions;
        _isLoading = false;
      });
      
      // Focus the field and show overlay
      widget.focusNode.requestFocus();
      if (_suggestions.isNotEmpty) {
        _showOverlay();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withAlpha((255 * 0.1).round()),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withAlpha((255 * 0.2).round()),
          ),
        ),
        child: TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: const TextStyle(
              color: Colors.white38,
              fontWeight: FontWeight.w600,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: InputBorder.none,
            suffixIcon: _isLoading
                ? Container(
                    width: 20,
                    height: 20,
                    padding: const EdgeInsets.all(12),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white54),
                    ),
                  )
                : widget.controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54),
                        onPressed: () {
                          widget.controller.clear();
                          _removeOverlay();
                        },
                      )
                    : const Icon(Icons.search, color: Colors.white54),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
          ),
        ),
      ),
    );
  }
} 