import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SuggestionCard extends StatelessWidget {
  final String title;
  final String walkingTime;
  final String totalTime;
  final String totalMinutes;
  final bool isParkWalk;
  final int calories;
  final VoidCallback onPressed;
  final List<Map<String, dynamic>>? pois;

  const SuggestionCard({
    super.key,
    required this.title,
    required this.walkingTime,
    required this.totalTime,
    required this.totalMinutes,
    this.isParkWalk = false,
    required this.calories,
    required this.onPressed,
    this.pois,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingS,
        vertical: AppTheme.spacingS,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((255 * 0.1).round()),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    title,
                    style: AppTheme.bodyMediumDark.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingXS),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingXS,
                      vertical: AppTheme.spacingXS / 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withAlpha((255 * 0.15).round()),
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                    child: Text(
                      '$calories kcal',
                      style: AppTheme.titleMediumDark.copyWith(
                        color: Colors.orange[700],
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingXS),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingXS,
                      vertical: AppTheme.spacingXS / 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryMedium.withAlpha((255 * 0.1).round()),
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                    child: Text(
                      totalMinutes,
                      style: AppTheme.titleMediumDark.copyWith(
                        color: AppTheme.primaryMedium,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              walkingTime,
              style: AppTheme.bodyMediumDark.copyWith(
                color: AppTheme.primaryMedium,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: AppTheme.spacingXS),
            Text(
              totalTime,
              style: AppTheme.bodyMediumDark.copyWith(
                color: AppTheme.primaryMedium,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: AppTheme.spacingS),
            // POI Section
            if (pois != null && pois!.isNotEmpty) ...[
              Text(
                'Points of Interest:',
                style: AppTheme.bodyMediumDark.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppTheme.primaryMedium,
                ),
              ),
              const SizedBox(height: AppTheme.spacingXS / 2),
              Wrap(
                spacing: AppTheme.spacingXS,
                runSpacing: AppTheme.spacingXS / 2,
                children: pois!.take(3).map((poi) {
                  final name = poi['name']?.toString() ?? 'Unknown';
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingXS,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                      border: Border.all(
                        color: AppTheme.accent.withValues(alpha: 0.3),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      name,
                      style: AppTheme.bodyMediumDark.copyWith(
                        fontSize: 11,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (pois!.length > 3)
                Padding(
                  padding: const EdgeInsets.only(top: AppTheme.spacingXS / 2),
                  child: Text(
                    '+${pois!.length - 3} more',
                    style: AppTheme.bodyMediumDark.copyWith(
                      fontSize: 10,
                      color: AppTheme.primaryMedium.withValues(alpha: 0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              const SizedBox(height: AppTheme.spacingS),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isParkWalk)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingS,
                      vertical: AppTheme.spacingXS,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlpha((255 * 0.2).round()),
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                    child: Text(
                      'Park Walk',
                      style: AppTheme.bodyMediumDark.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryMedium, AppTheme.primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingM,
                        vertical: AppTheme.spacingXS,
                      ),
                    ),
                    onPressed: onPressed,
                    child: const Text(
                      'Go!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha((255 * 0.3).round())
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
    const radius = AppTheme.radiusL;

    final rect = RRect.fromLTRBR(0, 0, size.width, size.height, const Radius.circular(radius));
    
    final path = Path()..addRRect(rect);
    
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final nextDistance = distance + dashWidth;
        if (nextDistance > metric.length) {
          final segment = metric.extractPath(distance, metric.length);
          canvas.drawPath(segment, paint);
          break;
        } else {
          final segment = metric.extractPath(distance, nextDistance);
          canvas.drawPath(segment, paint);
        }
        distance = nextDistance + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 