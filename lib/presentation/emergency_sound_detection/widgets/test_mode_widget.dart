import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class TestModeWidget extends StatefulWidget {
  final bool isTestMode;
  final bool isListening;
  final double confidenceScore;
  final String detectedSound;
  final VoidCallback onStartTest;
  final VoidCallback onStopTest;

  const TestModeWidget({
    super.key,
    required this.isTestMode,
    required this.isListening,
    required this.confidenceScore,
    required this.detectedSound,
    required this.onStartTest,
    required this.onStopTest,
  });

  @override
  State<TestModeWidget> createState() => _TestModeWidgetState();
}

class _TestModeWidgetState extends State<TestModeWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(TestModeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isListening && !oldWidget.isListening) {
      _pulseController.repeat(reverse: true);
      _waveController.repeat();
    } else if (!widget.isListening && oldWidget.isListening) {
      _pulseController.stop();
      _waveController.stop();
      _pulseController.reset();
      _waveController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (!widget.isTestMode) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isListening
              ? colorScheme.primary.withValues(alpha: 0.3)
              : colorScheme.outline.withValues(alpha: 0.2),
          width: widget.isListening ? 2 : 1,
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
          // Header
          Row(
            children: [
              CustomIconWidget(
                iconName: 'science',
                color: colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Text(
                'Test Mode',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),

          SizedBox(height: 3.h),

          // Listening visualization
          if (widget.isListening) ...[
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colorScheme.primary.withValues(alpha: 0.3),
                          colorScheme.primary.withValues(alpha: 0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 20.w,
                        height: 20.w,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: CustomIconWidget(
                            iconName: 'mic',
                            color: Colors.white,
                            size: 8.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: 2.h),

            // Sound wave visualization
            AnimatedBuilder(
              animation: _waveAnimation,
              builder: (context, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final delay = index * 0.2;
                    final animationValue =
                        (_waveAnimation.value - delay).clamp(0.0, 1.0);
                    final height = 2.h + (4.h * animationValue);

                    return Container(
                      width: 1.w,
                      height: height,
                      margin: EdgeInsets.symmetric(horizontal: 0.5.w),
                      decoration: BoxDecoration(
                        color: colorScheme.primary
                            .withValues(alpha: animationValue),
                        borderRadius: BorderRadius.circular(0.5.w),
                      ),
                    );
                  }),
                );
              },
            ),

            SizedBox(height: 2.h),

            Text(
              'Listening for emergency sounds...',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ] else ...[
            // Static microphone icon
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'mic_off',
                  color: colorScheme.onSurfaceVariant,
                  size: 8.w,
                ),
              ),
            ),

            SizedBox(height: 2.h),

            Text(
              'Ready to test detection accuracy',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],

          SizedBox(height: 3.h),

          // Detection results
          if (widget.detectedSound.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: widget.confidenceScore > 0.7
                    ? const Color(0xFF28A745).withValues(alpha: 0.1)
                    : const Color(0xFFF66A0A).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.confidenceScore > 0.7
                      ? const Color(0xFF28A745).withValues(alpha: 0.3)
                      : const Color(0xFFF66A0A).withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: widget.confidenceScore > 0.7
                            ? 'check_circle'
                            : 'warning',
                        color: widget.confidenceScore > 0.7
                            ? const Color(0xFF28A745)
                            : const Color(0xFFF66A0A),
                        size: 5.w,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          'Detected: ${widget.detectedSound}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.h),

                  // Confidence score
                  Row(
                    children: [
                      Text(
                        'Confidence: ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: widget.confidenceScore,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            widget.confidenceScore > 0.7
                                ? const Color(0xFF28A745)
                                : const Color(0xFFF66A0A),
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        '${(widget.confidenceScore * 100).toInt()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
          ],

          // Control button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                if (widget.isListening) {
                  widget.onStopTest();
                } else {
                  widget.onStartTest();
                }
              },
              icon: CustomIconWidget(
                iconName: widget.isListening ? 'stop' : 'play_arrow',
                color: Colors.white,
                size: 4.w,
              ),
              label: Text(
                widget.isListening ? 'Stop Test' : 'Start Test',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.isListening
                    ? const Color(0xFFD73A49)
                    : colorScheme.primary,
                padding: EdgeInsets.symmetric(vertical: 2.h),
              ),
            ),
          ),

          SizedBox(height: 1.h),

          // Instructions
          Text(
            widget.isListening
                ? 'Play an emergency sound to test detection'
                : 'Test how well the app detects different emergency sounds',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
