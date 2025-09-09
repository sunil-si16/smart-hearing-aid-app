import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class EmergencyActivationCard extends StatelessWidget {
  final bool isEnabled;
  final ValueChanged<bool> onToggle;
  final int batteryImpact;
  final String status;

  const EmergencyActivationCard({
    super.key,
    required this.isEnabled,
    required this.onToggle,
    required this.batteryImpact,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        gradient: isEnabled
            ? LinearGradient(
                colors: [
                  colorScheme.primary.withValues(alpha: 0.1),
                  colorScheme.primary.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isEnabled ? null : colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEnabled
              ? colorScheme.primary.withValues(alpha: 0.3)
              : colorScheme.outline.withValues(alpha: 0.2),
          width: isEnabled ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.light
                ? const Color(0x14000000)
                : const Color(0x1FFFFFFF),
            offset: const Offset(0, 4),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Main activation section
          Row(
            children: [
              // Emergency icon
              Container(
                width: 16.w,
                height: 16.w,
                decoration: BoxDecoration(
                  color: isEnabled
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isEnabled
                      ? [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            offset: const Offset(0, 2),
                            blurRadius: 8,
                            spreadRadius: 0,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'emergency',
                    color:
                        isEnabled ? Colors.white : colorScheme.onSurfaceVariant,
                    size: 8.w,
                  ),
                ),
              ),
              SizedBox(width: 4.w),

              // Title and description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency Detection',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      'Monitor critical sounds for your safety',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 3.h),

          // Status and toggle section
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isEnabled
                  ? colorScheme.primary.withValues(alpha: 0.1)
                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // Status indicator
                Container(
                  width: 3.w,
                  height: 3.w,
                  decoration: BoxDecoration(
                    color: isEnabled
                        ? const Color(0xFF28A745)
                        : colorScheme.outline,
                    shape: BoxShape.circle,
                    boxShadow: isEnabled
                        ? [
                            BoxShadow(
                              color: const Color(0xFF28A745)
                                  .withValues(alpha: 0.3),
                              offset: const Offset(0, 1),
                              blurRadius: 4,
                              spreadRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                ),
                SizedBox(width: 3.w),

                // Status text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (isEnabled) ...[
                        SizedBox(height: 0.5.h),
                        Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'battery_alert',
                              color: colorScheme.onSurfaceVariant,
                              size: 3.w,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              'Battery impact: $batteryImpact% increase',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Main toggle switch
                Transform.scale(
                  scale: 1.2,
                  child: Switch(
                    value: isEnabled,
                    onChanged: (value) {
                      HapticFeedback.heavyImpact();
                      onToggle(value);
                    },
                    activeColor: colorScheme.primary,
                    inactiveThumbColor: colorScheme.outline,
                    inactiveTrackColor: colorScheme.surfaceContainerHighest,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
                ),
              ],
            ),
          ),

          if (isEnabled) ...[
            SizedBox(height: 2.h),

            // Active monitoring info
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: const Color(0xFF28A745).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF28A745).withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'hearing',
                    color: const Color(0xFF28A745),
                    size: 4.w,
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      'Actively monitoring for emergency sounds in the background',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF28A745),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
