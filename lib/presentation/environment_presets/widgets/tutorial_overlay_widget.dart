import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Tutorial overlay widget for first-time users
class TutorialOverlayWidget extends StatefulWidget {
  final VoidCallback onComplete;

  const TutorialOverlayWidget({
    super.key,
    required this.onComplete,
  });

  @override
  State<TutorialOverlayWidget> createState() => _TutorialOverlayWidgetState();
}

class _TutorialOverlayWidgetState extends State<TutorialOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _currentStep = 0;

  final List<Map<String, dynamic>> _tutorialSteps = [
    {
      'title': 'Welcome to Environment Presets',
      'description':
          'Optimize your hearing experience for different environments with custom audio settings.',
      'icon': 'tune',
      'position': {'top': 20.h, 'left': 10.w, 'right': 10.w},
    },
    {
      'title': 'Tap to Activate',
      'description':
          'Simply tap any preset card to activate it instantly. You\'ll feel haptic feedback confirming the change.',
      'icon': 'touch_app',
      'position': {'top': 35.h, 'left': 10.w, 'right': 10.w},
    },
    {
      'title': 'Long Press for Options',
      'description':
          'Long press on any preset to access editing options, duplication, and deletion features.',
      'icon': 'more_vert',
      'position': {'top': 50.h, 'left': 10.w, 'right': 10.w},
    },
    {
      'title': 'Swipe for Quick Actions',
      'description':
          'Swipe right on preset cards to quickly activate them or access customization options.',
      'icon': 'swipe',
      'position': {'top': 65.h, 'left': 10.w, 'right': 10.w},
    },
    {
      'title': 'Create New Presets',
      'description':
          'Use the + button to create new presets with environment recording and custom audio settings.',
      'icon': 'add_circle',
      'position': {'bottom': 15.h, 'left': 10.w, 'right': 10.w},
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentStepData = _tutorialSteps[_currentStep];

    return Material(
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.8 * _fadeAnimation.value),
            ),
            child: Stack(
              children: [
                // Tutorial content
                Positioned(
                  top: (currentStepData['position']
                      as Map<String, double>)['top'],
                  bottom: (currentStepData['position']
                      as Map<String, double>)['bottom'],
                  left: (currentStepData['position']
                      as Map<String, double>)['left'],
                  right: (currentStepData['position']
                      as Map<String, double>)['right'],
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            offset: const Offset(0, 8),
                            blurRadius: 24,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icon
                          Container(
                            width: 20.w,
                            height: 20.w,
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: CustomIconWidget(
                              iconName: currentStepData['icon'] as String,
                              color: colorScheme.primary,
                              size: 40,
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // Title
                          Text(
                            currentStepData['title'] as String,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: 1.h),

                          // Description
                          Text(
                            currentStepData['description'] as String,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: 3.h),

                          // Progress dots
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children:
                                List.generate(_tutorialSteps.length, (index) {
                              return Container(
                                width: 8,
                                height: 8,
                                margin: EdgeInsets.symmetric(horizontal: 1.w),
                                decoration: BoxDecoration(
                                  color: index == _currentStep
                                      ? colorScheme.primary
                                      : colorScheme.outline
                                          .withValues(alpha: 0.3),
                                  shape: BoxShape.circle,
                                ),
                              );
                            }),
                          ),

                          SizedBox(height: 3.h),

                          // Navigation buttons
                          Row(
                            children: [
                              if (_currentStep > 0)
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _previousStep,
                                    style: OutlinedButton.styleFrom(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 1.5.h),
                                    ),
                                    child: Text('Back'),
                                  ),
                                ),
                              if (_currentStep > 0) SizedBox(width: 4.w),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed:
                                      _currentStep == _tutorialSteps.length - 1
                                          ? _completeTutorial
                                          : _nextStep,
                                  style: ElevatedButton.styleFrom(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 1.5.h),
                                  ),
                                  child: Text(
                                    _currentStep == _tutorialSteps.length - 1
                                        ? 'Get Started'
                                        : 'Next',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Skip button
                Positioned(
                  top: 8.h,
                  right: 4.w,
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: GestureDetector(
                      onTap: _completeTutorial,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 1.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Skip',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _nextStep() {
    if (_currentStep < _tutorialSteps.length - 1) {
      HapticFeedback.lightImpact();
      _animationController.reset();
      setState(() {
        _currentStep++;
      });
      _animationController.forward();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      HapticFeedback.lightImpact();
      _animationController.reset();
      setState(() {
        _currentStep--;
      });
      _animationController.forward();
    }
  }

  void _completeTutorial() {
    HapticFeedback.mediumImpact();
    _animationController.reverse().then((_) {
      widget.onComplete();
    });
  }
}
