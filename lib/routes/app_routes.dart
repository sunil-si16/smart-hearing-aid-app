import 'package:flutter/material.dart';
import '../presentation/environment_presets/environment_presets.dart';
import '../presentation/emergency_sound_detection/emergency_sound_detection.dart';
import '../presentation/hearing_health_tracking/hearing_health_tracking.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String environmentPresets = '/environment-presets';
  static const String emergencySoundDetection = '/emergency-sound-detection';
  static const String hearingHealthTracking = '/hearing-health-tracking';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const EnvironmentPresets(),
    environmentPresets: (context) => const EnvironmentPresets(),
    emergencySoundDetection: (context) => const EmergencySoundDetection(),
    hearingHealthTracking: (context) => const HearingHealthTracking(),
    // TODO: Add your other routes here
  };
}
