import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:collection/collection.dart';
import '../painters/plant_painter.dart';
import '../plant_selection_page.dart';
import '../theme/app_theme.dart';
import '../services/backend_service.dart';

class ProfileGardenTab extends StatefulWidget {
  final List<Map<String, String>>? favoriteDestinations;
  
  const ProfileGardenTab({
    super.key,
    this.favoriteDestinations,
  });

  // Static method to clear cache from external classes
  static void clearCache() {
    _ProfileGardenTabState.clearCache();
  }

  @override
  State<ProfileGardenTab> createState() => _ProfileGardenTabState();
}

class _ProfileGardenTabState extends State<ProfileGardenTab> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _historyKey = GlobalKey();
  late AnimationController _highlightController;
  late Animation<double> _highlightAnimation;
  int? _highlightedCardIndex;
  
  // Animation and keys for friend cards
  late AnimationController _friendHighlightController;
  late Animation<double> _friendHighlightAnimation;
  int? _highlightedFriendCardIndex;
  final List<GlobalKey> _friendCardKeys = [];

  bool _isLoading = true;
  List<Map<String, dynamic>>? _backendJourneys;
  
  // Auto-refresh timer
  Timer? _refreshTimer;
  
  // Static cache to persist across tab switches
  static List<Map<String, dynamic>>? _cachedBackendJourneys;
  
  // Static method to clear cache when new journey is completed
  static void clearCache() {
    _cachedBackendJourneys = null;
  }
  
  // Beautiful friends activity with unique avatars and achievements
  static final List<Map<String, dynamic>> _friendsActivity = [
    {
      'friendName': 'Sarah',
      'avatar': '👩‍💼',
      'type': PlantType.cherryTree,
      'plantedDate': DateTime.now().subtract(const Duration(hours: 3)),
      'journeyTime': 22,
      'route': 'King\'s Cross → Camden Market',
      'isRoundtrip': false,
      'achievement': 'Morning Warrior',
      'color': const Color(0xFFE74C3C),
    },
    {
      'friendName': 'Alex',
      'avatar': '👨‍🎨',
      'type': PlantType.sunflower,
      'plantedDate': DateTime.now().subtract(const Duration(hours: 8)),
      'journeyTime': 18,
      'route': 'Shoreditch High Street',
      'isRoundtrip': true,
      'achievement': 'Explorer',
      'color': const Color(0xFF3498DB),
    },
    {
      'friendName': 'Maya',
      'avatar': '👩‍🔬',
      'type': PlantType.lavender,
      'plantedDate': DateTime.now().subtract(const Duration(days: 1)),
      'journeyTime': 35,
      'route': 'Home → Hyde Park Corner',
      'isRoundtrip': false,
      'achievement': 'Nature Lover',
      'color': const Color(0xFF9B59B6),
    },
  ];
  
  // Get default destinations from profile settings structure
  List<Map<String, String>> get _defaultDestinations {
    // Backend service now handles deduplication and limiting to 5
    return widget.favoriteDestinations ?? [
      {'to': 'Hyde Park Corner'},
      {'to': 'Camden Market'},
      {'to': 'Shoreditch High Street'},
      {'to': 'Greenwich Observatory'},
      {'to': 'Hampstead Heath'},
    ];
  }
  
  static final List<Map<String, dynamic>> _fallbackUserPlants = [
    {
      'type': PlantType.cherryTree,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 2)),
      'journeyTime': 25,
    },
    {
      'type': PlantType.sunflower,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 5)),
      'journeyTime': 18,
    },
    {
      'type': PlantType.bonsai,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 11)),
      'journeyTime': 32,
    },
    {
      'type': PlantType.rose,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 15)),
      'journeyTime': 22,
    },
    {
      'type': PlantType.lavender,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 22)),
      'journeyTime': 28,
    },
    {
      'type': PlantType.thyme,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 25)),
      'journeyTime': 15,
    },
    {
      'type': PlantType.cactus,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 30)),
      'journeyTime': 35,
    },
    {
      'type': PlantType.oakTree,
      'growth': 1.0,
      'plantedDate': DateTime.now().subtract(const Duration(days: 45)),
      'journeyTime': 40,
    },
  ];

  // Get user plants (static + backend combined)
  List<Map<String, dynamic>> get _userPlants {
    List<Map<String, dynamic>> allPlants = List.from(_fallbackUserPlants);
    
    // Add plants from actual backend journeys with real data
    if (_backendJourneys != null && _backendJourneys!.isNotEmpty) {
      List<Map<String, dynamic>> backendPlants = [];
      
      for (int i = 0; i < _backendJourneys!.length && i < 5; i++) {
        var journey = _backendJourneys![i];
        
        // Parse timestamp from backend
        DateTime plantedDate = DateTime.now();
        try {
          if (journey['when'] != null) {
            if (journey['when'] is Map && journey['when']['\$date'] != null) {
              plantedDate = DateTime.parse(journey['when']['\$date']);
            } else if (journey['when'] is String) {
              plantedDate = DateTime.parse(journey['when']);
            }
          }
        } catch (e) {
          debugPrint('🔴 Error parsing timestamp: $e');
          plantedDate = DateTime.now().subtract(Duration(hours: i));
        }

        
        // Get plant type from journey data
        PlantType plantType = PlantType.thyme; // Default
        String plantName = journey['plant']?.toString() ?? 'Thyme';
        for (PlantType type in PlantType.values) {
          if (PlantData.fromType(type).name.toLowerCase() == plantName.toLowerCase()) {
            plantType = type;
            break;
          }
        }
        
        // Limit Thyme to max 2 plants
        if (plantType == PlantType.thyme) {
          int thymeCount = backendPlants.where((p) => p['type'] == PlantType.thyme).length;
          if (thymeCount >= 2) {
            continue; // Skip this plant if we already have 2 Thymes
          }
        }
        
        // Use actual duration from journey, not calculated average!
        int actualDuration = journey['duration'] ?? 30;
        
        backendPlants.add({
          'type': plantType,
          'growth': 1.0,
          'plantedDate': plantedDate,
          'journeyTime': actualDuration, // Real duration, not average!
          'isBackendPlant': true,
        });
      }
      
      // Insert at beginning (most recent)
      allPlants.insertAll(0, backendPlants);
    }
    
    // Sort by planted date (newest first)
    allPlants.sort((a, b) => (b['plantedDate'] as DateTime).compareTo(a['plantedDate'] as DateTime));
    return allPlants;
  }

  @override
  void initState() {
    super.initState();
    _highlightController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _highlightAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _highlightController,
      curve: Curves.easeInOut,
    ));
    
    // Initialize friend card animation controller
    _friendHighlightController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _friendHighlightAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _friendHighlightController,
      curve: Curves.easeInOut,
    ));
    
    // Create global keys for each friend card
    if (_friendCardKeys.isEmpty) {
      for (int i = 0; i < _friendsActivity.length; i++) {
        _friendCardKeys.add(GlobalKey());
      }
    }
    
    // Use cached data if available
    if (_cachedBackendJourneys != null) {
      _backendJourneys = _cachedBackendJourneys;
      _isLoading = false;
    } else {
      _loadBackendStats();
    }
    
    // Start auto-refresh timer for checking new plants every 2 seconds
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _checkForUpdates();
      }
    });
  }

  Future<void> _checkForUpdates() async {
    try {
      final newJourneys = await BackendService.getActualJourneys();
      
      if (mounted && _hasNewJourneys(newJourneys)) {
        debugPrint('🔄 Garden: Found new journeys, refreshing...');
        setState(() {
          _backendJourneys = newJourneys;
          _cachedBackendJourneys = newJourneys;
        });
      }
    } catch (e) {
      // Silently fail - don't spam logs for network issues during auto-refresh
      debugPrint('🔴 Garden auto-refresh error: $e');
    }
  }

  bool _hasNewJourneys(List<Map<String, dynamic>>? newJourneys) {
    if (newJourneys == null && _backendJourneys == null) return false;
    if (newJourneys == null || _backendJourneys == null) return true;
    if (newJourneys.length != _backendJourneys!.length) return true;

    // Create a set of unique "signatures" for each journey
    // A journey is unique based on its plant, duration, and timestamp.
    final currentSignatures = _backendJourneys!
        .map((j) => '${j['plant']}-${j['duration']}-${j['when']}')
        .toSet();
        
    final newSignatures = newJourneys
        .map((j) => '${j['plant']}-${j['duration']}-${j['when']}')
        .toSet();

    // If the sets of signatures are not identical, there are new journeys.
    return !SetEquality().equals(currentSignatures, newSignatures);
  }

  Future<void> _loadBackendStats() async {
    try {
      final journeys = await BackendService.getActualJourneys();
      
      if (mounted) {
        setState(() {
          _backendJourneys = journeys;
          _cachedBackendJourneys = journeys; // Cache for future tab switches
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('🔴 Error loading backend journeys: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _highlightController.dispose();
    _friendHighlightController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _scrollToHistoryCard(int plantIndex) {
    // Set the highlighted card and start animation
    setState(() {
      _highlightedCardIndex = plantIndex;
    });
    
    // Start card highlight animation - longer duration for better visibility
    _highlightController.forward().then((_) {
      _highlightController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _highlightedCardIndex = null;
          });
        }
      });
    });

    // Find the history section and scroll to the specific card
    final RenderBox? historyRenderBox = _historyKey.currentContext?.findRenderObject() as RenderBox?;
    if (historyRenderBox != null) {
      // Calculate position: header height + spacing + (card height + margin) * index
      const double headerHeight = 100; // Approximate height of history section header
      const double cardHeight = 110; // Increased height for better text layout
      const double cardMargin = 8; // Margin between cards
      final double targetPosition = historyRenderBox.localToGlobal(Offset.zero).dy - 100 + 
          headerHeight + (cardHeight + cardMargin) * plantIndex;
      
      _scrollController.animateTo(
        targetPosition,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollToFriendCard(int friendIndex) {
    setState(() {
      _highlightedFriendCardIndex = friendIndex;
    });

    // Start card highlight animation
    _friendHighlightController.forward().then((_) {
      _friendHighlightController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _highlightedFriendCardIndex = null;
          });
        }
      });
    });

    // Scroll to the specific card
    if (_friendCardKeys.length > friendIndex) {
      final key = _friendCardKeys[friendIndex];
      if (key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          alignment: 0.1, // Align near the top of the viewport
        );
      }
    }
  }

  String _simplifyAddress(String address) {
    // Remove everything after the first comma for cleaner display
    return address.split(',').first.trim();
  }

  String _getTimeAgoText(DateTime plantedDate) {
    final now = DateTime.now();
    final difference = now.difference(plantedDate);
    
    // Check if it's the same calendar day
    final isSameDay = now.year == plantedDate.year && 
                      now.month == plantedDate.month && 
                      now.day == plantedDate.day;
    
    if (isSameDay) {
      // Same calendar day
      if (difference.inHours < 1) {
        return '${difference.inMinutes}min ago';
      } else {
        return 'Today';
      }
    } else if (difference.inHours < 24) {
      // Less than 24 hours but different calendar day
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return '1 day ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  static String _getTimeAgoTextStatic(DateTime plantedDate) {
    final now = DateTime.now();
    final difference = now.difference(plantedDate);
    
    // Check if it's the same calendar day
    final isSameDay = now.year == plantedDate.year && 
                      now.month == plantedDate.month && 
                      now.day == plantedDate.day;
    
    if (isSameDay) {
      // Same calendar day
      if (difference.inHours < 1) {
        return '${difference.inMinutes}min ago';
      } else {
        return 'Today';
      }
    } else if (difference.inHours < 24) {
      // Less than 24 hours but different calendar day
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return '1 day ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  String _getRouteForPlant(int index) {
    final plant = _userPlants[index];
    
    // For backend plants, try to use actual favorite routes
    if (plant['isBackendPlant'] == true) {
      // Use favorite destinations from the profile page
      debugPrint('🔵 Garden: Getting route for backend plant $index, favorites: ${widget.favoriteDestinations?.length}');
      if (widget.favoriteDestinations?.isNotEmpty == true) {
        final favoriteIndex = index % widget.favoriteDestinations!.length;
        final favorite = widget.favoriteDestinations![favoriteIndex];
        final fromSimplified = _simplifyAddress(favorite['from'] ?? '');
        final toSimplified = _simplifyAddress(favorite['to'] ?? '');
        
        // Check if it's a roundtrip (from and to are the same)
        if (fromSimplified.toLowerCase().trim() == toSimplified.toLowerCase().trim()) {
          final route = '$fromSimplified (roundtrip)';
          debugPrint('🟢 Garden: Using roundtrip route: $route');
          return route;
        } else {
          final route = '$fromSimplified → $toSimplified';
          debugPrint('🟢 Garden: Using route: $route');
          return route;
        }
      }
      debugPrint('🟡 Garden: No favorites available, using fallback');
      
      // Fallback to generic names if no favorites available
      final recentRoutes = [
        'Recent Journey',
        'Your Walking Route', 
        'Journey Completed',
        'Latest Adventure',
        'Your Route',
      ];
      return recentRoutes[index % recentRoutes.length];
    }
    
    // For static plants, use varied starting points and destinations
    final startingPoints = [
      'Home',
      'King\'s Cross', 
      'London Bridge',
      'Paddington Station',
      'Victoria Station',
      'Liverpool Street',
      'Waterloo Station',
      'Work',
    ];
    
    final destinations = _defaultDestinations;
    final startPoint = startingPoints[index % startingPoints.length];
    
    if (index < destinations.length && destinations[index]['to'] != null) {
      return '$startPoint → ${destinations[index]['to']}';
    }
    // Fallback for any plants beyond available destinations
    final fallbackDestinations = ['Hyde Park', 'Regent\'s Park', 'Greenwich Park', 'Richmond Park'];
    return '$startPoint → ${fallbackDestinations[index % fallbackDestinations.length]}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppTheme.spacingXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Community Garden", style: AppTheme.titleLarge.copyWith(color: Colors.white, fontSize: 24)),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            "A curated selection of the beautiful plants you've nurtured on your journeys.",
            style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildGardenView(),
          const SizedBox(height: AppTheme.spacingXL),
          _buildFriendsActivity(),
          const SizedBox(height: AppTheme.spacingXL),
          _buildPlantingHistory(),
        ],
      ),
    );
  }

  Widget _buildGardenView() {
    return Container(
      height: 320,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(
        panEnabled: true,
        scaleEnabled: true,
        minScale: 0.8,
        maxScale: 3.0,
        boundaryMargin: const EdgeInsets.all(20),
        clipBehavior: Clip.antiAlias,
        constrained: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double gardenWidth = constraints.maxWidth;
            final double gardenHeight = constraints.maxHeight;
            final double tileWidth = math.min(gardenWidth, gardenHeight) / 6;

            final combinedPlants = [..._userPlants, ..._friendsActivity];

            return SizedBox(
              width: gardenWidth,
              height: gardenHeight,
              child: Stack(
                children: List.generate(combinedPlants.length, (index) {
                  final plant = combinedPlants[index];
                  final isUserPlant = index < _userPlants.length;

                  final double goldenAngle = math.pi * (3 - math.sqrt(5));
                  final double maxRadius = math.min(gardenWidth, gardenHeight) * 0.4;
                  final double radius = math.sqrt(index + 1) * (maxRadius / math.sqrt(combinedPlants.length + 1));
                  final double angle = index * goldenAngle;

                  final centerX = gardenWidth / 2;
                  final centerY = gardenHeight / 2;

                  final x = centerX + radius * math.cos(angle) - (tileWidth / 2);
                  final y = centerY + radius * math.sin(angle) - (tileWidth / 2);

                  final clampedX = x.clamp(0.0, gardenWidth - tileWidth);
                  final clampedY = y.clamp(0.0, gardenHeight - tileWidth);

                  return Positioned(
                    left: clampedX,
                    top: clampedY,
                    width: tileWidth,
                    height: tileWidth,
                    child: Transform.scale(
                      scale: 1.2,
                      child: _GardenPlantWidget(
                        plantType: plant['type'] as PlantType,
                        growth: isUserPlant ? plant['growth'] as double : 1.0,
                        plantedDate: plant['plantedDate'] as DateTime,
                        onTap: () {
                          if (isUserPlant) {
                            _scrollToHistoryCard(index);
                          } else {
                            final friendIndex = index - _userPlants.length;
                            _scrollToFriendCard(friendIndex);
                          }
                        },
                      ),
                    ),
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFriendsActivity() {
    if (_friendsActivity.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Beautiful header with gradient
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.05),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF74C69D), Color(0xFF52B788)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.group, color: Colors.white, size: 20),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Friends",
                      style: AppTheme.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "See what your community is growing",
                      style: AppTheme.bodySmall.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_friendsActivity.length} Active',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        // Modern friend cards with floating design
        ...List.generate(_friendsActivity.length, (index) {
          final friend = _friendsActivity[index];
          final plantData = PlantData.fromType(friend['type'] as PlantType);
          final plantedDate = friend['plantedDate'] as DateTime;
          final timeAgo = DateTime.now().difference(plantedDate);
          final journeyTime = friend['journeyTime'] as int;
          final friendName = friend['friendName'] as String;
          final avatar = friend['avatar'] as String;
          final achievement = friend['achievement'] as String;
          final friendColor = friend['color'] as Color;
          final route = friend['route'] as String;
          final isRoundtrip = friend['isRoundtrip'] as bool;
          
          String timeAgoText;
          if (timeAgo.inHours < 1) {
            timeAgoText = '${timeAgo.inMinutes}min ago';
          } else if (timeAgo.inHours < 24) {
            timeAgoText = '${timeAgo.inHours}h ago';
          } else {
            timeAgoText = '${timeAgo.inDays}d ago';
          }

          final displayRoute = isRoundtrip ? '${route.split(' → ').first} (roundtrip)' : route;

          return Container(
            key: _friendCardKeys.length > index ? _friendCardKeys[index] : null,
            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
            child: AnimatedBuilder(
              animation: _friendHighlightAnimation,
              builder: (context, child) {
                final isHighlighted = _highlightedFriendCardIndex == index;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXS),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Main card with glass morphism effect
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacingL),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              friendColor.withValues(alpha: 0.15),
                              friendColor.withValues(alpha: 0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusL),
                          border: Border.all(
                            color: friendColor.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: friendColor.withValues(alpha: 0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                            if (isHighlighted)
                              BoxShadow(
                                color: friendColor.withValues(alpha: 0.7 * _friendHighlightAnimation.value),
                                blurRadius: 10 * _friendHighlightAnimation.value,
                                spreadRadius: 2 * _friendHighlightAnimation.value,
                              ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Friend info header
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Beautiful avatar
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        friendColor.withValues(alpha: 0.8),
                                        friendColor.withValues(alpha: 0.6),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: friendColor.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      avatar,
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppTheme.spacingM),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        friendName,
                                        style: AppTheme.titleMedium.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        timeAgoText,
                                        style: AppTheme.bodySmall.copyWith(
                                          color: Colors.white60,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Achievement Badge on the right
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: friendColor.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: friendColor.withValues(alpha: 0.4)),
                                  ),
                                  child: Text(
                                    achievement.toUpperCase(),
                                    style: AppTheme.bodySmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.spacingM),
                            // Plant achievement
                            Container(
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(AppTheme.radiusM),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                              ),
                              child: Row(
                                children: [
                                  // Plant emoji with glow
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: plantData.primaryColor.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: plantData.primaryColor.withValues(alpha: 0.3),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      plantData.emoji,
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spacingM),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Grew ${plantData.name}',
                                          style: AppTheme.titleMedium.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.timer_outlined,
                                              size: 14,
                                              color: Colors.white60,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${journeyTime}min journey',
                                              style: AppTheme.bodySmall.copyWith(
                                                color: Colors.white60,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Icon(
                                              isRoundtrip ? Icons.loop : Icons.route,
                                              size: 14,
                                              color: Colors.white60,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                displayRoute,
                                                style: AppTheme.bodySmall.copyWith(
                                                  color: Colors.white60,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPlantingHistory() {
    return Column(
      key: _historyKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, color: Colors.white70, size: 20),
            const SizedBox(width: AppTheme.spacingS),
            Text(
              "Our Shared Journeys",
              style: AppTheme.titleLarge.copyWith(color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingS),
        Text(
          "A tapestry of our collective paths",
          style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: AppTheme.spacingM),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _userPlants.length,
          itemBuilder: (context, index) {
            final plant = _userPlants[index];
            final plantData = PlantData.fromType(plant['type'] as PlantType);
            final plantedDate = plant['plantedDate'] as DateTime;
            final formattedDate = DateFormat('MMMM d, yyyy').format(plantedDate);
            final journeyTime = plant['journeyTime'] as int;
            final route = _getRouteForPlant(index);
            final isHighlighted = _highlightedCardIndex == index;



            return AnimatedBuilder(
              animation: _highlightAnimation,
              builder: (context, child) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    plantData.primaryColor.withValues(alpha: 0.25),
                    plantData.primaryColor.withValues(alpha: 0.15),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
                border: Border.all(color: plantData.primaryColor.withValues(alpha: 0.5)),
                    boxShadow: isHighlighted ? [
                      BoxShadow(
                        color: plantData.primaryColor.withValues(alpha: 0.8 * _highlightAnimation.value),
                        blurRadius: 6 * _highlightAnimation.value,
                        spreadRadius: 0,
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.5 * _highlightAnimation.value),
                        blurRadius: 4 * _highlightAnimation.value,
                        spreadRadius: 0,
                      ),
                      BoxShadow(
                        color: plantData.primaryColor.withValues(alpha: 0.4 * _highlightAnimation.value),
                        blurRadius: 8 * _highlightAnimation.value,
                        spreadRadius: 0,
                      ),
                    ] : null,
              ),
              child: Row(
                children: [
                  Container(
                        width: 50,
                        height: 50,
                    decoration: BoxDecoration(
                      color: plantData.primaryColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: plantData.primaryColor.withValues(alpha: 0.5)),
                    ),
                    child: Center(
                          child: Text(plantData.emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                  Expanded(
                    child: Text(
                      plantData.name,
                      style: AppTheme.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                      Text(
                        formattedDate,
                        style: AppTheme.bodySmall.copyWith(color: Colors.white70),
                      ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.access_time, size: 14, color: Colors.white60),
                                const SizedBox(width: 4),
                                Text(
                                  '${journeyTime}min',
                                  style: AppTheme.bodySmall.copyWith(color: Colors.white60),
                                ),
                                const Spacer(),
                      Text(
                        _getTimeAgoText(plantedDate),
                        style: AppTheme.bodySmall.copyWith(color: Colors.white54),
                      ),
                    ],
                  ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.route, size: 14, color: Colors.white60),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    route,
                                    style: AppTheme.bodySmall.copyWith(color: Colors.white60),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingS),
                ],
              ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _GardenPlantWidget extends StatelessWidget {
  final PlantType plantType;
  final double growth;
  final DateTime plantedDate;
  final VoidCallback? onTap;

  const _GardenPlantWidget({
    required this.plantType,
    required this.growth,
    required this.plantedDate,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final plantData = PlantData.fromType(plantType);
    final formattedDate = DateFormat('MMM d, yyyy').format(plantedDate);

    return Tooltip(
      message: '${plantData.name}\nPlanted: $formattedDate\n${_ProfileGardenTabState._getTimeAgoTextStatic(plantedDate)}\n\nTap to view journey details',
      textStyle: AppTheme.bodySmall.copyWith(
        color: AppTheme.primaryDark, 
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      preferBelow: false,
      child: GestureDetector(
        onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: CustomPaint(
          painter: PlantPainter(growth, plantType, true),
          child: Container(),
          ),
        ),
      ),
    );
  }
}

