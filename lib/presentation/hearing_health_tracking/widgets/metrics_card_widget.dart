import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Widget displaying key hearing health metrics in an accessible card format
class MetricsCardWidget extends StatelessWidget {
  final Map<String, dynamic> metricsData;

  const MetricsCardWidget({
    super.key,
    required this.metricsData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.light
                ? const Color(0x14000000)
                : const Color(0x1FFFFFFF),
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'health_and_safety',
                  color: colorScheme.primary,
                  size: 28,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    'Health Metrics',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
            _buildMetricRow(
              context,
              'Daily Usage',
              '${metricsData["dailyUsage"] ?? 0} hours',
              Icons.access_time_rounded,
              colorScheme.primary,
            ),
            SizedBox(height: 2.h),
            _buildMetricRow(
              context,
              'Weekly Environments',
              '${metricsData["weeklyEnvironments"] ?? 0} types',
              Icons.location_on_rounded,
              colorScheme.secondary,
            ),
            SizedBox(height: 2.h),
            _buildMetricRow(
              context,
              'Test Score',
              '${metricsData["testScore"] ?? 0}%',
              Icons.trending_up_rounded,
              _getScoreColor(metricsData["testScore"] ?? 0, colorScheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: icon
                .toString()
                .split('.')
                .last
                .replaceAll('_rounded', '')
                .replaceAll('_', '_'),
            color: iconColor,
            size: 20,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 0.5.h),
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(int score, ColorScheme colorScheme) {
    if (score >= 80) return const Color(0xFF28A745); // Success green
    if (score >= 60) return const Color(0xFFF66A0A); // Warning orange
    return const Color(0xFFD73A49); // Error red
  }
}
