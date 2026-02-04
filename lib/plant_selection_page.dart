import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'painters/floating_particles_painter.dart';

enum PlantType {
  thyme,
  sunflower,
  bonsai,
  cactus,
  rose,
  lavender,
  basil,
  mint,
  oakTree,
  cherryTree,
}

class PlantData {
  final PlantType type;
  final String name;
  final String description;
  final String emoji;
  final Color primaryColor;
  final Color secondaryColor;

  PlantData({
    required this.type,
    required this.name,
    required this.description,
    required this.emoji,
    required this.primaryColor,
    required this.secondaryColor,
  });

  static final List<PlantData> _plantOptions = [
    PlantData(
      type: PlantType.thyme,
      name: "Thyme",
      description: "Aromatic herb with tiny leaves and delicate flowers",
      emoji: "🌿",
      primaryColor: Color(0xFFFF7043),
      secondaryColor: Color(0xFFE64A19),
    ),
    PlantData(
      type: PlantType.sunflower,
      name: "Sunflower",
      description: "Bright yellow petals that follow the sun",
      emoji: "🌻",
      primaryColor: Color(0xFFFFD60A),
      secondaryColor: Color(0xFFFFB700),
    ),
    PlantData(
      type: PlantType.bonsai,
      name: "Bonsai Tree",
      description: "Miniature tree with elegant branching",
      emoji: "🌳",
      primaryColor: Color(0xFF7E57C2),
      secondaryColor: Color(0xFF5E35B1),
    ),
    PlantData(
      type: PlantType.cactus,
      name: "Desert Cactus",
      description: "Hardy succulent with colorful blooms",
      emoji: "🌵",
      primaryColor: AppTheme.primaryLight,
      secondaryColor: Color(0xFFE9C46A),
    ),
    PlantData(
      type: PlantType.rose,
      name: "Rose",
      description: "Classic flower with layered petals and thorns",
      emoji: "🌹",
      primaryColor: Color(0xFFE91E63),
      secondaryColor: Color(0xFFAD1457),
    ),
    PlantData(
      type: PlantType.lavender,
      name: "Lavender",
      description: "Fragrant purple flower with calming properties",
      emoji: "💜",
      primaryColor: Color(0xFF9C27B0),
      secondaryColor: Color(0xFF7B1FA2),
    ),
    PlantData(
      type: PlantType.basil,
      name: "Basil",
      description: "Culinary herb with bright green leaves",
      emoji: "🌱",
      primaryColor: Color(0xFF26C6DA),
      secondaryColor: Color(0xFF00ACC1),
    ),
    PlantData(
      type: PlantType.mint,
      name: "Mint",
      description: "Refreshing herb with serrated leaves",
      emoji: "🍃",
      primaryColor: Color(0xFF42A5F5),
      secondaryColor: Color(0xFF1E88E5),
    ),
    PlantData(
      type: PlantType.oakTree,
      name: "Oak Tree",
      description: "Majestic tree with broad canopy and acorns",
      emoji: "🌳",
      primaryColor: Color(0xFFFF8A65),
      secondaryColor: Color(0xFFFF7043),
    ),
    PlantData(
      type: PlantType.cherryTree,
      name: "Cherry Tree",
      description: "Beautiful tree with pink blossoms",
      emoji: "🌸",
      primaryColor: Color(0xFFEC407A),
      secondaryColor: Color(0xFFC2185B),
    ),
  ];

  static List<PlantData> get allPlants => _plantOptions;

  static PlantData fromType(PlantType type) {
    return _plantOptions.firstWhere((p) => p.type == type);
  }
}

class PlantSelectionPage extends StatefulWidget {
  const PlantSelectionPage({super.key});

  @override
  State<PlantSelectionPage> createState() => _PlantSelectionPageState();
}

class _PlantSelectionPageState extends State<PlantSelectionPage> with TickerProviderStateMixin {
  PlantType? _selectedPlant;
  late List<PlantData> _randomPlants;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    
    // Use all available plants for true variety
    final List<PlantData> allPlants = List.from(PlantData.allPlants);
    
    // Shuffle with current time as seed for true randomization
    allPlants.shuffle();
    _randomPlants = allPlants.take(4).toList();
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  void _continueWithSelectedPlant() {
    if (_selectedPlant == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a plant to grow!'),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      return;
    }
    final routeInfo = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    Navigator.pushNamed(
      context, 
      '/route_map', 
      arguments: {
        'plantType': _selectedPlant,
        'routeInfo': routeInfo,
        'routeData': routeInfo?['routeData'],
        'routePoints': routeInfo?['routePoints'],
        'navigationInstructions': routeInfo?['navigationInstructions'],
      },
    );
  }

  Widget _buildPlantGrid() {
    // Show 2 columns for 4 plants - makes cards larger and cleaner
    final crossAxisCount = 2;
    final childAspectRatio = 1.0;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: AppTheme.spacingS,
        mainAxisSpacing: AppTheme.spacingS,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: _randomPlants.length, // Now shows 4 random plants
      itemBuilder: (context, index) {
        final plant = _randomPlants[index];
        final isSelected = _selectedPlant == plant.type;
        return _buildPlantCard(plant, isSelected);
      },
    );
  }

  Widget _buildPlantCard(PlantData plant, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlant = plant.type;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withAlpha((255 * 0.3).round()),
            width: isSelected ? 3 : 1,
          ),
          color: isSelected 
              ? Colors.white.withAlpha((255 * 0.2).round()) 
              : Colors.white.withAlpha((255 * 0.1).round()),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.white.withAlpha((255 * 0.2).round()),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha((255 * 0.1).round()),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(plant.emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: AppTheme.spacingS),
              Flexible(
                child: Text(
                  plant.name,
                  style: isSelected 
                      ? AppTheme.titleMedium 
                      : AppTheme.titleMedium.copyWith(color: Colors.white.withAlpha((255 * 0.8).round())),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(height: AppTheme.spacingXS),
                Icon(Icons.check_circle, color: Colors.white, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    PlantData? currentPlantData;
    if (_selectedPlant != null) {
      currentPlantData = PlantData.fromType(_selectedPlant!);
    }

    return Scaffold(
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
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            children: [
              const SizedBox(height: AppTheme.spacingXL),
              PageHeader(
                title: 'Choose Your Plant 🌱',
                subtitle: 'Select which plant you\'d like to grow on your journey',
              ),
              const SizedBox(height: AppTheme.spacingXL),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
                  child: Column(
                    children: [
                      _buildPlantGrid(),
                      const SizedBox(height: AppTheme.spacingXL),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                child: PrimaryButton(
                  text: currentPlantData != null 
                      ? 'Start Growing ${currentPlantData.name}!'
                      : 'Select a Plant',
                  icon: Icons.arrow_forward,
                      onPressed: _selectedPlant != null ? _continueWithSelectedPlant : null,
                ),
              ),
            ],
          ),
        ),
          ),
        ],
      ),
    );
  }
} 