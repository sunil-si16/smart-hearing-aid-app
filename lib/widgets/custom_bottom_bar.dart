import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom BottomNavigationBar widget implementing Clinical Minimalism design
/// Optimized for hearing aid users with large touch targets and high contrast
class CustomBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final double elevation;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    this.onTap,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.elevation = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.light
                ? const Color(0x14000000)
                : const Color(0x1FFFFFFF),
            offset: const Offset(0, -2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            // Haptic feedback for tactile reassurance
            HapticFeedback.lightImpact();

            // Navigate to respective routes
            switch (index) {
              case 0:
                Navigator.pushNamed(context, '/environment-presets');
                break;
              case 1:
                Navigator.pushNamed(context, '/hearing-health-tracking');
                break;
              case 2:
                Navigator.pushNamed(context, '/emergency-sound-detection');
                break;
            }

            onTap?.call(index);
          },
          backgroundColor: Colors.transparent,
          selectedItemColor: selectedItemColor ?? colorScheme.primary,
          unselectedItemColor:
              unselectedItemColor ?? colorScheme.onSurfaceVariant,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
            height: 1.33,
          ),
          unselectedLabelStyle: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.4,
            height: 1.33,
          ),
          selectedIconTheme: IconThemeData(
            size: 28, // Larger icons for better accessibility
            color: selectedItemColor ?? colorScheme.primary,
          ),
          unselectedIconTheme: IconThemeData(
            size: 24,
            color: unselectedItemColor ?? colorScheme.onSurfaceVariant,
          ),
          // Enhanced touch targets for users with motor challenges
          mouseCursor: SystemMouseCursors.click,
          enableFeedback: true,
          items: [
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(Icons.tune_rounded),
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: (selectedItemColor ?? colorScheme.primary)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.tune_rounded),
              ),
              label: 'Presets',
              tooltip:
                  'Environment Presets - Adjust hearing settings for different environments',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(Icons.health_and_safety_rounded),
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: (selectedItemColor ?? colorScheme.primary)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.health_and_safety_rounded),
              ),
              label: 'Health',
              tooltip:
                  'Hearing Health Tracking - Monitor your hearing health progress',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(Icons.emergency_rounded),
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: (selectedItemColor ?? colorScheme.primary)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.emergency_rounded),
              ),
              label: 'Emergency',
              tooltip:
                  'Emergency Sound Detection - Critical sound alerts and safety features',
            ),
          ],
        ),
      ),
    );
  }
}
