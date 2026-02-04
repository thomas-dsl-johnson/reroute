import 'package:flutter/material.dart';
// import 'dart:math' as math; // No longer needed here
import 'widgets/time_dial.dart'; // New import
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class TimeInputPage extends StatefulWidget {
  const TimeInputPage({super.key});

  @override
  State<TimeInputPage> createState() => _TimeInputPageState();
}

class _TimeInputPageState extends State<TimeInputPage> {
  double _selectedTime = 15.0; // Default to 15 minutes

  // This will be used to navigate to the suggestions page later
  void _navigateToSuggestions(double timeInMinutes) {
    // For now, just print the time. Navigation to be added.
    debugPrint('Selected time: $timeInMinutes minutes');
    Navigator.pushNamed(context, '/suggestions', arguments: timeInMinutes);
  }

  Widget _buildSavedLocations(String homeAddress, String workAddress) {
    if (homeAddress.isEmpty && workAddress.isEmpty) {
      return const SizedBox.shrink();
    }
    
    List<Widget> locationItems = [];
    if (homeAddress.isNotEmpty) {
      locationItems.add(_buildLocationItem(Icons.home, 'Home: $homeAddress'));
    }
    if (workAddress.isNotEmpty) {
      if (locationItems.isNotEmpty) {
        locationItems.add(const SizedBox(height: AppTheme.spacingXS));
      }
      locationItems.add(_buildLocationItem(Icons.work, 'Work: $workAddress'));
    }

    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingL),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((255 * 0.1).round()),
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: Colors.white.withAlpha((255 * 0.2).round()),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 16),
              Text(
                ' Your saved locations',
                style: AppTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          ...locationItems,
        ],
      ),
    );
  }

  Widget _buildLocationItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: AppTheme.spacingS),
        Expanded(
          child: Text(
            text,
            style: AppTheme.bodySmall.copyWith(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get user data passed from address setup
    final userData = ModalRoute.of(context)?.settings.arguments as Map<String, String>?;
    String userName = userData?['name'] ?? "Friend";
    String homeAddress = userData?['home'] ?? "";
    String workAddress = userData?['work'] ?? "";

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            const SizedBox(height: AppTheme.spacingXL),
            PageHeader(
              title: 'Good Evening, $userName',
              subtitle: 'Your Journey takes 30 minutes, How much longer would you like to spend?',
            ),
            _buildSavedLocations(homeAddress, workAddress),
            const SizedBox(height: AppTheme.spacingXL),
            Expanded(
              child: Center(
                child: TimeDial(
                  currentTime: _selectedTime,
                  maxTime: 60,
                  onTimeChanged: (newTime) {
                    setState(() {
                      _selectedTime = newTime;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),
            PrimaryButton(
              text: 'Find Suggestions for ${_selectedTime.toInt()} mins',
              icon: Icons.search,
              onPressed: () => _navigateToSuggestions(_selectedTime),
            ),
            const SizedBox(height: AppTheme.spacingXL),
          ],
        ),
      ),
    );
  }
} 