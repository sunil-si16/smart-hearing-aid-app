import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class TutorialSection extends StatefulWidget {
  final bool isExpanded;
  final VoidCallback onToggle;

  const TutorialSection({
    super.key,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  State<TutorialSection> createState() => _TutorialSectionState();
}

class _TutorialSectionState extends State<TutorialSection> {
  final List<Map<String, dynamic>> _tutorialData = [
    {
      'title': 'Smoke Alarm',
      'description':
          'High-pitched beeping pattern, typically 3-4 beeps followed by silence',
      'iconName': 'smoke_detector_alarm',
      'audioUrl': 'https://www.soundjay.com/misc/sounds/smoke-alarm.wav',
      'waveform': [0.2, 0.8, 0.9, 0.3, 0.1, 0.7, 0.9, 0.4, 0.2],
      'frequency': '3000-4000 Hz',
      'pattern': 'Intermittent beeping',
    },
    {
      'title': 'Doorbell',
      'description': 'Melodic chime or simple ding-dong sound at your entrance',
      'iconName': 'doorbell',
      'audioUrl': 'https://www.soundjay.com/misc/sounds/doorbell.wav',
      'waveform': [0.1, 0.3, 0.6, 0.8, 0.5, 0.3, 0.6, 0.8, 0.2],
      'frequency': '200-800 Hz',
      'pattern': 'Single or double chime',
    },
    {
      'title': 'Phone Ring',
      'description':
          'Traditional ringing or modern ringtone from landline or mobile',
      'iconName': 'phone_in_talk',
      'audioUrl': 'https://www.soundjay.com/misc/sounds/phone-ring.wav',
      'waveform': [0.4, 0.7, 0.9, 0.6, 0.3, 0.7, 0.9, 0.5, 0.2],
      'frequency': '400-1000 Hz',
      'pattern': 'Rhythmic ringing',
    },
    {
      'title': 'Car Horn',
      'description':
          'Loud honking sound from vehicles, often used as warning signal',
      'iconName': 'directions_car',
      'audioUrl': 'https://www.soundjay.com/misc/sounds/car-horn.wav',
      'waveform': [0.8, 0.9, 0.9, 0.8, 0.7, 0.8, 0.9, 0.8, 0.6],
      'frequency': '200-500 Hz',
      'pattern': 'Sustained honking',
    },
    {
      'title': 'Emergency Siren',
      'description': 'Wailing sound from ambulance, police, or fire trucks',
      'iconName': 'local_police',
      'audioUrl': 'https://www.soundjay.com/misc/sounds/siren.wav',
      'waveform': [0.3, 0.6, 0.9, 0.7, 0.4, 0.6, 0.9, 0.8, 0.5],
      'frequency': '300-1200 Hz',
      'pattern': 'Rising and falling',
    },
  ];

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
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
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
          // Header
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              widget.onToggle();
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'school',
                    color: colorScheme.primary,
                    size: 6.w,
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sound Tutorial',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          'Learn about emergency sounds and their patterns',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomIconWidget(
                    iconName: widget.isExpanded ? 'expand_less' : 'expand_more',
                    color: colorScheme.onSurfaceVariant,
                    size: 5.w,
                  ),
                ],
              ),
            ),
          ),

          // Tutorial content
          if (widget.isExpanded) ...[
            Divider(
              color: colorScheme.outline.withValues(alpha: 0.2),
              height: 1,
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: _tutorialData.map((sound) {
                  return _buildSoundTutorialCard(context, sound);
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSoundTutorialCard(
      BuildContext context, Map<String, dynamic> sound) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sound header
          Row(
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: sound['iconName'],
                    color: colorScheme.primary,
                    size: 5.w,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sound['title'],
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      sound['description'],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // Play button
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _playAudioSample(sound['audioUrl']);
                },
                icon: CustomIconWidget(
                  iconName: 'play_circle_filled',
                  color: colorScheme.primary,
                  size: 6.w,
                ),
                tooltip: 'Play audio sample',
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Waveform visualization
          Container(
            height: 6.h,
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: (sound['waveform'] as List<double>).map((amplitude) {
                return Container(
                  width: 0.8.w,
                  height: amplitude * 4.h + 1.h,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(0.4.w),
                  ),
                );
              }).toList(),
            ),
          ),

          SizedBox(height: 2.h),

          // Sound characteristics
          Row(
            children: [
              Expanded(
                child: _buildCharacteristic(
                  context,
                  'Frequency',
                  sound['frequency'],
                  'graphic_eq',
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildCharacteristic(
                  context,
                  'Pattern',
                  sound['pattern'],
                  'pattern',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCharacteristic(
    BuildContext context,
    String label,
    String value,
    String iconName,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: colorScheme.primary,
            size: 4.w,
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _playAudioSample(String audioUrl) {
    // In a real implementation, this would play the audio sample
    // For now, we'll show a snackbar to indicate the action
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Playing audio sample...'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
