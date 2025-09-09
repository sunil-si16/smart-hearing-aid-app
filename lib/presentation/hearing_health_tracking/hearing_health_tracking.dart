import 'dart:convert';
import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // Add this import for kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sizer/sizer.dart';
import 'package:universal_html/html.dart' as html;

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import '../../widgets/custom_tab_bar.dart';
import './widgets/health_chart_widget.dart';
import './widgets/metrics_card_widget.dart';
import './widgets/progress_tracking_widget.dart';
import './widgets/test_history_widget.dart';
import 'widgets/health_chart_widget.dart';
import 'widgets/metrics_card_widget.dart';
import 'widgets/progress_tracking_widget.dart';
import 'widgets/test_history_widget.dart';

/// Hearing Health Tracking screen for monitoring hearing performance and usage patterns
class HearingHealthTracking extends StatefulWidget {
  const HearingHealthTracking({super.key});

  @override
  State<HearingHealthTracking> createState() => _HearingHealthTrackingState();
}

class _HearingHealthTrackingState extends State<HearingHealthTracking>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  String _selectedTimeRange = 'Daily';

  // Mock data for hearing health metrics
  final Map<String, dynamic> _metricsData = {
    "dailyUsage": 8,
    "weeklyEnvironments": 5,
    "testScore": 85,
  };

  // Mock data for charts
  final Map<String, List<Map<String, dynamic>>> _chartData = {
    'Daily': [
      {"label": "Mon", "value": 7.5},
      {"label": "Tue", "value": 8.2},
      {"label": "Wed", "value": 6.8},
      {"label": "Thu", "value": 9.1},
      {"label": "Fri", "value": 8.5},
      {"label": "Sat", "value": 7.2},
      {"label": "Sun", "value": 6.5},
    ],
    'Weekly': [
      {"label": "Week 1", "value": 78},
      {"label": "Week 2", "value": 82},
      {"label": "Week 3", "value": 85},
      {"label": "Week 4", "value": 88},
    ],
    'Monthly': [
      {"label": "Jan", "value": 75},
      {"label": "Feb", "value": 78},
      {"label": "Mar", "value": 82},
      {"label": "Apr", "value": 85},
      {"label": "May", "value": 87},
      {"label": "Jun", "value": 89},
    ],
  };

  // Mock test history data
  final List<Map<String, dynamic>> _testHistory = [
    {
      "id": 1,
      "date": "December 5, 2024",
      "type": "Comprehensive Hearing Test",
      "score": 88,
      "notes":
          "Significant improvement in high-frequency detection. Continue current settings.",
    },
    {
      "id": 2,
      "date": "November 20, 2024",
      "type": "Quick Assessment",
      "score": 82,
      "notes": "Good progress with speech clarity in noisy environments.",
    },
    {
      "id": 3,
      "date": "November 5, 2024",
      "type": "Baseline Test",
      "score": 75,
      "notes": "Initial assessment after hearing aid adjustment.",
    },
    {
      "id": 4,
      "date": "October 18, 2024",
      "type": "Follow-up Test",
      "score": 70,
      "notes":
          "Mild improvement noted. Recommended environment preset adjustments.",
    },
  ];

  // Mock progress data
  final Map<String, dynamic> _progressData = {
    "currentProgress": 85,
    "targetProgress": 100,
    "progressMessage":
        "Excellent progress! You're 85% towards your hearing health goals.",
    "milestones": [
      {
        "title": "First Week Complete",
        "description": "Used hearing aid for 7 consecutive days",
        "completed": true,
      },
      {
        "title": "Environment Master",
        "description": "Successfully adapted to 5 different environments",
        "completed": true,
      },
      {
        "title": "Test Improvement",
        "description": "Achieve 90% or higher on hearing test",
        "completed": false,
      },
      {
        "title": "Consistency Champion",
        "description": "30 days of regular hearing aid usage",
        "completed": false,
      },
    ],
    "achievements": [
      {
        "title": "Early Adopter",
        "icon": "star",
      },
      {
        "title": "Progress Maker",
        "icon": "trending_up",
      },
      {
        "title": "Consistent User",
        "icon": "schedule",
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() {
        switch (_tabController.index) {
          case 0:
            _selectedTimeRange = 'Daily';
            break;
          case 1:
            _selectedTimeRange = 'Weekly';
            break;
          case 2:
            _selectedTimeRange = 'Monthly';
            break;
        }
      });
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });

    Fluttertoast.showToast(
      msg: "Health data updated successfully",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _onTestTap(Map<String, dynamic> test) {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTestDetailModal(test),
    );
  }

  void _onShareTest(Map<String, dynamic> test) async {
    HapticFeedback.lightImpact();

    try {
      final testReport = _generateTestReport(test);
      await _downloadFile(testReport, 'hearing_test_${test["id"]}.txt');

      Fluttertoast.showToast(
        msg: "Test report downloaded successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to share test report",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  String _generateTestReport(Map<String, dynamic> test) {
    return '''
HEARING TEST REPORT
==================

Date: ${test["date"]}
Test Type: ${test["type"]}
Score: ${test["score"]}%

Notes:
${test["notes"]}

Generated on: ${DateTime.now().toString()}
HearClear DSP - Hearing Health Tracking
    ''';
  }

  Future<void> _downloadFile(String content, String filename) async {
    try {
      if (kIsWeb) {
        final bytes = utf8.encode(content);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", filename)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$filename');
        await file.writeAsString(content);
      }
    } catch (e) {
      throw Exception('Failed to download file');
    }
  }

  void _exportHealthReport() async {
    HapticFeedback.lightImpact();

    try {
      setState(() {
        _isLoading = true;
      });

      final healthReport = _generateHealthReport();
      await _downloadFile(healthReport, 'hearing_health_report.txt');

      Fluttertoast.showToast(
        msg: "Health report exported successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to export health report",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _generateHealthReport() {
    return '''
COMPREHENSIVE HEARING HEALTH REPORT
===================================

Report Generated: ${DateTime.now().toString()}

CURRENT METRICS
--------------
Daily Usage: ${_metricsData["dailyUsage"]} hours
Weekly Environments: ${_metricsData["weeklyEnvironments"]} types
Latest Test Score: ${_metricsData["testScore"]}%

PROGRESS OVERVIEW
----------------
Current Progress: ${_progressData["currentProgress"]}%
Target Progress: ${_progressData["targetProgress"]}%
Status: ${_progressData["progressMessage"]}

TEST HISTORY
-----------
${_testHistory.map((test) => '''
Date: ${test["date"]}
Type: ${test["type"]}
Score: ${test["score"]}%
Notes: ${test["notes"]}
''').join('\n')}

MILESTONES
----------
${(_progressData["milestones"] as List).map((milestone) => '''
${milestone["completed"] ? "✓" : "○"} ${milestone["title"]}
   ${milestone["description"]}
''').join('\n')}

Generated by HearClear DSP - Hearing Health Tracking
For medical appointments and healthcare provider consultation
    ''';
  }

  void _startNewHearingTest() {
    HapticFeedback.lightImpact();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Hearing Test'),
        content: const Text(
          'This will start a comprehensive hearing test that takes approximately 10-15 minutes. '
          'Make sure you are in a quiet environment with your hearing aids properly fitted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Fluttertoast.showToast(
                msg: "Hearing test feature coming soon",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
            child: const Text('Start Test'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Hearing Health',
        actions: [
          IconButton(
            onPressed: _exportHealthReport,
            icon: CustomIconWidget(
              iconName: 'file_download',
              color: colorScheme.onSurface,
              size: 24,
            ),
            tooltip: 'Export Health Report',
          ),
          IconButton(
            onPressed: _startNewHearingTest,
            icon: CustomIconWidget(
              iconName: 'add_circle_outline',
              color: colorScheme.primary,
              size: 24,
            ),
            tooltip: 'Start New Test',
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: colorScheme.primary,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Loading health data...',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _refreshData,
              color: colorScheme.primary,
              child: Column(
                children: [
                  CustomTabBar(
                    controller: _tabController,
                    tabs: const [
                      CustomTab(text: 'Daily'),
                      CustomTab(text: 'Weekly'),
                      CustomTab(text: 'Monthly'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildDailyView(),
                        _buildWeeklyView(),
                        _buildMonthlyView(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: const CustomBottomBar(
        currentIndex: 1,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _startNewHearingTest,
        tooltip: 'Start New Hearing Test',
        child: CustomIconWidget(
          iconName: 'hearing',
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildDailyView() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          MetricsCardWidget(metricsData: _metricsData),
          HealthChartWidget(
            chartData: _chartData['Daily'] ?? [],
            chartType: 'Usage Trends',
            timeRange: 'Daily',
          ),
          TestHistoryWidget(
            testHistory: _testHistory.take(3).toList(),
            onTestTap: _onTestTap,
            onShareTest: _onShareTest,
          ),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }

  Widget _buildWeeklyView() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          MetricsCardWidget(metricsData: _metricsData),
          HealthChartWidget(
            chartData: _chartData['Weekly'] ?? [],
            chartType: 'Test Scores',
            timeRange: 'Weekly',
          ),
          ProgressTrackingWidget(progressData: _progressData),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }

  Widget _buildMonthlyView() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          MetricsCardWidget(metricsData: _metricsData),
          HealthChartWidget(
            chartData: _chartData['Monthly'] ?? [],
            chartType: 'Test Scores',
            timeRange: 'Monthly',
          ),
          TestHistoryWidget(
            testHistory: _testHistory,
            onTestTap: _onTestTap,
            onShareTest: _onShareTest,
          ),
          ProgressTrackingWidget(progressData: _progressData),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }

  Widget _buildTestDetailModal(Map<String, dynamic> test) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Test Details',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Date', test["date"] ?? 'Unknown'),
                  SizedBox(height: 2.h),
                  _buildDetailRow('Test Type', test["type"] ?? 'Unknown'),
                  SizedBox(height: 2.h),
                  _buildDetailRow('Score', '${test["score"] ?? 0}%'),
                  SizedBox(height: 2.h),
                  Text(
                    'Notes',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    test["notes"] ?? 'No notes available',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _onShareTest(test);
                      },
                      icon: CustomIconWidget(
                        iconName: 'share',
                        color: Colors.white,
                        size: 20,
                      ),
                      label: const Text('Share Test Report'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 25.w,
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}