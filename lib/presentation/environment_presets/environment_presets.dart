import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/preset_context_menu_widget.dart';
import './widgets/preset_creation_wizard_widget.dart';
import './widgets/preset_grid_widget.dart';
import './widgets/tutorial_overlay_widget.dart';

/// Environment Presets screen for managing audio settings across different listening scenarios
class EnvironmentPresets extends StatefulWidget {
  const EnvironmentPresets({super.key});

  @override
  State<EnvironmentPresets> createState() => _EnvironmentPresetsState();
}

class _EnvironmentPresetsState extends State<EnvironmentPresets>
    with TickerProviderStateMixin {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  List<Map<String, dynamic>> _presets = [];
  String? _activePresetId;
  bool _isLoading = true;
  bool _showTutorial = false;
  bool _showContextMenu = false;
  bool _showCreationWizard = false;
  Map<String, dynamic>? _selectedPreset;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;

  // Mock data for environment presets
  final List<Map<String, dynamic>> _mockPresets = [
    {
      "id": "1",
      "name": "Restaurant",
      "description":
          "Optimized for dining environments with background chatter",
      "icon": "restaurant",
      "isDefault": false,
      "lastUsed": DateTime.now().subtract(const Duration(hours: 2)),
      "settings": {
        "noiseReduction": 0.8,
        "speechEnhancement": 0.9,
        "directionalMicrophone": true,
        "autoSwitching": true,
      },
    },
    {
      "id": "2",
      "name": "Home Office",
      "description": "Quiet indoor environment for work and calls",
      "icon": "business",
      "isDefault": true,
      "lastUsed": DateTime.now().subtract(const Duration(minutes: 30)),
      "settings": {
        "noiseReduction": 0.3,
        "speechEnhancement": 0.6,
        "directionalMicrophone": false,
        "autoSwitching": true,
      },
    },
    {
      "id": "3",
      "name": "Outdoor Walk",
      "description": "Wind and environmental noise reduction",
      "icon": "nature",
      "isDefault": false,
      "lastUsed": DateTime.now().subtract(const Duration(days: 1)),
      "settings": {
        "noiseReduction": 0.7,
        "speechEnhancement": 0.5,
        "directionalMicrophone": true,
        "autoSwitching": false,
      },
    },
    {
      "id": "4",
      "name": "Car Drive",
      "description": "Road noise filtering for clear conversation",
      "icon": "directions_car",
      "isDefault": false,
      "lastUsed": DateTime.now().subtract(const Duration(hours: 6)),
      "settings": {
        "noiseReduction": 0.9,
        "speechEnhancement": 0.8,
        "directionalMicrophone": true,
        "autoSwitching": true,
      },
    },
    {
      "id": "5",
      "name": "Theater Mode",
      "description": "Enhanced audio quality for entertainment",
      "icon": "local_movies",
      "isDefault": false,
      "lastUsed": DateTime.now().subtract(const Duration(days: 3)),
      "settings": {
        "noiseReduction": 0.2,
        "speechEnhancement": 0.4,
        "directionalMicrophone": false,
        "autoSwitching": false,
      },
    },
    {
      "id": "6",
      "name": "Music Listening",
      "description": "Optimized for music with enhanced frequency range",
      "icon": "music_note",
      "isDefault": false,
      "lastUsed": DateTime.now().subtract(const Duration(hours: 12)),
      "settings": {
        "noiseReduction": 0.1,
        "speechEnhancement": 0.2,
        "directionalMicrophone": false,
        "autoSwitching": false,
      },
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadPresets();
    _checkFirstTimeUser();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fabScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  Future<void> _loadPresets() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate loading delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Load presets from mock data
    setState(() {
      _presets = List.from(_mockPresets);
      _activePresetId = _presets.firstWhere(
        (preset) => preset["isDefault"] == true,
        orElse: () => _presets.first,
      )["id"];
      _isLoading = false;
    });
  }

  Future<void> _checkFirstTimeUser() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenTutorial =
        prefs.getBool('environment_presets_tutorial_seen') ?? false;

    if (!hasSeenTutorial) {
      setState(() {
        _showTutorial = true;
      });
    }
  }

  Future<void> _completeTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('environment_presets_tutorial_seen', true);
    setState(() {
      _showTutorial = false;
    });
  }

  Future<void> _refreshPresets() async {
    HapticFeedback.lightImpact();

    // Simulate environment detection accuracy update
    await Future.delayed(const Duration(seconds: 1));

    // Update last used timestamps for active preset
    if (_activePresetId != null) {
      final activeIndex =
          _presets.indexWhere((preset) => preset["id"] == _activePresetId);
      if (activeIndex != -1) {
        setState(() {
          _presets[activeIndex]["lastUsed"] = DateTime.now();
        });
      }
    }
  }

  void _activatePreset(Map<String, dynamic> preset) {
    HapticFeedback.mediumImpact();

    setState(() {
      _activePresetId = preset["id"];
      preset["lastUsed"] = DateTime.now();
    });

    // Show activation confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: AppTheme.lightTheme.colorScheme.tertiary,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                '${preset["name"]} activated',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showPresetContextMenu(Map<String, dynamic> preset) {
    setState(() {
      _selectedPreset = preset;
      _showContextMenu = true;
    });
  }

  void _hideContextMenu() {
    setState(() {
      _showContextMenu = false;
      _selectedPreset = null;
    });
  }

  void _editPreset() {
    // Implementation for editing preset
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Edit functionality coming soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _duplicatePreset() {
    if (_selectedPreset != null) {
      HapticFeedback.lightImpact();

      final duplicatedPreset = Map<String, dynamic>.from(_selectedPreset!);
      duplicatedPreset["id"] = DateTime.now().millisecondsSinceEpoch.toString();
      duplicatedPreset["name"] = "${duplicatedPreset["name"]} Copy";
      duplicatedPreset["isDefault"] = false;
      duplicatedPreset["lastUsed"] = DateTime.now();

      setState(() {
        _presets.add(duplicatedPreset);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Preset duplicated successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _deletePreset() {
    if (_selectedPreset != null) {
      HapticFeedback.mediumImpact();

      final presetToDelete = _selectedPreset!;

      setState(() {
        _presets.removeWhere((preset) => preset["id"] == presetToDelete["id"]);

        // If deleted preset was active, set another as active
        if (_activePresetId == presetToDelete["id"]) {
          _activePresetId = _presets.isNotEmpty ? _presets.first["id"] : null;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${presetToDelete["name"]} deleted'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                _presets.add(presetToDelete);
              });
            },
          ),
        ),
      );
    }
  }

  void _setAsDefault() {
    if (_selectedPreset != null) {
      HapticFeedback.lightImpact();

      setState(() {
        // Remove default from all presets
        for (var preset in _presets) {
          preset["isDefault"] = false;
        }

        // Set selected preset as default
        final index = _presets
            .indexWhere((preset) => preset["id"] == _selectedPreset!["id"]);
        if (index != -1) {
          _presets[index]["isDefault"] = true;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_selectedPreset!["name"]} set as default'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showWizard() {
    setState(() {
      _showCreationWizard = true;
    });
  }

  void _hideCreationWizard() {
    setState(() {
      _showCreationWizard = false;
    });
  }

  void _createPreset(Map<String, dynamic> newPreset) {
    HapticFeedback.mediumImpact();

    setState(() {
      _presets.add(newPreset);
      _showCreationWizard = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: AppTheme.lightTheme.colorScheme.tertiary,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                'Preset "${newPreset["name"]}" created successfully',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: CustomAppBar(
        title: 'Environment Presets',
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _showTutorial = true;
              });
            },
            icon: CustomIconWidget(
              iconName: 'help_outline',
              color: colorScheme.onSurface,
              size: 24,
            ),
            tooltip: 'Show tutorial',
          ),
          IconButton(
            onPressed: () {
              // Export/Import functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Export/Import functionality coming soon'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: CustomIconWidget(
              iconName: 'share',
              color: colorScheme.onSurface,
              size: 24,
            ),
            tooltip: 'Export presets',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main content
          RefreshIndicator(
            key: _refreshIndicatorKey,
            onRefresh: _refreshPresets,
            color: colorScheme.primary,
            backgroundColor: colorScheme.surface,
            child: _isLoading
                ? _buildLoadingState()
                : PresetGridWidget(
                    presets: _presets,
                    activePresetId: _activePresetId,
                    onPresetTap: _activatePreset,
                    onPresetLongPress: _showPresetContextMenu,
                    onPresetSwipe: _activatePreset,
                  ),
          ),

          // Context menu overlay
          if (_showContextMenu && _selectedPreset != null)
            PresetContextMenuWidget(
              preset: _selectedPreset!,
              onEdit: _editPreset,
              onDuplicate: _duplicatePreset,
              onDelete: _deletePreset,
              onSetDefault: _setAsDefault,
              onDismiss: _hideContextMenu,
            ),

          // Creation wizard overlay
          if (_showCreationWizard)
            PresetCreationWizardWidget(
              onPresetCreated: _createPreset,
              onCancel: _hideCreationWizard,
            ),

          // Tutorial overlay
          if (_showTutorial)
            TutorialOverlayWidget(
              onComplete: _completeTutorial,
            ),
        ],
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _fabScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _fabScaleAnimation.value,
            child: FloatingActionButton.extended(
              onPressed: () {
                _fabAnimationController.forward().then((_) {
                  _fabAnimationController.reverse();
                });
                _showWizard();
              },
              backgroundColor: colorScheme.primary,
              foregroundColor: Colors.white,
              elevation: 4.0,
              icon: CustomIconWidget(
                iconName: 'add',
                color: Colors.white,
                size: 24,
              ),
              label: Text(
                'Add Preset',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              tooltip: 'Create new environment preset',
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: CustomBottomBar(
        currentIndex: 0,
        onTap: (index) {
          // Navigation handled by CustomBottomBar
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: colorScheme.primary,
            strokeWidth: 3,
          ),
          SizedBox(height: 2.h),
          Text(
            'Loading your presets...',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}