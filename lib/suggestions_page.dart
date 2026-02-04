import 'package:flutter/material.dart';
import 'widgets/suggestion_card.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'services/backend_service.dart';

class SuggestionsPage extends StatefulWidget {
  const SuggestionsPage({super.key});

  @override
  State<SuggestionsPage> createState() => _SuggestionsPageState();
}

class _SuggestionsPageState extends State<SuggestionsPage> {
  Map<String, dynamic>? _selectedRoute;
  List<Map<String, dynamic>> _suggestions = [];
  bool _isLoading = true;
  String? _errorMessage;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRouteData();
    });
  }

  void _loadRouteData() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    
    if (args == null) {
      setState(() {
        _errorMessage = 'No route data provided';
        _isLoading = false;
      });
      return;
    }

    final fromCoords = args['fromCoords'] as Map<String, double>;
    final toCoords = args['toCoords'] as Map<String, double>;
    final totalTime = args['totalTime'] as int;

    try {
      final routeData = await BackendService.getRoute(fromCoords, toCoords, totalTime, 'json');
      
      if (routeData != null) {
        setState(() {
          _suggestions = _processRouteData(routeData, args);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'No routes found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading routes: $e';
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _processRouteData(Map<String, dynamic> routeData, Map<String, dynamic> args) {
    final journeyTime = args['journeyTime'] as int;
    
    debugPrint('🔵 Processing route data from backend');
    
    final duration = routeData['duration'] ?? 0;
    final durationMinutes = (duration / 60000).round(); // Convert from milliseconds to minutes
    final distance = routeData['distance'] ?? 0;
    final distanceKm = (distance / 1000).toStringAsFixed(1);
    
    final extraTime = durationMinutes - journeyTime;
    
    debugPrint('🟢 Route: duration=${durationMinutes}min, journey=${journeyTime}min, extra=${extraTime}min');
    
    // Create a single suggestion from the route data
    final processedRoute = {
      'title': 'Route via ${args['from']} to ${args['to']}',
      'walkingTime': '+$extraTime minutes walking',
      'isParkWalk': false, // We don't have POI data in the new API
      'totalTime': 'Total $durationMinutes minutes walking',
      'totalMinutes': '+$extraTime minutes total',
      'walkingMinutes': durationMinutes,
      'distance': distanceKm,
      'pois': <Map<String, dynamic>>[], // Empty POI list since new API doesn't include them
      'route': routeData,
    };
    
    debugPrint('🟢 Processed route successfully');
    return [processedRoute];
  }
  
  // Helper function to calculate calories
  int _calculateCalories(int minutes) {
    // Using average weight of 70kg and 0.04 calories per minute per kg
    return (minutes * 0.04 * 70).round();
  }

  void _startAdventure() {
    if (!mounted) return;
    Navigator.pushNamed(
      context, 
      '/plant_selection',
      arguments: _selectedRoute,
    );
  }

  Widget _buildSuggestionsList() {
    if (_isLoading) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                'Finding your personalized routes...',
                style: AppTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                _errorMessage!,
                style: AppTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingM),
              PrimaryButton(
                text: 'Try Again',
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _loadRouteData();
                },
              ),
            ],
          ),
        ),
      );
    }

    if (_suggestions.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            'No suggestions found for your route',
            style: AppTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.separated(
        itemCount: _suggestions.length,
        itemBuilder: (context, index) {
          final cardData = _suggestions[index];
          final calories = _calculateCalories(cardData['walkingMinutes'] as int);
          return SuggestionCard(
            title: cardData['title']! as String,
            walkingTime: cardData['walkingTime']! as String,
            totalTime: cardData['totalTime']! as String,
            totalMinutes: cardData['totalMinutes']! as String,
            isParkWalk: cardData['isParkWalk']! as bool,
            calories: calories,
            pois: cardData['pois'] as List<Map<String, dynamic>>?,
            onPressed: () {
              setState(() {
                _selectedRoute = {
                  ...cardData,
                  'calories': calories,
                };
              });
              _startAdventure();
            },
          );
        },
        separatorBuilder: (context, index) => const SizedBox(height: AppTheme.spacingM),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            const SizedBox(height: AppTheme.spacingXL),
            const PageHeader(
              title: 'Your Suggestions',
              subtitle: 'Personalised routes based on your preferences',
            ),
            const SizedBox(height: AppTheme.spacingXL),
            _buildSuggestionsList(),
            const SizedBox(height: AppTheme.spacingXL),
          ],
        ),
      ),
    );
  }
} 