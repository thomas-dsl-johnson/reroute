import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/address_service.dart';

class ProfileSettingsTab extends StatefulWidget {
  final List<Map<String, String>> favoriteRoutes;
  final bool isLoading;
  final VoidCallback onRefresh;

  const ProfileSettingsTab({
    super.key,
    required this.favoriteRoutes,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  State<ProfileSettingsTab> createState() => _ProfileSettingsTabState();
}

class _ProfileSettingsTabState extends State<ProfileSettingsTab> {
  final TextEditingController _homeController = TextEditingController();
  final TextEditingController _workController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _loadAddresses();
    AddressService.initializeDefaults();
  }

  Future<void> _loadAddresses() async {
    final homeAddress = await AddressService.getHomeAddress();
    final workAddress = await AddressService.getWorkAddress();
    
    if (mounted) {
      setState(() {
        _homeController.text = homeAddress;
        _workController.text = workAddress;
      });
    }
  }

  @override
  void dispose() {
    _homeController.dispose();
    _workController.dispose();
    super.dispose();
  }

  List<Map<String, String>> _getDisplayDestinations() {
    // Convert routes to destinations (just the 'to' field)
    if (widget.favoriteRoutes.isNotEmpty) {
      return widget.favoriteRoutes;
    }
    
    // Example destinations for development/fallback
    return [
      {'to': 'Hyde Park Corner'},
      {'to': 'Oxford Circus'},
      {'to': 'Canary Wharf'},
      {'to': 'Regent\'s Park'},
      {'to': 'Buckingham Palace'},
      {'to': 'Borough Market'},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Home & Work Settings Section
          Text(
            'Quick Destinations',
            style: AppTheme.titleLarge.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Set your home and work addresses for quick access',
            style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Home Address Card
          _buildAddressCard(
            icon: Icons.home,
            title: 'Home',
            controller: _homeController,
            onTap: () => _showAddressEditDialog('Home', _homeController),
          ),
          
          const SizedBox(height: AppTheme.spacingS),

          // Work Address Card
          _buildAddressCard(
            icon: Icons.work,
            title: 'Work',
            controller: _workController,
            onTap: () => _showAddressEditDialog('Work', _workController),
          ),

          const SizedBox(height: AppTheme.spacingL),

          // Favorite Destinations Section
          Row(
            children: [
              Text(
                'Favorite Destinations',
                style: AppTheme.titleLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: widget.onRefresh,
                icon: const Icon(Icons.refresh, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            widget.favoriteRoutes.isNotEmpty ? 'Your most visited places' : 'Example popular destinations',
            style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: AppTheme.spacingM),

          if (widget.isLoading)
            const Center(child: CircularProgressIndicator(color: AppTheme.accentLight))
          else
            ..._getDisplayDestinations().map((destination) => _buildDestinationCard(destination)),
        ],
      ),
    );
  }

  Widget _buildAddressCard({
    required IconData icon,
    required String title,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    final bool isSet = controller.text.isNotEmpty && 
                       controller.text != 'Set your ${title.toLowerCase()} address';
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withAlpha((255 * 0.12).round()),
              Colors.white.withAlpha((255 * 0.08).round()),
            ],
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
          border: Border.all(
            color: isSet 
                ? AppTheme.accentLight.withAlpha((255 * 0.4).round())
                : Colors.white.withAlpha((255 * 0.15).round()),
            width: isSet ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.accentLight.withAlpha((255 * 0.3).round()),
                    AppTheme.accentLight.withAlpha((255 * 0.1).round()),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppTheme.accentLight,
                size: 24,
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.bodyLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  Text(
                    controller.text,
                    style: AppTheme.bodyMedium.copyWith(
                      color: isSet ? Colors.white70 : Colors.white54,
                      fontStyle: isSet ? FontStyle.normal : FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.edit,
              color: Colors.white60,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinationCard(Map<String, String> destination) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withAlpha((255 * 0.12).round()),
            Colors.white.withAlpha((255 * 0.08).round()),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(
          color: Colors.white.withAlpha((255 * 0.15).round()),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((255 * 0.1).round()),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.accentLight.withAlpha((255 * 0.3).round()),
                  AppTheme.accentLight.withAlpha((255 * 0.1).round()),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on,
              color: AppTheme.accentLight,
              size: 24,
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Text(
              destination['to'] ?? 'Unknown',
              style: AppTheme.bodyLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            Icons.favorite,
            color: Colors.red.shade400,
            size: 20,
          ),
        ],
      ),
    );
  }

  void _showAddressEditDialog(String type, TextEditingController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D3748),
        title: Text(
          'Set $type Address',
          style: const TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter your ${type.toLowerCase()} address',
            hintStyle: const TextStyle(color: Colors.white54),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white.withAlpha((255 * 0.3).round())),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppTheme.accentLight),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              final address = controller.text.trim();
              final navigator = Navigator.of(context);
              
              if (address.isNotEmpty) {
                // Save the address using AddressService
                if (type == 'Home') {
                  // Use default home coordinates from AddressService
                  final homeCoords = await AddressService.getHomeCoordinates();
                  await AddressService.setHomeAddress(address, homeCoords['lat']!, homeCoords['lng']!);
                } else {
                  // Use default work coordinates from AddressService
                  final workCoords = await AddressService.getWorkCoordinates();
                  await AddressService.setWorkAddress(address, workCoords['lat']!, workCoords['lng']!);
                }
                
                if (mounted) {
                  setState(() {
                    // Update UI
                  });
                }
              }
              navigator.pop();
            },
            child: const Text('Save', style: TextStyle(color: AppTheme.accentLight)),
          ),
        ],
      ),
    );
  }
} 