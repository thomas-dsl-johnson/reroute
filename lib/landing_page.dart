import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            const Spacer(flex: 2),
            _buildHeader(),
            const Spacer(flex: 1),
            _buildFeatureList(),
            const Spacer(flex: 2),
            PrimaryButton(
              text: 'Get Started',
              icon: Icons.arrow_forward,
              onPressed: () => Navigator.pushNamed(context, '/journey_setup'),
            ),
            const SizedBox(height: AppTheme.spacingXXL),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: AppTheme.circularIconDecoration,
          child: const Icon(Icons.eco, size: 60, color: Colors.white),
        ),
        const SizedBox(height: AppTheme.spacingXL),
                    const Text('ReRoute', style: AppTheme.headlineLarge),
        const SizedBox(height: AppTheme.spacingS),
        Text(
          'Your persona and companion for\nwellbeing and adventure',
          textAlign: TextAlign.center,
          style: AppTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _buildFeatureList() {
    return Column(
      children: [
        const FeatureItem(
          icon: Icons.directions_walk,
          title: 'Personalised Routes',
          description: 'Discover paths that match your time and interests',
        ),
        const SizedBox(height: AppTheme.spacingL),
        const FeatureItem(
          icon: Icons.local_florist,
          title: 'Grow Virtual Plants',
          description: 'Watch your garden bloom as you explore',
        ),
        const SizedBox(height: AppTheme.spacingL),
        const FeatureItem(
          icon: Icons.health_and_safety,
          title: 'Wellness Focused',
          description: 'Every journey contributes to your well-being',
        ),
      ],
    );
  }
} 