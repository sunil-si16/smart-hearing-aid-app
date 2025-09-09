import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import './preset_card_widget.dart';

/// Grid layout widget for displaying environment presets
class PresetGridWidget extends StatelessWidget {
  final List<Map<String, dynamic>> presets;
  final String? activePresetId;
  final Function(Map<String, dynamic>) onPresetTap;
  final Function(Map<String, dynamic>) onPresetLongPress;
  final Function(Map<String, dynamic>) onPresetSwipe;

  const PresetGridWidget({
    super.key,
    required this.presets,
    this.activePresetId,
    required this.onPresetTap,
    required this.onPresetLongPress,
    required this.onPresetSwipe,
  });

  @override
  Widget build(BuildContext context) {
    if (presets.isEmpty) {
      return _buildEmptyState(context);
    }

    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 2.h,
        childAspectRatio: 0.85,
      ),
      itemCount: presets.length,
      itemBuilder: (context, index) {
        final preset = presets[index];
        final isActive = preset["id"].toString() == activePresetId;

        return PresetCardWidget(
          preset: preset,
          isActive: isActive,
          onTap: () => onPresetTap(preset),
          onLongPress: () => onPresetLongPress(preset),
          onSwipeRight: () => onPresetSwipe(preset),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Empty state illustration
            Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: CustomIconWidget(
                iconName: 'tune',
                color: colorScheme.onSurfaceVariant,
                size: 64,
              ),
            ),

            SizedBox(height: 3.h),

            // Empty state title
            Text(
              'No Presets Yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 1.h),

            // Empty state description
            Text(
              'Create your first preset to optimize your hearing experience for different environments.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 3.h),

            // Create preset button
            ElevatedButton.icon(
              onPressed: () {
                // This will be handled by the parent screen
              },
              icon: CustomIconWidget(
                iconName: 'add',
                color: Colors.white,
                size: 20,
              ),
              label: Text(
                'Create Your First Preset',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 6.w,
                  vertical: 1.5.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
