import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'widgets/profile_stats_tab.dart';
import 'widgets/profile_garden_tab.dart';
import 'widgets/profile_settings_tab.dart';
import 'services/backend_service.dart';
import 'painters/floating_particles_painter.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _particleController;
  
  // Backend integration flag - set to true when backend is working
  static const bool _useBackend = true;
  
  List<Map<String, String>> _favoriteRoutes = [];
  bool _isLoadingRoutes = false;



  @override
  void initState() {
    super.initState();
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    
    // Check if initial tab index is provided
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final initialTabIndex = arguments?['initialTabIndex'] as int?;
      
      if (initialTabIndex != null && initialTabIndex >= 0 && initialTabIndex < 3) {
        _tabController.animateTo(initialTabIndex);
      }
    });
    
    _tabController = TabController(length: 3, vsync: this);
    if (_useBackend) {
      _loadUserData();
    }
    // Otherwise just use fallback data (no loading needed)
  }

  @override
  void dispose() {
    _tabController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    // Only called when _useBackend is true
    setState(() {
      _isLoadingRoutes = true;
    });
    
    await _loadFavoriteRoutes();
    
    setState(() {
      _isLoadingRoutes = false;
    });
  }

  Future<void> _loadFavoriteRoutes() async {
    debugPrint('🔵 Loading favorite routes...');
    final routes = await BackendService.getFavoriteRoutes();
    if (routes != null && mounted) {
      setState(() {
        _favoriteRoutes = routes;
      });
      debugPrint('🟢 Loaded ${routes.length} favorite routes');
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
            children: [
              // Clean header with back button and tabs
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingS),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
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
                          Icons.arrow_back,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingM),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((255 * 0.1).round()),
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            color: AppTheme.accentLight.withAlpha((255 * 0.3).round()),
                            borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.white60,
                          labelStyle: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500),
                          tabs: const [
                            Tab(text: 'Stats'),
                            Tab(text: 'Garden'),
                            Tab(text: 'Settings'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.spacingS),

              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    const ProfileStatsTab(),
                      ProfileGardenTab(favoriteDestinations: _favoriteRoutes),
                    ProfileSettingsTab(
                      favoriteRoutes: _favoriteRoutes,
                      isLoading: _isLoadingRoutes,
                      onRefresh: _useBackend ? _loadFavoriteRoutes : () {
                        // Just show a snackbar when backend is disabled
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Using example data - backend disabled')),
                        );
                      },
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
  }
}

 