# ReRoute App Design System Guide

## 🎨 Overview

This guide shows you how to use the consistent design system across all pages in the ReRoute app.

## 📁 File Structure

```text
lib/
├── theme/
│   └── app_theme.dart          # All colors, text styles, decorations
├── widgets/
│   └── common_widgets.dart     # Reusable UI components
└── [your_pages]/               # Your page files
```

## 🚀 Quick Start

### 1. Basic Page Structure

```dart
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class YourPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(  // This gives you the beautiful gradient
        child: Column(
          children: [
            const SizedBox(height: AppTheme.spacingXL),
            PageHeader(
              title: 'Your Page Title',
              subtitle: 'Optional subtitle',
              icon: Container(
                width: 80,
                height: 80,
                decoration: AppTheme.circularIconDecoration,
                child: const Icon(Icons.your_icon, size: 40, color: Colors.white),
              ),
            ),
            // Your content here
            const Spacer(),
            PrimaryButton(
              text: 'Continue',
              icon: Icons.arrow_forward,
              onPressed: () => Navigator.pushNamed(context, '/next_page'),
            ),
            const SizedBox(height: AppTheme.spacingXL),
          ],
        ),
      ),
    );
  }
}
```

## 🎨 Theme Usage

### Colors

```dart
AppTheme.primaryDark       // #2D5A41
AppTheme.primaryMedium     // #40916C  
AppTheme.primaryLight      // #52B788
AppTheme.accent           // #74C69D
AppTheme.accentLight      // #B5E2C7
```

### Text Styles

```dart
AppTheme.headlineLarge     // 48px, bold, for main titles
AppTheme.headlineMedium    // 32px, bold, for page titles
AppTheme.titleLarge        // 20px, w600, for section titles
AppTheme.titleMedium       // 16px, w600, for subsections
AppTheme.bodyLarge         // 18px, for main body text
AppTheme.bodyMedium        // 16px, for secondary text
AppTheme.bodySmall         // 14px, for small text

// Dark variants for cards/containers
AppTheme.titleMediumDark   // For text on white backgrounds
AppTheme.bodyMediumDark    // For text on white backgrounds
```

### Spacing

```dart
AppTheme.spacingXS    // 4px
AppTheme.spacingS     // 8px
AppTheme.spacingM     // 16px
AppTheme.spacingL     // 24px
AppTheme.spacingXL    // 32px
AppTheme.spacingXXL   // 40px
```

## 🧩 Common Widgets

### AppBackground

```dart
AppBackground(
  child: YourContent(),
  padding: EdgeInsets.all(20), // Optional custom padding
)
```

### Buttons

```dart
// Primary action button
PrimaryButton(
  text: 'Continue',
  icon: Icons.arrow_forward,  // Optional
  onPressed: () => doSomething(),
  isLoading: false,           // Optional loading state
)

// Secondary button (skip, back, etc.)
SecondaryButton(
  text: 'Skip',
  icon: Icons.skip_next,      // Optional
  onPressed: () => skip(),
)
```

### Page Header

```dart
PageHeader(
  title: 'Welcome',
  subtitle: 'Optional subtitle',  // Optional
  icon: YourIconWidget(),         // Optional
)
```

### Input Fields

```dart
AppTextField(
  labelText: 'Your Name',
  hintText: 'Enter your name',
  icon: Icons.person,
  controller: _controller,
  maxLines: 1,                    // Optional, default = 1
)
```

### Feature Items

```dart
FeatureItem(
  icon: Icons.directions_walk,
  title: 'Feature Title',
  description: 'Feature description',
)
```

### Info Cards

```dart
InfoCard(
  text: 'Important information here',
  icon: Icons.info_outline,
  backgroundColor: Colors.blue,   // Optional
  textColor: Colors.white,        // Optional
)
```

### Loading States

```dart
LoadingOverlay(
  isLoading: _isLoading,
  loadingText: 'Loading...',      // Optional
  child: YourPageContent(),
)
```

## 🎯 Page Examples

### Simple Page

```dart
Scaffold(
  body: AppBackground(
    child: Column(
      children: [
        const SizedBox(height: AppTheme.spacingXL),
        PageHeader(title: 'Simple Page'),
        const Spacer(),
        Text('Content goes here', style: AppTheme.bodyLarge),
        const Spacer(),
        PrimaryButton(
          text: 'Continue',
          onPressed: () => navigate(),
        ),
        const SizedBox(height: AppTheme.spacingXL),
      ],
    ),
  ),
)
```

### Form Page

```dart
Scaffold(
  body: AppBackground(
    child: Column(
      children: [
        PageHeader(title: 'Form Page'),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                AppTextField(...),
                const SizedBox(height: AppTheme.spacingL),
                AppTextField(...),
                InfoCard(...),
              ],
            ),
          ),
        ),
        PrimaryButton(...),
      ],
    ),
  ),
)
```

## 🔄 Converting Existing Pages

1. **Replace Scaffold body** with `AppBackground`
2. **Use PageHeader** for titles
3. **Replace custom buttons** with `PrimaryButton`/`SecondaryButton`
4. **Use AppTheme spacing** constants
5. **Apply AppTheme text styles**
6. **Use common widgets** where applicable

## ✨ Benefits

- **Consistent Look**: All pages have the same beautiful gradient background and styling
- **Easy Maintenance**: Change colors/styles in one place (AppTheme)
- **Faster Development**: Pre-built components save time
- **Better UX**: Consistent interactions and visual hierarchy
- **Responsive**: Components handle different screen sizes
- **Accessible**: Proper contrast ratios and touch targets

## 🎨 Customization

To customize the theme:

1. Edit colors in `AppTheme` class
2. Modify text styles in `AppTheme` class  
3. Update spacing constants as needed
4. Extend common widgets for new patterns

The design system is flexible - you can always override styles for specific use cases while maintaining overall consistency!
