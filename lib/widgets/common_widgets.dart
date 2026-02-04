import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

// Common Background Container
class AppBackground extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppBackground({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: SafeArea(
        child: Padding(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: AppTheme.spacingXL),
          child: child,
        ),
      ),
    );
  }
}

// Primary Button
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final double? width;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: 56,
      decoration: onPressed != null ? AppTheme.primaryButtonDecoration : _disabledDecoration,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusButton),
          ),
        ),
        onPressed: isLoading ? null : onPressed != null ? () {
          HapticFeedback.mediumImpact();
          onPressed!();
        } : null,
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: AppTheme.spacingXS),
                    Icon(icon, color: Colors.white, size: 18),
                  ],
                ],
              ),
      ),
    );
  }

  static BoxDecoration get _disabledDecoration => BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
        color: Colors.grey.withAlpha((255 * 0.3).round()),
      );
}

// Secondary Button (for skip, back, etc.)
class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;

  const SecondaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed != null ? () {
        HapticFeedback.lightImpact();
        onPressed!();
      } : null,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingL,
          vertical: AppTheme.spacingM,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white.withAlpha((255 * 0.8).round()), size: 16),
            const SizedBox(width: AppTheme.spacingS),
          ],
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withAlpha((255 * 0.8).round()),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Page Header
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? icon;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (icon != null) ...[
          icon!,
          const SizedBox(height: AppTheme.spacingXL),
        ],
        Text(title, style: AppTheme.headlineMedium, textAlign: TextAlign.center),
        if (subtitle != null) ...[
          const SizedBox(height: AppTheme.spacingS),
          Text(subtitle!, style: AppTheme.bodyLarge, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

// Feature Item (like on landing page)
class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color? iconColor;

  const FeatureItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: AppTheme.iconContainerDecoration,
          child: Icon(
            icon,
            color: iconColor ?? Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: AppTheme.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTheme.titleMedium),
              const SizedBox(height: AppTheme.spacingXS),
              Text(description, style: AppTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

// Input Field with App Theme
class AppTextField extends StatelessWidget {
  final String labelText;
  final String hintText;
  final IconData icon;
  final TextEditingController? controller;
  final int maxLines;
  final TextInputType? keyboardType;

  const AppTextField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.icon,
    this.controller,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labelText, style: AppTheme.titleMedium),
        const SizedBox(height: AppTheme.spacingS),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: AppTheme.bodyMediumDark,
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: Colors.white.withAlpha((255 * 0.9).round()),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              borderSide: const BorderSide(color: AppTheme.primaryMedium, width: 2),
            ),
            prefixIcon: Icon(icon, color: AppTheme.primaryMedium),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingM,
              vertical: AppTheme.spacingM,
            ),
          ),
        ),
      ],
    );
  }
}

// Info Card
class InfoCard extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? backgroundColor;
  final Color? textColor;

  const InfoCard({
    super.key,
    required this.text,
    required this.icon,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white.withAlpha((255 * 0.15).round()),
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: Colors.white.withAlpha((255 * 0.2).round()),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: textColor ?? Colors.white,
            size: 20,
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Text(
              text,
              style: (textColor != null
                  ? AppTheme.bodySmall.copyWith(color: textColor)
                  : AppTheme.bodySmall),
            ),
          ),
        ],
      ),
    );
  }
}

// Loading Overlay
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? loadingText;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.loadingText,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black.withAlpha((255 * 0.3).round()),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                decoration: AppTheme.cardDecoration,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppTheme.primaryMedium),
                    if (loadingText != null) ...[
                      const SizedBox(height: AppTheme.spacingM),
                      Text(loadingText!, style: AppTheme.titleMediumDark),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
} 