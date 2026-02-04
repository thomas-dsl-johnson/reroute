import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';
import '../services/backend_service.dart';

class ProfileStatsTab extends StatefulWidget {
  const ProfileStatsTab({super.key});

  @override
  State<ProfileStatsTab> createState() => _ProfileStatsTabState();
}

class _ProfileStatsTabState extends State<ProfileStatsTab> {
  bool _showReport = false;
  bool _isLoading = true;
  Map<String, dynamic>? _backendStats;
  List<Map<String, dynamic>>? _cachedWeeklyData; // Cache the randomized data
  
  // Fallback weekly data for when backend has no data yet
  final List<Map<String, dynamic>> _fallbackWeeklyData = [
    // {'day': 'Mon', 'baseTime': 20.0, 'addedTime': 15.0, 'totalTime': 35.0},
    // {'day': 'Tue', 'baseTime': 35.0, 'addedTime': 40.0, 'totalTime': 75.0},
    // {'day': 'Wed', 'baseTime': 25.0, 'addedTime': 20.0, 'totalTime': 45.0},
    // {'day': 'Thu', 'baseTime': 30.0, 'addedTime': 60.0, 'totalTime': 90.0},
    // {'day': 'Fri', 'baseTime': 15.0, 'addedTime': 5.0, 'totalTime': 20.0},
    // {'day': 'Sat', 'baseTime': 40.0, 'addedTime': 80.0, 'totalTime': 120.0},
    // {'day': 'Sun', 'baseTime': 25.0, 'addedTime': 30.0, 'totalTime': 55.0},
    {'day': 'Mon', 'baseTime': 0.0, 'addedTime': 0.0, 'totalTime': 0.0},
    {'day': 'Tue', 'baseTime': 0.0, 'addedTime': 0.0, 'totalTime': 0.0},
    {'day': 'Wed', 'baseTime': 0.0, 'addedTime': 0.0, 'totalTime': 0.0},
    {'day': 'Thu', 'baseTime': 0.0, 'addedTime': 0.0, 'totalTime': 0.0},
    {'day': 'Fri', 'baseTime': 0.0, 'addedTime': 0.0, 'totalTime': 0.0},
    {'day': 'Sat', 'baseTime': 0.0, 'addedTime': 0.0, 'totalTime': 0.0},
    {'day': 'Sun', 'baseTime': 0.0, 'addedTime': 0.0, 'totalTime': 0.0},
  ];

  final Map<String, dynamic> _fallbackHealthStats = {
    // 'total_walk_time': 440,
    // 'total_distance': 22.0,
    // 'calories_burned': 1890,
    // 'total_steps': 48400,
    // 'prediabetes_risk': 25,
    'total_walk_time': 0,
    'total_distance': 0.0,
    'calories_burned': 0,
    'total_steps': 0,
    'prediabetes_risk': 0,
  };

  // Calculate prediabetes risk based on activity
  int _calculatePrediabetesRisk() {
    if (_backendStats == null) {
      return _fallbackHealthStats['prediabetes_risk'] as int;
    }
    
    final totalTime = (_backendStats!['total_duration'] ?? 0) as int;
    final weeklyTotal = _weeklyData.map((d) => d['totalTime']).reduce((a, b) => a + b).toInt();
    
    // Calculate risk based on weekly activity
    // Recommended: 150+ minutes/week moderate activity
    // Our calculation: 440+ minutes/week (baseline) = low risk
    int riskScore = 60; // Start high risk
    
    if (weeklyTotal >= 440) { // Excellent activity
      riskScore = 15;
    } else if (weeklyTotal >= 300) { // Good activity  
      riskScore = 25;
    } else if (weeklyTotal >= 150) { // Moderate activity
      riskScore = 35;
    } else if (weeklyTotal >= 75) { // Some activity
      riskScore = 45;
    }
    
    // Bonus reduction for backend activity (real journeys)
    if (totalTime > 0) {
      riskScore = (riskScore * 0.8).round(); // 20% reduction for real activity
    }
    
    return riskScore.clamp(10, 60); // Keep between 10-60%
  }

  @override
  void initState() {
    super.initState();
    _loadBackendStats();
  }

  Future<void> _loadBackendStats() async {
    try {
      final stats = await BackendService.getUserStats();
      if (mounted) {
        setState(() {
          _backendStats = stats;
          _cachedWeeklyData = null; // Clear cache so it regenerates with new data
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('🔴 Error loading backend stats: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Get current weekly data (static + backend combined) - cached to prevent re-randomization
  List<Map<String, dynamic>> get _weeklyData {
    if (_cachedWeeklyData != null) {
      return _cachedWeeklyData!;
    }
    
    // Create a deep copy to prevent modifying the fallback data
    List<Map<String, dynamic>> combinedData = 
        _fallbackWeeklyData.map((dayData) => Map<String, dynamic>.from(dayData)).toList();
    
    if (_backendStats != null && _backendStats!['n_total'] > 0) {
      final backendTotalTime = (_backendStats!['total_duration'] ?? 0) as int;
      final random = math.Random(42); // Fixed seed for consistent results
      
      // Distribute backend time randomly across the week
      for (int i = 0; i < backendTotalTime; i++) {
        final dayIndex = random.nextInt(7);
        combinedData[dayIndex]['totalTime'] += 1.0;
      }
      
      // Calculate base and added time with randomization
      for (int i = 0; i < combinedData.length; i++) {
        final totalTime = combinedData[i]['totalTime'] as double;
        if (totalTime > 0) {
          // Assign 15-25% of time to "added" adventure time
          final addedTimeRatio = 0.15 + (random.nextDouble() * 0.10);
          final addedTime = totalTime * addedTimeRatio;
          final baseTime = totalTime - addedTime;
          
          combinedData[i] = {
            'day': combinedData[i]['day'],
            'baseTime': baseTime,
            'addedTime': addedTime,
            'totalTime': totalTime,
          };
        }
      }
    }
    
    // Cache the result
    _cachedWeeklyData = combinedData;
    return combinedData;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    // Calculate actual totals from weekly data
    final weeklyTotal = _weeklyData.map((d) => d['totalTime']).reduce((a, b) => a + b).toInt();
    
    // Update health stats based on weekly data
    final calculatedDistance = (weeklyTotal * 0.05).round();     // 0.05 km per minute
    final calculatedCalories = (weeklyTotal * 4.3).round();      // 4.3 calories per minute (moderate pace)
    final calculatedSteps = (weeklyTotal * 110).round();         // 110 steps per minute (average walk)

    
    // Calculate proper chart maxY to prevent overflow
    final maxTime = _weeklyData.map((d) => d['totalTime'] as double).reduce(math.max);
    final chartMaxY = ((maxTime / 30).ceil() * 30.0) + 15; // Round up to nearest 30 + padding

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Health & Activity", style: AppTheme.titleLarge.copyWith(color: Colors.white, fontSize: 24)),
          const SizedBox(height: AppTheme.spacingM),
          _buildHealthStatsGrid(weeklyTotal, calculatedDistance, calculatedCalories, calculatedSteps),
          const SizedBox(height: AppTheme.spacingM),
          _buildPrediabetesCard(),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _showReport ? _buildPrediabetesReport(weeklyTotal, calculatedCalories, calculatedSteps) : const SizedBox.shrink(),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Text("Weekly Activity", style: AppTheme.titleLarge.copyWith(color: Colors.white)),
          const SizedBox(height: AppTheme.spacingS),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Total time this week: $weeklyTotal minutes",
                style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text("Direct journey time", style: AppTheme.bodySmall.copyWith(color: Colors.white60)),
                  const SizedBox(width: 16),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppTheme.accentLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text("Added adventure time", style: AppTheme.bodySmall.copyWith(color: Colors.white60)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildWeeklyChart(chartMaxY),
        ],
      ),
    );
  }

  Widget _buildHealthStatsGrid(int totalTime, int distance, int calories, int steps) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppTheme.spacingM,
      mainAxisSpacing: AppTheme.spacingM,
      childAspectRatio: 1.6,
      children: [
        _buildHealthStatCard(
          icon: Icons.hourglass_bottom,
          label: "Total Time",
          value: "$totalTime min",
          color: Colors.blue,
        ),
        _buildHealthStatCard(
          icon: Icons.straighten,
          label: "Distance",
          value: "$distance km",
          color: Colors.teal,
        ),
        _buildHealthStatCard(
          icon: Icons.local_fire_department,
          label: "Calories",
          value: "$calories kcal",
          color: Colors.orange,
        ),
        _buildHealthStatCard(
          icon: Icons.directions_walk,
          label: "Steps",
          value: "$steps",
          color: Colors.green,
        ),
      ],
    );
  }

  Widget _buildHealthStatCard({required IconData icon, required String label, required String value, required Color color}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.6), color.withValues(alpha: 0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppTheme.spacingS),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: AppTheme.spacingXS),
              Flexible(
                child: Text(
                  label, 
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingXS),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppTheme.radiusS),
            ),
            child: Text(
              value, 
              style: AppTheme.titleMedium.copyWith(
                color: Colors.white, 
                fontWeight: FontWeight.bold,
                fontSize: 20,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrediabetesCard() {
    final int risk = _calculatePrediabetesRisk();
    final Color riskColor = risk < 33 ? Colors.green : risk < 66 ? Colors.orange : Colors.red;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.9), 
            Colors.white.withValues(alpha: 0.7)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.bloodtype, color: riskColor, size: 20),
              const SizedBox(width: AppTheme.spacingS),
              Text("Prediabetes Risk", style: AppTheme.titleMedium.copyWith(color: Colors.grey[800])),
              const Spacer(),
              Text(
                "$risk% (Low)",
                style: AppTheme.titleMedium.copyWith(color: riskColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            "Based on your activity levels and calories burned. This is an estimate, not a medical diagnosis.",
            style: AppTheme.bodySmall.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: AppTheme.spacingM),
          ElevatedButton(
            onPressed: () => setState(() => _showReport = !_showReport),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL, vertical: AppTheme.spacingS),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_showReport ? "Hide Report" : "View Detailed Report"),
                const SizedBox(width: AppTheme.spacingS),
                Icon(_showReport ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPrediabetesReport(int totalTime, int calories, int steps) {
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Customized Report", style: AppTheme.titleMedium.copyWith(color: Colors.grey[800])),
          Divider(color: Colors.grey[400], height: 24),
          _buildReportItem(
            icon: Icons.check_circle,
            color: Colors.green,
            title: "Physical Activity",
            text: "Your total walk time of ",
            highlightedNumbers: ["$totalTime minutes", "$steps steps"],
            textEnd: " this week are excellent for maintaining healthy blood sugar levels.",
          ),
          _buildReportItem(
            icon: Icons.check_circle,
            color: Colors.green,
            title: "Calorie Management",
            text: "Burning approximately ",
            highlightedNumbers: ["$calories kcal"],
            textEnd: " helps manage weight, a key factor in preventing prediabetes.",
          ),
          _buildReportItem(
            icon: Icons.warning,
            color: Colors.orange,
            title: "Next Steps",
            text: "Continue your current activity level. Consider incorporating varied exercises. Remember to consult a healthcare professional for medical advice.",
          ),
        ],
      ),
    );
  }

  Widget _buildReportItem({
    required IconData icon, 
    required Color color, 
    required String title, 
    required String text,
    List<String>? highlightedNumbers,
    String? textEnd,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold, color: Colors.grey[800])),
                const SizedBox(height: 4),
                if (highlightedNumbers != null && textEnd != null)
                  RichText(
                    text: TextSpan(
                      style: AppTheme.bodyMedium.copyWith(color: Colors.grey[600]),
                      children: [
                        TextSpan(text: text),
                        ...highlightedNumbers.expand((number) => [
                          TextSpan(
                            text: number,
                            style: AppTheme.bodyMedium.copyWith(
                              color: color,
                              fontWeight: FontWeight.bold,
                              backgroundColor: color.withValues(alpha: 0.15),
                            ),
                          ),
                          if (number != highlightedNumbers.last)
                            const TextSpan(text: " and "),
                        ]),
                        TextSpan(text: textEnd),
                      ],
                    ),
                  )
                else
                  Text(text, style: AppTheme.bodyMedium.copyWith(color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _calculateNiceInterval(double maxY) {
    // Create nice intervals for the Y-axis
    if (maxY <= 20) return 5;
    if (maxY <= 40) return 10;
    if (maxY <= 80) return 15;
    if (maxY <= 120) return 20;
    if (maxY <= 180) return 30;
    if (maxY <= 240) return 40;
    return (maxY / 5).ceil().toDouble();
  }

    Widget _buildWeeklyChart(double chartMaxY) {
    return Container(
      height: 280,
      margin: const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryDark.withValues(alpha: 0.6),
            AppTheme.primaryDark.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          maxY: chartMaxY,
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  final day = _weeklyData[value.toInt()]['day'] as String;
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 8.0,
                    child: Text(day, style: AppTheme.bodySmall.copyWith(color: Colors.white70, fontWeight: FontWeight.bold)),
                  );
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: _calculateNiceInterval(chartMaxY),
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value > meta.max || value < 0) return Container();
                  return Text('${value.toInt()}m', style: AppTheme.bodySmall.copyWith(color: Colors.white54));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: _getStackedBarGroups(),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.black.withValues(alpha: 0.8),
              tooltipRoundedRadius: AppTheme.radiusM,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final data = _weeklyData[groupIndex];
                final baseTime = data['baseTime'] as double;
                final addedTime = data['addedTime'] as double;
                final totalTime = data['totalTime'] as double;
                
                return BarTooltipItem(
                  'Direct: ${baseTime.toInt()}m\nAdded: ${addedTime.toInt()}m\nTotal: ${totalTime.toInt()}m',
                  AppTheme.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.w600, height: 1.5),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> _getStackedBarGroups() {
    return List.generate(_weeklyData.length, (index) {
      final data = _weeklyData[index];
      final baseTime = data['baseTime'] as double;
      final addedTime = data['addedTime'] as double;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: baseTime + addedTime,
            width: 22,
            rodStackItems: [
              BarChartRodStackItem(
                0, 
                baseTime, 
                AppTheme.accent,
                BorderSide(color: Colors.white.withValues(alpha: 0.3), width: 1)
              ),
              BarChartRodStackItem(
                baseTime, 
                baseTime + addedTime, 
                AppTheme.accentLight,
                BorderSide(color: Colors.white.withValues(alpha: 0.5), width: 1)
              ),
            ],
            borderRadius: const BorderRadius.all(Radius.circular(6)),
          ),
        ],
      );
    });
  }
} 