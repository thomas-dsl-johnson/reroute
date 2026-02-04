import 'package:flutter/material.dart';

class AppTheme {
  // Color Palette
  static const Color primaryDark = Color(0xFF2D5A41);
  static const Color primaryMedium = Color(0xFF40916C);
  static const Color primaryLight = Color(0xFF52B788);
  static const Color accent = Color(0xFF74C69D);
  static const Color accentLight = Color(0xFFB5E2C7);
  
  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryMedium, primaryLight],
  );
  
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [accent, accentLight],
  );
  
  // Text Styles
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.2,
  );
  
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 0.8,
  );
  
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  
  static TextStyle bodyLarge = TextStyle(
    fontSize: 18,
    color: Colors.white.withAlpha((255 * 0.9).round()),
    height: 1.4,
  );
  
  static TextStyle bodyMedium = TextStyle(
    fontSize: 16,
    color: Colors.white.withAlpha((255 * 0.85).round()),
    height: 1.3,
  );
  
  static TextStyle bodySmall = TextStyle(
    fontSize: 14,
    color: Colors.white.withAlpha((255 * 0.8).round()),
    height: 1.3,
  );
  
  // Dark theme variants for cards/containers
  static TextStyle titleMediumDark = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Color(0xFF2D5A41),
  );
  
  static const TextStyle bodyMediumDark = TextStyle(
    fontSize: 14,
    color: Colors.black87,
    height: 1.3,
  );
  
  // Common Decorations
  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withAlpha((255 * 0.1).round()),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
  
  static BoxDecoration iconContainerDecoration = BoxDecoration(
    color: Colors.white.withAlpha((255 * 0.2).round()),
    borderRadius: BorderRadius.circular(12),
  );
  
  static BoxDecoration circularIconDecoration = BoxDecoration(
    color: Colors.white.withAlpha((255 * 0.15).round()),
    shape: BoxShape.circle,
    border: Border.all(
      color: Colors.white.withAlpha((255 * 0.3).round()),
      width: 2,
    ),
  );
  
  // Button Decorations
  static BoxDecoration primaryButtonDecoration = BoxDecoration(
    borderRadius: BorderRadius.circular(28),
    gradient: buttonGradient,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withAlpha((255 * 0.15).round()),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
  
  // Spacing Constants
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 40.0;
  
  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusButton = 28.0;
} 