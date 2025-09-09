import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom TabBar widget implementing Clinical Minimalism design
/// Supports progressive disclosure pattern for hearing aid management
class CustomTabBar extends StatelessWidget implements PreferredSizeWidget {
  final List<CustomTab> tabs;
  final TabController? controller;
  final ValueChanged<int>? onTap;
  final Color? labelColor;
  final Color? unselectedLabelColor;
  final Color? indicatorColor;
  final double indicatorWeight;
  final EdgeInsetsGeometry labelPadding;
  final bool isScrollable;
  final TabAlignment? tabAlignment;

  const CustomTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.labelColor,
    this.unselectedLabelColor,
    this.indicatorColor,
    this.indicatorWeight = 3.0,
    this.labelPadding = const EdgeInsets.symmetric(horizontal: 16),
    this.isScrollable = false,
    this.tabAlignment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.brightness == Brightness.light
                ? const Color(0xFFE1E4E8)
                : const Color(0xFF30363D),
            width: 1.0,
          ),
        ),
      ),
      child: TabBar(
        controller: controller,
        onTap: (index) {
          // Haptic feedback for tactile reassurance
          HapticFeedback.lightImpact();
          onTap?.call(index);
        },
        tabs: tabs
            .map((tab) => Tab(
                  icon: tab.icon,
                  text: tab.text,
                  child: tab.child,
                ))
            .toList(),
        labelColor: labelColor ?? colorScheme.primary,
        unselectedLabelColor:
            unselectedLabelColor ?? colorScheme.onSurfaceVariant,
        indicatorColor: indicatorColor ?? colorScheme.primary,
        indicatorWeight: indicatorWeight,
        indicatorSize: TabBarIndicatorSize.label,
        labelPadding: labelPadding,
        isScrollable: isScrollable,
        tabAlignment: tabAlignment,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          height: 1.43,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
          height: 1.43,
        ),
        // Enhanced accessibility
        mouseCursor: SystemMouseCursors.click,
        enableFeedback: true,
        splashFactory: InkRipple.splashFactory,
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return colorScheme.primary.withValues(alpha: 0.04);
          }
          if (states.contains(WidgetState.focused)) {
            return colorScheme.primary.withValues(alpha: 0.08);
          }
          if (states.contains(WidgetState.pressed)) {
            return colorScheme.primary.withValues(alpha: 0.12);
          }
          return null;
        }),
        // Minimum touch target size for accessibility
        padding: const EdgeInsets.symmetric(vertical: 8),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}

/// Custom Tab class for enhanced tab configuration
class CustomTab {
  final Widget? icon;
  final String? text;
  final Widget? child;
  final String? tooltip;

  const CustomTab({
    this.icon,
    this.text,
    this.child,
    this.tooltip,
  }) : assert(
          text != null || child != null || icon != null,
          'Either text, child, or icon must be provided',
        );
}

/// Specialized TabBar for hearing aid environment presets
class CustomEnvironmentTabBar extends StatelessWidget
    implements PreferredSizeWidget {
  final TabController? controller;
  final ValueChanged<int>? onTap;

  const CustomEnvironmentTabBar({
    super.key,
    this.controller,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTabBar(
      controller: controller,
      onTap: onTap,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      tabs: const [
        CustomTab(
          icon: Icon(Icons.home_rounded),
          text: 'Home',
          tooltip: 'Home environment settings - Quiet indoor spaces',
        ),
        CustomTab(
          icon: Icon(Icons.restaurant_rounded),
          text: 'Restaurant',
          tooltip: 'Restaurant settings - Background noise filtering',
        ),
        CustomTab(
          icon: Icon(Icons.directions_car_rounded),
          text: 'Car',
          tooltip: 'Car environment - Road noise reduction',
        ),
        CustomTab(
          icon: Icon(Icons.nature_rounded),
          text: 'Outdoor',
          tooltip: 'Outdoor settings - Wind and environmental noise',
        ),
        CustomTab(
          icon: Icon(Icons.music_note_rounded),
          text: 'Music',
          tooltip: 'Music mode - Enhanced audio quality for music',
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}

/// Specialized TabBar for hearing health tracking periods
class CustomHealthTrackingTabBar extends StatelessWidget
    implements PreferredSizeWidget {
  final TabController? controller;
  final ValueChanged<int>? onTap;

  const CustomHealthTrackingTabBar({
    super.key,
    this.controller,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTabBar(
      controller: controller,
      onTap: onTap,
      tabs: const [
        CustomTab(
          text: 'Daily',
          tooltip: 'Daily hearing health metrics and usage patterns',
        ),
        CustomTab(
          text: 'Weekly',
          tooltip: 'Weekly hearing health trends and progress',
        ),
        CustomTab(
          text: 'Monthly',
          tooltip: 'Monthly hearing health analysis and reports',
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
