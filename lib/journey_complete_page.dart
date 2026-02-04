import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'plant_selection_page.dart';
import 'painters/plant_painter.dart';
import 'painters/floating_particles_painter.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'widgets/profile_garden_tab.dart';
import 'widgets/route_map_widget.dart';
import 'services/backend_service.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:latlong2/latlong.dart';
import 'dart:io';
import 'dart:typed_data';

class JourneyCompletePage extends StatefulWidget {
  const JourneyCompletePage({super.key});

  @override
  State<JourneyCompletePage> createState() => _JourneyCompletePageState();
}

class _JourneyCompletePageState extends State<JourneyCompletePage>
    with TickerProviderStateMixin {
  late AnimationController _plantGrowthController;
  late AnimationController _particleController;
  late Animation<double> _plantGrowthAnimation;
  late Animation<double> _scaleAnimation;
  final ScreenshotController _screenshotController = ScreenshotController();
  
  // Positive completion messages - shown randomly
  static const List<Map<String, String>> _positiveMessages = [
    {
      "title": "🔥 Burning Visceral Fat",
      "message": "You're targeting dangerous fat around organs that increases diabetes risk!"
    },
    {
      "title": "🧬 Outsmarting Your Genes", 
      "message": "Even with genetic predisposition, your walking 'turns down' diabetes genes!"
    },
    {
      "title": "❤️ Protecting Your Heart",
      "message": "Regular walking shields you from the heart disease risk that comes with prediabetes!"
    },
    {
      "title": "🌡️ Fighting Inflammation",
      "message": "Every step reduces chronic inflammation that leads to insulin resistance!"
    },
    {
      "title": "📊 Joining the Movement",
      "message": "You're taking control like 1 in 5 UK adults managing diabetes and prediabetes!"
    },
    {
      "title": "🔋 Boosting Cell Function",
      "message": "Your cells are getting better at absorbing glucose and stabilizing blood sugar!"
    },
  ];
  
  // Motivational message for incomplete journeys
  static const Map<String, String> _motivationalMessage = {
    "title": "💪 Every Step Counts",
    "message": "Don't worry! Consistency beats perfection. We know you'll complete your next journey!"
  };

  @override
  void initState() {
    super.initState();
    
    _plantGrowthController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _plantGrowthAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _plantGrowthController,
      curve: Curves.easeOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _plantGrowthController,
      curve: Curves.elasticOut,
    ));
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    
    // Send journey data to backend
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sendJourneyDataToBackend();
    });
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _plantGrowthController.forward();
      }
    });
  }

  @override
  void dispose() {
    _plantGrowthController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _sendJourneyDataToBackend() async {
    try {
      final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final bool isCompleted = arguments?['completed'] ?? true;
      final PlantType selectedPlant = arguments?['plantType'] ?? PlantType.thyme;
      final Map<String, dynamic>? routeInfo = arguments?['routeInfo'];
      
      if (routeInfo != null) {
        // Extract data from route info
        final dynamic totalTimeValue = routeInfo['totalTime'];
        int duration = 0;
        
        if (totalTimeValue is int) {
          duration = totalTimeValue;
        } else if (totalTimeValue is String) {
          final RegExp regExp = RegExp(r'\d+');
          final String? match = regExp.firstMatch(totalTimeValue)?.group(0);
          duration = int.tryParse(match ?? '') ?? 0;
        }
        
        // Calculate distance (assuming 0.05 km/min walking speed)
        final double distance = duration * 0.05;
        
        // Calculate green score (simple estimation based on time and completion)
        final double greenScore = isCompleted ? (duration * 0.1) : (duration * 0.05);
        
        // Get plant name
        final String plantName = PlantData.fromType(selectedPlant).name;
        
        debugPrint('🔵 Sending journey data to backend: $plantName, ${duration}min, ${distance}km, completed: $isCompleted');
        
        // Send to backend
        final success = await BackendService.registerJourney(
          duration: duration,
          distance: distance,
          plant: plantName,
          greenScore: greenScore,
          completed: isCompleted,
        );
        
        if (success) {
          debugPrint('🟢 Journey data sent to backend successfully');
          // Clear cached data so garden refreshes with new journey
          ProfileGardenTab.clearCache();
        } else {
          debugPrint('🔴 Failed to send journey data to backend');
        }
      }
    } catch (e) {
      debugPrint('🔴 Error sending journey data to backend: $e');
    }
  }

  void _goToStatsPage() {
    // Navigate to profile page with stats tab selected (index 0)
    // Remove all routes until we get back to journey setup page
    Navigator.pushNamedAndRemoveUntil(
      context, 
      '/profile',
      (route) => route.isFirst, // Keep only the first route (journey setup)
      arguments: {'initialTabIndex': 0}, // Stats tab is index 0
    );
  }

  Widget _buildHealthStatCard({required IconData icon, required String label, required String value, required Color color}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.6), color.withValues(alpha: 0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingM, horizontal: AppTheme.spacingS),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: AppTheme.spacingXS),
          Text(
            label, 
            style: AppTheme.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppTheme.spacingXS),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppTheme.radiusS),
            ),
            child: Text(
              value, 
              style: AppTheme.bodyMedium.copyWith(
                color: Colors.white, 
                fontWeight: FontWeight.bold,
                fontSize: 13,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantDisplay(bool isCompleted, PlantType selectedPlant) {
    return AnimatedBuilder(
      animation: _plantGrowthAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: 250,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((255 * 0.3).round()),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: CustomPaint(
              painter: PlantPainter(
                isCompleted ? _plantGrowthAnimation.value : 0.0,
                selectedPlant,
                isCompleted,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _shareJourney() async {
    try {
      final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final bool isCompleted = arguments?['completed'] ?? true;
      final PlantType selectedPlant = arguments?['plantType'] ?? PlantType.thyme;
      final Map<String, dynamic>? routeInfo = arguments?['routeInfo'];
      
      debugPrint('🔵 Direct Share - from: ${routeInfo?['from']}, to: ${routeInfo?['to']}, minutes: ${routeInfo?['totalTime']}');
      
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                ),
                SizedBox(width: 12),
                Text('Generating image...'),
              ],
            ),
            backgroundColor: Color(0xFF27AE60),
            duration: Duration(seconds: 2),
          ),
        );
      }
      
      // Generate the image directly
      final Uint8List imageBytes = await _screenshotController.captureFromWidget(
        MediaQuery(
          data: MediaQuery.of(context),
          child: _ShareCardWidget(
            isCompleted: isCompleted,
            plantType: selectedPlant,
            routeInfo: routeInfo,
          ),
        ),
        pixelRatio: 3.0,
      );
      
      // Save to temporary file
      final directory = await getTemporaryDirectory();
      final String fileName = 'reroute_journey_${DateTime.now().millisecondsSinceEpoch}.png';
      final File imageFile = File('${directory.path}/$fileName');
      await imageFile.writeAsBytes(imageBytes);
      
      // Create personalized share message
      final String from = routeInfo?['from'] ?? 'Start';
      final String to = routeInfo?['to'] ?? 'Destination';
      final dynamic totalTimeValue = routeInfo?['totalTime'] ?? routeInfo?['journeyTime'] ?? 0;
      int minutes = 0;
      
      if (totalTimeValue is int) {
        minutes = totalTimeValue;
      } else if (totalTimeValue is String) {
        final RegExp regExp = RegExp(r'\d+');
        final String? match = regExp.firstMatch(totalTimeValue)?.group(0);
        minutes = int.tryParse(match ?? '') ?? 0;
      }
      
      String shareMessage;
      if (from.toLowerCase().trim() == to.toLowerCase().trim()) {
        // Roundtrip
        shareMessage = 'Just completed a ${minutes}min roundtrip walk to $from with ReRoute!';
      } else {
        // Linear route
        shareMessage = 'Just walked from $from to $to in ${minutes}min with ReRoute!';
      }
      
      // Share the image
      await Share.shareXFiles(
        [XFile(imageFile.path)],
        text: shareMessage,
      );
      
      debugPrint('🟢 Image shared successfully: $fileName');
      
    } catch (e) {
      debugPrint('🔴 Error sharing journey: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error sharing journey. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildBottomActionButtons() {
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final bool isCompleted = arguments?['completed'] ?? true;
    
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Row(
        children: [
          // Share button - circular but styled like weekly report
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isCompleted ? const LinearGradient(
                colors: [
                  Color(0xFF74C69D), // AppTheme.accent
                  Color(0xFFB5E2C7), // AppTheme.accentLight
                ],
              ) : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.grey.shade400,
                  Colors.grey.shade500,
                  Colors.grey.shade600,
                ],
              ),
              boxShadow: isCompleted ? [
                const BoxShadow(
                  color: Color(0x4074C69D), // Accent color shadow
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ] : [],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: isCompleted ? _shareJourney : null,
                child: Icon(
                  Icons.share,
                  color: isCompleted ? Colors.white : Colors.grey.shade300,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          // Weekly report button - expanded
          Expanded(
            child: PrimaryButton(
              text: 'View Weekly Report',
              icon: Icons.analytics,
              onPressed: _goToStatsPage,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final bool isCompleted = arguments?['completed'] ?? true;
    final PlantType selectedPlant = arguments?['plantType'] ?? PlantType.thyme;
    final Map<String, dynamic>? routeInfo = arguments?['routeInfo'];
    
    // Extract just the number from the total time (can be int or string)
    // routeInfo contains all the route data passed from journey setup
    final dynamic totalTimeValue = routeInfo?['totalTime'];
    int minutes = 0;
    
    debugPrint('🔵 Journey Complete - routeInfo keys: ${routeInfo?.keys.toList()}');
    debugPrint('🔵 Journey Complete - totalTime value: $totalTimeValue (${totalTimeValue.runtimeType})');
    
    if (totalTimeValue is int) {
      minutes = totalTimeValue;
    } else if (totalTimeValue is String) {
      // Extract number from string (e.g., "Total 23 minutes walking" -> 23)
      final RegExp regExp = RegExp(r'\d+');
      final String? match = regExp.firstMatch(totalTimeValue)?.group(0);
      minutes = int.tryParse(match ?? '') ?? 0;
    }
    
    // If totalTime is still 0, try journeyTime as fallback
    if (minutes == 0) {
      final journeyTimeValue = routeInfo?['journeyTime'];
      if (journeyTimeValue is int) {
        minutes = journeyTimeValue;
        debugPrint('🟡 Using journeyTime as fallback: $minutes');
      }
    }
    
    debugPrint('🔵 Journey Complete - final calculated minutes: $minutes');
    
    // Calculate estimated calories, steps, and blood sugar impact
    // More accurate calorie calculation using distance if available
    int calories = (minutes * 0.04 * 70).round(); // Fallback: time-based
    if (routeInfo?['routeData'] != null) {
      final routeData = routeInfo!['routeData'] as Map<String, dynamic>;
      final distanceMeters = routeData['distance'];
      if (distanceMeters != null && distanceMeters is num) {
        // Walking burns ~0.04 calories per meter per kg, assume 70kg average
        calories = (distanceMeters * 0.04 * 70 / 1000).round(); // Convert to kcal
        debugPrint('🟢 Using distance-based calorie calculation: ${distanceMeters}m = $calories kcal');
      }
    }
    
    // More accurate step calculation using distance if available
    int steps = (minutes * 35).round(); // Fallback: 35 steps per minute
    if (routeInfo?['routeData'] != null) {
      final routeData = routeInfo!['routeData'] as Map<String, dynamic>;
      final distanceMeters = routeData['distance'];
      if (distanceMeters != null && distanceMeters is num) {
        // Average stride length: 0.76m for adults, so ~1.32 steps per meter
        steps = (distanceMeters * 1.32).round();
        debugPrint('🟢 Using distance-based step calculation: ${distanceMeters}m = $steps steps');
      }
    }
    
    final int bloodSugarReduction = (minutes * 0.2).round(); // Estimated mg/dL reduction
    
    // Get random positive message or motivational message
    final Map<String, String> healthMessage = isCompleted
        ? _positiveMessages[math.Random().nextInt(_positiveMessages.length)]
        : _motivationalMessage;
    
    final String completionMessage = isCompleted
        ? 'You walked $minutes minutes! 🌱'
        : 'Journey ended early - but that\'s okay! 🌿';
    
    // Enhanced gradients for success/failure states
    final gradientColors = isCompleted 
        ? [
            AppTheme.primaryDark,
            AppTheme.primaryMedium,
            AppTheme.primaryLight,
          ]
        : [
            const Color(0xFF5A2D2D),
            const Color(0xFF4A1A1A),
            const Color(0xFF2D1515),
          ];
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: Stack(
          children: [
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXL),
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.spacingXXL),
                    PageHeader(
                      title: isCompleted ? 'Journey Complete!' : 'Journey Ended Early',
                      subtitle: completionMessage,
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    // Health stats row
                    if (isCompleted) ...[
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS),
                        child: Row(
                          children: [
                            Expanded(child: _buildHealthStatCard(
                              icon: Icons.bloodtype,
                              label: "Blood Sugar",
                              value: "-${bloodSugarReduction}mg/dL",
                              color: Colors.red,
                            )),
                            const SizedBox(width: AppTheme.spacingS),
                            Expanded(child: _buildHealthStatCard(
                              icon: Icons.local_fire_department,
                              label: "Calories",
                              value: "${calories}kcal",
                              color: Colors.orange,
                            )),
                            const SizedBox(width: AppTheme.spacingS),
                            Expanded(child: _buildHealthStatCard(
                              icon: Icons.directions_walk,
                              label: "Steps",
                              value: "$steps",
                              color: Colors.green,
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                    ],
                    // Health message card
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS),
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha((255 * 0.15).round()),
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                        border: Border.all(
                          color: Colors.white.withAlpha((255 * 0.2).round()),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            healthMessage['title']!,
                            style: AppTheme.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppTheme.spacingS),
                          Text(
                            healthMessage['message']!,
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.white.withAlpha((255 * 0.9).round()),
                              height: 1.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    _buildPlantDisplay(isCompleted, selectedPlant),
                    const Spacer(),
                    _buildBottomActionButtons(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareCardWidget extends StatelessWidget {
  final bool isCompleted;
  final PlantType plantType;
  final Map<String, dynamic>? routeInfo;

  const _ShareCardWidget({
    required this.isCompleted,
    required this.plantType,
    this.routeInfo,
  });

  @override
  Widget build(BuildContext context) {
    final plantData = PlantData.fromType(plantType);
    
    // Extract route data
    final dynamic totalTimeValue = routeInfo?['totalTime'];
    int minutes = 0;
    
    if (totalTimeValue is int) {
      minutes = totalTimeValue;
    } else if (totalTimeValue is String) {
      final RegExp regExp = RegExp(r'\d+');
      final String? match = regExp.firstMatch(totalTimeValue)?.group(0);
      minutes = int.tryParse(match ?? '') ?? 0;
    }
    
    // More accurate calorie calculation using distance if available
    int calories = (minutes * 0.04 * 70).round(); // Fallback: time-based
    if (routeInfo?['routeData'] != null) {
      final routeData = routeInfo!['routeData'] as Map<String, dynamic>;
      final distanceMeters = routeData['distance'];
      if (distanceMeters != null && distanceMeters is num) {
        // Walking burns ~0.04 calories per meter per kg, assume 70kg average
        calories = (distanceMeters * 0.04 * 70 / 1000).round(); // Convert to kcal
      }
    }
    
    // More accurate step calculation using distance if available
    int steps = (minutes * 35).round(); // Fallback: 35 steps per minute
    if (routeInfo?['routeData'] != null) {
      final routeData = routeInfo!['routeData'] as Map<String, dynamic>;
      final distanceMeters = routeData['distance'];
      if (distanceMeters != null && distanceMeters is num) {
        // Average stride length: 0.76m for adults, so ~1.32 steps per meter
        steps = (distanceMeters * 1.32).round();
      }
    }
    
    final String from = routeInfo?['from'] ?? 'Start';
    final String to = routeInfo?['to'] ?? 'Destination';
    
    debugPrint('🔵 Share Card - from: $from, to: $to, minutes: $minutes');

    return Container(
      width: 1400,
      height: 650,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.4, 0.8, 1.0],
          colors: [
            Color(0xFF27AE60), // ReRoute green
            Color(0xFF2ECC71),
            Color(0xFF58D68D),
            Color(0xFF52C273),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 25,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Premium background pattern
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            top: 120,
            right: -40,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          
          // Main content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                
                // ReRoute branding header  
                SizedBox(
                  height: 24,
                  width: 120,
                  child: OverflowBox(
                    maxWidth: 200,
                    maxHeight: 180,
                    child: Image.asset(
                      'assets/ReRoute White.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                
                const SizedBox(height: 15),
                
                // Achievement section - inline text with plant
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'I grew a beautiful ',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      plantData.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      plantData.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Journey status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isCompleted ? Colors.white.withValues(alpha: 0.2) : Colors.orange.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isCompleted ? Colors.white.withValues(alpha: 0.4) : Colors.orange.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    isCompleted ? '✅ JOURNEY COMPLETED' : '🌱 JOURNEY IN PROGRESS',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                
                const SizedBox(height: 15),
                
                // PROMINENT ROUTE DISPLAY
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Route title
                      Text(
                        'MY ROUTE',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF27AE60),
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Stylized route display
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF27AE60).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            if (from == to) ...[
                              // Roundtrip display
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF27AE60),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      from,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                margin: const EdgeInsets.only(left: 6),
                                width: 2,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF27AE60),
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF27AE60),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'ROUNDTRIP',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF27AE60),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              // Linear route display
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF27AE60),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      from,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                margin: const EdgeInsets.only(left: 6),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 2,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF27AE60),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(
                                      Icons.arrow_downward,
                                      color: Color(0xFF27AE60),
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFE74C3C),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      to,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Route map
                      ...() {
                        final info = routeInfo;
                        if (info == null || info['routePoints'] == null) {
                          return <Widget>[];
                        }
                        
                        try {
                          final routePoints = info['routePoints'] as List<dynamic>;
                          if (routePoints.isEmpty) return <Widget>[];
                          
                          final latLngPoints = routePoints
                              .map<LatLng>((point) => LatLng(point.latitude, point.longitude))
                              .toList();
                          
                          return <Widget>[
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF27AE60).withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: RouteMapWidget(
                                routePoints: latLngPoints,
                                currentPosition: latLngPoints.first,
                                fitBounds: true,
                                showCurrentPosition: false,
                                mapZoom: 13.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ];
                        } catch (e) {
                          debugPrint('🔴 Map widget error: $e');
                          return <Widget>[
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF27AE60).withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                                color: const Color(0xFF27AE60).withValues(alpha: 0.1),
                              ),
                              child: const Center(
                                child: Text(
                                  '🗺️ Route Map',
                                  style: TextStyle(
                                    color: Color(0xFF27AE60),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ];
                        }
                      }(),
                      
                      // Stats row
                      Row(
                        children: [
                          Expanded(
                            child: _buildCleanStatCard(
                              '$minutes',
                              'MINUTES',
                              Icons.access_time,
                              const Color(0xFF3498DB),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildCleanStatCard(
                              '$calories',
                              'CALORIES',
                              Icons.local_fire_department,
                              const Color(0xFFE67E22),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildCleanStatCard(
                              '$steps',
                              'STEPS',
                              Icons.directions_walk,
                              const Color(0xFF27AE60),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 15),
                
                // Motivational message
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '💪 Building healthier habits, one step at a time',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.95),
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCleanStatCard(String value, String label, IconData icon, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: accentColor,
            size: 20,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: accentColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

 