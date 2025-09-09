import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class EmergencySoundCard extends StatefulWidget {
  final String soundType;
  final String iconName;
  final String description;
  final bool isEnabled;
  final double sensitivity;
  final bool vibrationEnabled;
  final bool visualNotificationEnabled;
  final bool emergencyContactEnabled;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onSensitivityChanged;
  final ValueChanged<bool> onVibrationToggle;
  final ValueChanged<bool> onVisualNotificationToggle;
  final ValueChanged<bool> onEmergencyContactToggle;
  final VoidCallback onTest;

  const EmergencySoundCard({
    super.key,
    required this.soundType,
    required this.iconName,
    required this.description,
    required this.isEnabled,
    required this.sensitivity,
    required this.vibrationEnabled,
    required this.visualNotificationEnabled,
    required this.emergencyContactEnabled,
    required this.onToggle,
    required this.onSensitivityChanged,
    required this.onVibrationToggle,
    required this.onVisualNotificationToggle,
    required this.onEmergencyContactToggle,
    required this.onTest,
  });

  @override
  State<EmergencySoundCard> createState() => _EmergencySoundCardState();
}

class _EmergencySoundCardState extends State<EmergencySoundCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isEnabled
              ? colorScheme.primary.withValues(alpha: 0.3)
              : colorScheme.outline.withValues(alpha: 0.2),
          width: widget.isEnabled ? 2 : 1,
        ),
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
      child: Column(
        children: [
          // Main card header
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Row(
                children: [
                  // Sound type icon
                  Container(
                    width: 12.w,
                    height: 12.w,
                    decoration: BoxDecoration(
                      color: widget.isEnabled
                          ? colorScheme.primary.withValues(alpha: 0.1)
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: CustomIconWidget(
                        iconName: widget.iconName,
                        color: widget.isEnabled
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                        size: 6.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),

                  // Sound type info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.soundType,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: widget.isEnabled
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          widget.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Main toggle switch
                  Switch(
                    value: widget.isEnabled,
                    onChanged: (value) {
                      HapticFeedback.lightImpact();
                      widget.onToggle(value);
                    },
                    activeColor: colorScheme.primary,
                    inactiveThumbColor: colorScheme.outline,
                    inactiveTrackColor: colorScheme.surfaceContainerHighest,
                  ),

                  // Expand/collapse indicator
                  CustomIconWidget(
                    iconName: _isExpanded ? 'expand_less' : 'expand_more',
                    color: colorScheme.onSurfaceVariant,
                    size: 5.w,
                  ),
                ],
              ),
            ),
          ),

          // Expanded settings
          if (_isExpanded && widget.isEnabled) ...[
            Divider(
              color: colorScheme.outline.withValues(alpha: 0.2),
              height: 1,
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sensitivity slider
                  Text(
                    'Detection Sensitivity',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    children: [
                      Text(
                        'Low',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: widget.sensitivity,
                          min: 0.0,
                          max: 1.0,
                          divisions: 10,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            widget.onSensitivityChanged(value);
                          },
                          activeColor: colorScheme.primary,
                          inactiveColor:
                              colorScheme.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      Text(
                        'High',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),

                  // Alert options
                  Text(
                    'Alert Options',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 1.h),

                  // Vibration toggle
                  _buildAlertOption(
                    context,
                    'Vibration Pattern',
                    'Strong haptic feedback',
                    'vibration',
                    widget.vibrationEnabled,
                    widget.onVibrationToggle,
                  ),

                  // Visual notification toggle
                  _buildAlertOption(
                    context,
                    'Visual Notification',
                    'Screen flash and banner',
                    'flash_on',
                    widget.visualNotificationEnabled,
                    widget.onVisualNotificationToggle,
                  ),

                  // Emergency contact toggle
                  _buildAlertOption(
                    context,
                    'Emergency Contact',
                    'Auto-message trusted contacts',
                    'contact_phone',
                    widget.emergencyContactEnabled,
                    widget.onEmergencyContactToggle,
                  ),

                  SizedBox(height: 2.h),

                  // Test button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        widget.onTest();
                      },
                      icon: CustomIconWidget(
                        iconName: 'play_arrow',
                        color: colorScheme.primary,
                        size: 4.w,
                      ),
                      label: Text(
                        'Test Detection',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        side: BorderSide(
                          color: colorScheme.primary,
                          width: 1.5,
                        ),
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

  Widget _buildAlertOption(
    BuildContext context,
    String title,
    String subtitle,
    String iconName,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: colorScheme.onSurfaceVariant,
            size: 4.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (newValue) {
              HapticFeedback.lightImpact();
              onChanged(newValue);
            },
            activeColor: colorScheme.primary,
            inactiveThumbColor: colorScheme.outline,
            inactiveTrackColor: colorScheme.surfaceContainerHighest,
          ),
        ],
      ),
    );
  }
}
