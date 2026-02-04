import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class AddressSetupPage extends StatefulWidget {
  const AddressSetupPage({super.key});

  @override
  State<AddressSetupPage> createState() => _AddressSetupPageState();
}

class _AddressSetupPageState extends State<AddressSetupPage> {
  final _homeController = TextEditingController();
  final _workController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _homeController.dispose();
    _workController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _saveAndContinue() async {
    if (!mounted) return;
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your name'),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));
    
    final userData = {
      'name': _nameController.text.trim(),
      'home': _homeController.text.trim(),
      'work': _workController.text.trim(),
    };
    
    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pushReplacementNamed(context, '/journey_setup', arguments: userData);
    }
  }

  void _skipSetup() {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/journey_setup');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoadingOverlay(
        isLoading: _isLoading,
        loadingText: 'Setting up your profile...',
        child: AppBackground(
          child: Column(
            children: [
              const SizedBox(height: AppTheme.spacingXL),
              PageHeader(
                title: 'Welcome to ReRoute ',
                subtitle: 'Let\'s set up your profile for personalised suggestions',
              ),
              const SizedBox(height: AppTheme.spacingXXL),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      AppTextField(
                        labelText: 'Your Name',
                        hintText: 'Enter your name',
                        icon: Icons.person,
                        controller: _nameController,
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      AppTextField(
                        labelText: 'Home Address (Optional)',
                        hintText: 'e.g., 123 Main Street, London',
                        icon: Icons.home,
                        controller: _homeController,
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      AppTextField(
                        labelText: 'Work Address (Optional)',
                        hintText: 'e.g., Imperial College London, South Kensington',
                        icon: Icons.work,
                        controller: _workController,
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      const InfoCard(
                        text: 'We use your addresses to suggest routes and nearby places. This data stays on your device.',
                        icon: Icons.info_outline,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              PrimaryButton(
                text: 'Save & Continue',
                icon: Icons.arrow_forward,
                onPressed: _saveAndContinue,
                isLoading: _isLoading,
              ),
              const SizedBox(height: AppTheme.spacingM),
              SecondaryButton(
                text: 'Skip for now',
                onPressed: _skipSetup,
              ),
              const SizedBox(height: AppTheme.spacingXL),
            ],
          ),
        ),
      ),
    );
  }
} 