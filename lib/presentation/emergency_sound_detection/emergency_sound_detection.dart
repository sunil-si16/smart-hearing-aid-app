import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/emergency_activation_card.dart';
import './widgets/emergency_sound_card.dart';
import './widgets/privacy_controls_widget.dart';
import './widgets/test_mode_widget.dart';
import './widgets/tutorial_section.dart';

class EmergencySoundDetection extends StatefulWidget {
  const EmergencySoundDetection({super.key});

  @override
  State<EmergencySoundDetection> createState() =>
      _EmergencySoundDetectionState();
}

class _EmergencySoundDetectionState extends State<EmergencySoundDetection>
    with TickerProviderStateMixin {
  // Main activation state
  bool _isEmergencyDetectionEnabled = false;
  String _detectionStatus = 'Inactive';
  int _batteryImpact = 15;

  // Test mode state
  bool _isTestMode = false;
  bool _isListening = false;
  double _confidenceScore = 0.0;
  String _detectedSound = '';

  // Tutorial state
  bool _isTutorialExpanded = false;

  // Privacy settings
  bool _onDeviceProcessing = true;
  bool _dataSharing = false;
  bool _cloudBackup = false;

  // Audio recorder for test mode
  AudioRecorder? _audioRecorder;

  // Emergency sound configurations
  final List<Map<String, dynamic>> _emergencySounds = [
    {
      'type': 'Smoke Alarm',
      'icon': 'smoke_detector_alarm',
      'description': 'High-pitched beeping pattern for fire safety',
      'enabled': true,
      'sensitivity': 0.8,
      'vibration': true,
      'visual': true,
      'emergency_contact': true,
    },
    {
      'type': 'Doorbell',
      'icon': 'doorbell',
      'description': 'Visitor notification at your entrance',
      'enabled': false,
      'sensitivity': 0.6,
      'vibration': false,
      'visual': true,
      'emergency_contact': false,
    },
    {
      'type': 'Phone Ring',
      'icon': 'phone_in_talk',
      'description': 'Incoming call alerts from any phone',
      'enabled': true,
      'sensitivity': 0.7,
      'vibration': true,
      'visual': false,
      'emergency_contact': false,
    },
    {
      'type': 'Car Horn',
      'icon': 'directions_car',
      'description': 'Vehicle warning signals nearby',
      'enabled': false,
      'sensitivity': 0.5,
      'vibration': true,
      'visual': true,
      'emergency_contact': false,
    },
    {
      'type': 'Emergency Siren',
      'icon': 'local_police',
      'description': 'Ambulance, police, or fire truck sirens',
      'enabled': true,
      'sensitivity': 0.9,
      'vibration': true,
      'visual': true,
      'emergency_contact': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeAudioRecorder();
    _updateDetectionStatus();
  }

  @override
  void dispose() {
    _audioRecorder?.dispose();
    super.dispose();
  }

  Future<void> _initializeAudioRecorder() async {
    _audioRecorder = AudioRecorder();
  }

  Future<String> _getFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  void _updateDetectionStatus() {
    if (_isEmergencyDetectionEnabled) {
      final enabledSounds =
          _emergencySounds.where((sound) => sound['enabled'] as bool).length;
      setState(() {
        _detectionStatus = 'Monitoring $enabledSounds sound types';
      });
    } else {
      setState(() {
        _detectionStatus = 'Inactive';
      });
    }
  }

  Future<void> _toggleEmergencyDetection(bool enabled) async {
    if (enabled) {
      // Request microphone permission
      final permission = await Permission.microphone.request();
      if (!permission.isGranted) {
        _showPermissionDialog();
        return;
      }
    }

    setState(() {
      _isEmergencyDetectionEnabled = enabled;
    });

    _updateDetectionStatus();

    // Show feedback
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled
              ? 'Emergency detection activated'
              : 'Emergency detection deactivated',
        ),
        backgroundColor: enabled
            ? const Color(0xFF28A745)
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleSoundType(int index, bool enabled) {
    setState(() {
      _emergencySounds[index]['enabled'] = enabled;
    });
    _updateDetectionStatus();
  }

  void _updateSoundSensitivity(int index, double sensitivity) {
    setState(() {
      _emergencySounds[index]['sensitivity'] = sensitivity;
    });
  }

  void _toggleSoundOption(int index, String option, bool enabled) {
    setState(() {
      _emergencySounds[index][option] = enabled;
    });
  }

  Future<void> _testSoundDetection(int index) async {
    final soundType = _emergencySounds[index]['type'] as String;

    // Simulate detection test
    setState(() {
      _isTestMode = true;
      _isListening = true;
      _detectedSound = '';
      _confidenceScore = 0.0;
    });

    // Start audio recording for test
    try {
      if (await _audioRecorder!.hasPermission()) {
        final filePath = await _getFilePath();

        await _audioRecorder!.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
          ),
          path: filePath,
        );

        // Simulate detection after 3 seconds
        await Future.delayed(const Duration(seconds: 3));

        // Simulate detection result
        setState(() {
          _detectedSound = soundType;
          _confidenceScore = 0.85 + (0.1 * (index % 2)); // Vary confidence
          _isListening = false;
        });

        await _audioRecorder!.stop();

        // Show result feedback
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Test completed: ${(_confidenceScore * 100).toInt()}% confidence',
            ),
            backgroundColor: _confidenceScore > 0.7
                ? const Color(0xFF28A745)
                : const Color(0xFFF66A0A),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isListening = false;
      });
      _showErrorMessage('Test failed. Please check microphone permissions.');
    }
  }

  Future<void> _startGlobalTest() async {
    if (await _audioRecorder!.hasPermission()) {
      setState(() {
        _isTestMode = true;
        _isListening = true;
        _detectedSound = '';
        _confidenceScore = 0.0;
      });

      try {
        final filePath = await _getFilePath();

        await _audioRecorder!.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
          ),
          path: filePath,
        );
      } catch (e) {
        _showErrorMessage('Failed to start test mode');
      }
    } else {
      _showPermissionDialog();
    }
  }

  Future<void> _stopGlobalTest() async {
    try {
      await _audioRecorder!.stop();
      setState(() {
        _isListening = false;
      });
    } catch (e) {
      _showErrorMessage('Failed to stop test mode');
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'mic',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Text('Microphone Permission'),
            ],
          ),
          content: Text(
            'Emergency sound detection requires microphone access to monitor for critical sounds. Please grant permission in your device settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFD73A49),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _viewPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Privacy Policy'),
          content: SingleChildScrollView(
            child: Text(
              'HearClear DSP Privacy Policy\n\n'
              '1. Data Collection: We only collect anonymous usage statistics to improve detection accuracy.\n\n'
              '2. Audio Processing: All audio analysis happens locally on your device. No audio data is transmitted to our servers.\n\n'
              '3. Emergency Contacts: Contact information is stored locally and only used for emergency notifications.\n\n'
              '4. Third-Party Services: We may use anonymized data to improve our machine learning models.\n\n'
              '5. Data Retention: Personal data is retained only as long as necessary for app functionality.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _clearAllData() {
    setState(() {
      _isEmergencyDetectionEnabled = false;
      _isTestMode = false;
      _dataSharing = false;
      _cloudBackup = false;

      // Reset all sound configurations
      for (var sound in _emergencySounds) {
        sound['enabled'] = false;
        sound['sensitivity'] = 0.5;
        sound['vibration'] = false;
        sound['visual'] = false;
        sound['emergency_contact'] = false;
      }
    });

    _updateDetectionStatus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('All data cleared successfully'),
        backgroundColor: const Color(0xFF28A745),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Emergency Detection',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        backgroundColor: colorScheme.surface,
        elevation: 2,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: colorScheme.onSurface,
            size: 6.w,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isTestMode = !_isTestMode;
              });
            },
            icon: CustomIconWidget(
              iconName: _isTestMode ? 'science' : 'science_outlined',
              color: _isTestMode
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
              size: 6.w,
            ),
            tooltip: 'Toggle test mode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 2.h),

            // Main activation card
            EmergencyActivationCard(
              isEnabled: _isEmergencyDetectionEnabled,
              onToggle: _toggleEmergencyDetection,
              batteryImpact: _batteryImpact,
              status: _detectionStatus,
            ),

            // Test mode widget
            TestModeWidget(
              isTestMode: _isTestMode,
              isListening: _isListening,
              confidenceScore: _confidenceScore,
              detectedSound: _detectedSound,
              onStartTest: _startGlobalTest,
              onStopTest: _stopGlobalTest,
            ),

            SizedBox(height: 2.h),

            // Emergency sound cards
            ...List.generate(_emergencySounds.length, (index) {
              final sound = _emergencySounds[index];
              return EmergencySoundCard(
                soundType: sound['type'] as String,
                iconName: sound['icon'] as String,
                description: sound['description'] as String,
                isEnabled: sound['enabled'] as bool,
                sensitivity: sound['sensitivity'] as double,
                vibrationEnabled: sound['vibration'] as bool,
                visualNotificationEnabled: sound['visual'] as bool,
                emergencyContactEnabled: sound['emergency_contact'] as bool,
                onToggle: (enabled) => _toggleSoundType(index, enabled),
                onSensitivityChanged: (sensitivity) =>
                    _updateSoundSensitivity(index, sensitivity),
                onVibrationToggle: (enabled) =>
                    _toggleSoundOption(index, 'vibration', enabled),
                onVisualNotificationToggle: (enabled) =>
                    _toggleSoundOption(index, 'visual', enabled),
                onEmergencyContactToggle: (enabled) =>
                    _toggleSoundOption(index, 'emergency_contact', enabled),
                onTest: () => _testSoundDetection(index),
              );
            }),

            SizedBox(height: 2.h),

            // Tutorial section
            TutorialSection(
              isExpanded: _isTutorialExpanded,
              onToggle: () {
                setState(() {
                  _isTutorialExpanded = !_isTutorialExpanded;
                });
              },
            ),

            SizedBox(height: 2.h),

            // Privacy controls
            PrivacyControlsWidget(
              onDeviceProcessing: _onDeviceProcessing,
              dataSharing: _dataSharing,
              cloudBackup: _cloudBackup,
              onDeviceProcessingToggle: (enabled) {
                setState(() {
                  _onDeviceProcessing = enabled;
                });
              },
              onDataSharingToggle: (enabled) {
                setState(() {
                  _dataSharing = enabled;
                });
              },
              onCloudBackupToggle: (enabled) {
                setState(() {
                  _cloudBackup = enabled;
                });
              },
              onViewPrivacyPolicy: _viewPrivacyPolicy,
              onClearData: _clearAllData,
            ),

            SizedBox(height: 10.h), // Bottom padding for navigation
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: 2, // Emergency tab
        onTap: (index) {
          // Navigation handled by CustomBottomBar
        },
      ),
    );
  }
}
