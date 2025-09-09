import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Preset creation wizard with environment recording feature
class PresetCreationWizardWidget extends StatefulWidget {
  final Function(Map<String, dynamic>) onPresetCreated;
  final VoidCallback onCancel;

  const PresetCreationWizardWidget({
    super.key,
    required this.onPresetCreated,
    required this.onCancel,
  });

  @override
  State<PresetCreationWizardWidget> createState() =>
      _PresetCreationWizardWidgetState();
}

class _PresetCreationWizardWidgetState
    extends State<PresetCreationWizardWidget> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();

  int _currentStep = 0;
  String _selectedIcon = 'home';
  bool _isRecording = false;
  String? _recordingPath;
  double _noiseReduction = 0.5;
  double _speechEnhancement = 0.7;
  bool _directionalMicrophone = true;
  bool _autoSwitching = false;

  final List<Map<String, String>> _availableIcons = [
    {'icon': 'home', 'name': 'Home'},
    {'icon': 'restaurant', 'name': 'Restaurant'},
    {'icon': 'directions_car', 'name': 'Car'},
    {'icon': 'nature', 'name': 'Outdoor'},
    {'icon': 'local_movies', 'name': 'Theater'},
    {'icon': 'business', 'name': 'Office'},
    {'icon': 'music_note', 'name': 'Music'},
    {'icon': 'sports', 'name': 'Sports'},
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
        ),
        child: SafeArea(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  offset: const Offset(0, 8),
                  blurRadius: 24,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                // Header
                _buildHeader(context),

                // Progress indicator
                _buildProgressIndicator(context),

                // Content
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildBasicInfoStep(context),
                      _buildEnvironmentRecordingStep(context),
                      _buildAudioSettingsStep(context),
                      _buildReviewStep(context),
                    ],
                  ),
                ),

                // Navigation buttons
                _buildNavigationButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onCancel,
            child: Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: 'close',
                color: colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              'Create New Preset',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Row(
        children: List.generate(4, (index) {
          final isActive = index <= _currentStep;
          // ignore: unused_local_variable
          final isCompleted = index < _currentStep;

          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.symmetric(horizontal: 1.w),
              decoration: BoxDecoration(
                color: isActive
                    ? colorScheme.primary
                    : colorScheme.outline.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBasicInfoStep(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Basic Information',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Give your preset a name and choose an icon that represents the environment.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          SizedBox(height: 3.h),

          // Name input
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Preset Name',
              hintText: 'e.g., Coffee Shop, Home Office',
            ),
            textCapitalization: TextCapitalization.words,
          ),

          SizedBox(height: 2.h),

          // Description input
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description (Optional)',
              hintText: 'Brief description of this environment',
            ),
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
          ),

          SizedBox(height: 3.h),

          // Icon selection
          Text(
            'Choose Icon',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 2.w,
              mainAxisSpacing: 1.h,
              childAspectRatio: 1,
            ),
            itemCount: _availableIcons.length,
            itemBuilder: (context, index) {
              final iconData = _availableIcons[index];
              final isSelected = _selectedIcon == iconData['icon'];

              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _selectedIcon = iconData['icon']!;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary.withValues(alpha: 0.1)
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: iconData['icon']!,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        size: 24,
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        iconData['name']!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEnvironmentRecordingStep(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Environment Recording',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Record a sample of your environment to help optimize audio settings automatically.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),

          SizedBox(height: 4.h),

          // Recording interface
          Center(
            child: Column(
              children: [
                // Recording button
                GestureDetector(
                  onTap: _isRecording ? _stopRecording : _startRecording,
                  child: Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color: _isRecording
                          ? colorScheme.error
                          : colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isRecording
                                  ? colorScheme.error
                                  : colorScheme.primary)
                              .withValues(alpha: 0.3),
                          offset: const Offset(0, 4),
                          blurRadius: 12,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: CustomIconWidget(
                      iconName: _isRecording ? 'stop' : 'mic',
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),

                SizedBox(height: 2.h),

                Text(
                  _isRecording ? 'Recording...' : 'Tap to Record',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color:
                        _isRecording ? colorScheme.error : colorScheme.primary,
                  ),
                ),

                if (_isRecording) ...[
                  SizedBox(height: 1.h),
                  Text(
                    'Recording environment audio for analysis',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],

                if (_recordingPath != null && !_isRecording) ...[
                  SizedBox(height: 2.h),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: colorScheme.tertiary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'check_circle',
                          color: colorScheme.tertiary,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Recording Complete',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.tertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          SizedBox(height: 4.h),

          // Skip option
          Center(
            child: TextButton(
              onPressed: () {
                setState(() {
                  _recordingPath = null;
                });
              },
              child: Text(
                'Skip Recording (Use Default Settings)',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioSettingsStep(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Audio Settings',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Fine-tune the audio processing settings for this environment.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          SizedBox(height: 3.h),

          // Noise Reduction
          _buildSliderSetting(
            context,
            title: 'Noise Reduction',
            subtitle: 'Reduce background noise',
            value: _noiseReduction,
            onChanged: (value) => setState(() => _noiseReduction = value),
          ),

          SizedBox(height: 2.h),

          // Speech Enhancement
          _buildSliderSetting(
            context,
            title: 'Speech Enhancement',
            subtitle: 'Enhance speech clarity',
            value: _speechEnhancement,
            onChanged: (value) => setState(() => _speechEnhancement = value),
          ),

          SizedBox(height: 2.h),

          // Directional Microphone
          _buildSwitchSetting(
            context,
            title: 'Directional Microphone',
            subtitle: 'Focus on sounds from specific directions',
            value: _directionalMicrophone,
            onChanged: (value) =>
                setState(() => _directionalMicrophone = value),
          ),

          SizedBox(height: 2.h),

          // Auto-switching
          _buildSwitchSetting(
            context,
            title: 'Auto-switching',
            subtitle: 'Automatically activate this preset when detected',
            value: _autoSwitching,
            onChanged: (value) => setState(() => _autoSwitching = value),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderSetting(
    BuildContext context, {
    required String title,
    required String subtitle,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 1.h),
        Slider(
          value: value,
          onChanged: (newValue) {
            HapticFeedback.lightImpact();
            onChanged(newValue);
          },
          divisions: 10,
          label: '${(value * 100).round()}%',
        ),
      ],
    );
  }

  Widget _buildSwitchSetting(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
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
        ),
      ],
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review & Create',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Review your preset settings before creating.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),

          SizedBox(height: 3.h),

          // Preview card
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                // Icon and name
                Row(
                  children: [
                    Container(
                      width: 15.w,
                      height: 15.w,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CustomIconWidget(
                        iconName: _selectedIcon,
                        color: colorScheme.primary,
                        size: 32,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameController.text.isNotEmpty
                                ? _nameController.text
                                : 'Unnamed Preset',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_descriptionController.text.isNotEmpty)
                            Text(
                              _descriptionController.text,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 2.h),

                // Settings summary
                _buildSettingSummary(
                    'Noise Reduction', '${(_noiseReduction * 100).round()}%'),
                _buildSettingSummary('Speech Enhancement',
                    '${(_speechEnhancement * 100).round()}%'),
                _buildSettingSummary('Directional Microphone',
                    _directionalMicrophone ? 'Enabled' : 'Disabled'),
                _buildSettingSummary(
                    'Auto-switching', _autoSwitching ? 'Enabled' : 'Disabled'),
                if (_recordingPath != null)
                  _buildSettingSummary('Environment Recording', 'Included'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingSummary(String label, String value) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                child: Text('Back'),
              ),
            ),
          if (_currentStep > 0) SizedBox(width: 4.w),
          Expanded(
            child: ElevatedButton(
              onPressed: _currentStep == 3 ? _createPreset : _nextStep,
              child: Text(_currentStep == 3 ? 'Create Preset' : 'Next'),
            ),
          ),
        ],
      ),
    );
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        await _audioRecorder.start(const RecordConfig(),
            path: 'environment_recording.m4a');
        setState(() {
          _isRecording = true;
        });

        // Auto-stop after 10 seconds
        Future.delayed(const Duration(seconds: 10), () {
          if (_isRecording) {
            _stopRecording();
          }
        });
      }
    } catch (e) {
      // Handle recording error silently
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _recordingPath = path;
      });
    } catch (e) {
      // Handle stop recording error silently
    }
  }

  void _createPreset() {
    final preset = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': _nameController.text.isNotEmpty
          ? _nameController.text
          : 'Unnamed Preset',
      'description': _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : 'Custom environment preset',
      'icon': _selectedIcon,
      'isDefault': false,
      'lastUsed': DateTime.now(),
      'settings': {
        'noiseReduction': _noiseReduction,
        'speechEnhancement': _speechEnhancement,
        'directionalMicrophone': _directionalMicrophone,
        'autoSwitching': _autoSwitching,
      },
      'recordingPath': _recordingPath,
    };

    widget.onPresetCreated(preset);
  }
}
