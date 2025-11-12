import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:migraineflutter/models/migraine_attack.dart';
import 'dart:math'; // For min()

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // --- MOCK DATA ---
  final List<MigraineAttack> _thisMonthData = [
    MigraineAttack(date: DateTime(2025, 10, 3), symptoms: {'Nausea': 2, 'Eye Pain': 1}),
    MigraineAttack(date: DateTime(2025, 10, 5), symptoms: {'Nausea': 1}),
    MigraineAttack(date: DateTime(2025, 10, 12), symptoms: {'Nausea': 0, 'Photophobia': 2}),
    MigraineAttack(date: DateTime(2025, 10, 22), symptoms: {'Nausea': 1, 'Neck Pain': 1}),
    MigraineAttack(date: DateTime(2025, 10, 28), symptoms: {'Nausea': 2, 'Vomiting': 1}),
  ];

  final List<MigraineAttack> _lastMonthData = [
    MigraineAttack(date: DateTime(2025, 9, 1), symptoms: {'Nausea': 2}),
    MigraineAttack(date: DateTime(2025, 9, 2), symptoms: {'Nausea': 1}),
    MigraineAttack(date: DateTime(2025, 9, 10), symptoms: {'Nausea': 3, 'Eye Pain': 2}),
    MigraineAttack(date: DateTime(2025, 9, 15), symptoms: {'Nausea': 1}),
    MigraineAttack(date: DateTime(2025, 9, 20), symptoms: {'Nausea': 2}),
    MigraineAttack(date: DateTime(2025, 9, 25), symptoms: {'Nausea': 3}),
  ];
  // --- END MOCK DATA ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    // --- All your existing logic is kept ---
    final int attacksThisMonth = _thisMonthData.length;
    final int attacksLastMonth = _lastMonthData.length;
    final double nauseaThisMonth = _calculateAvgSymptom(_thisMonthData, 'Nausea');
    final double nauseaLastMonth = _calculateAvgSymptom(_lastMonthData, 'Nausea');

    return Scaffold(
      body: Stack(
        children: [
          // --- 1. Background Gradient ---
          Image.asset(
            'assets/images/light_blue_gradient_bg.png',
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),

          // --- 2. Main UI (Header + Scrollable Body) ---
          Column(
            children: [
              // --- Part 1: The Fixed Header ---
              _buildHeader(context, theme, size),

              // --- Part 2: The Scrollable Body ---
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // --- 1. The Bar Chart ---
                          Text(
                            "This Month's Migraine Frequency",
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 250,
                            child: BarChart(
                              _buildWeeklyChartData(theme),
                            ),
                          ),
                          
                          const SizedBox(height: 30),

                          // --- 2. The Analysis/Insights ---
                          Text(
                            'Your Monthly Insights',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  _buildInsightRow(
                                    icon: Icons.monitor_heart,
                                    title: 'Total Attacks',
                                    data: '$attacksThisMonth',
                                    change: attacksThisMonth - attacksLastMonth,
                                    isLowerGood: true,
                                  ),
                                  const Divider(),
                                  _buildInsightRow(
                                    icon: Icons.sick_outlined,
                                    title: 'Avg. Nausea Severity',
                                    data: nauseaThisMonth.toStringAsFixed(1),
                                    change: nauseaThisMonth - nauseaLastMonth,
                                    isLowerGood: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Helper Widget for the Fixed Header (FIXED) ---
  Widget _buildHeader(BuildContext context, ThemeData theme, Size size) {
    const double headerHeight = 150.0; // Shorter header
    return SizedBox(
      height: headerHeight,
      width: size.width,
      child: Stack(
        children: [
          Image.asset(
            'assets/images/blue_header_curve.png',
            height: headerHeight,
            width: size.width,
            fit: BoxFit.cover,
          ),
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      // --- THIS IS THE FIX ---
                      // 1. Add a BackButton
                      BackButton(color: Colors.white), 
                      SizedBox(width: 10), // Add spacing
                      // 2. Align text to the left
                      Text( 
                        'My Reports',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // --- END OF FIX ---
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- All your logic helper functions are kept (unchanged) ---

  double _calculateAvgSymptom(List<MigraineAttack> data, String symptom) {
    if (data.isEmpty) return 0.0;
    double totalSeverity = 0;
    int count = 0;
    for (var attack in data) {
      int severity = attack.getSymptomSeverity(symptom);
      if (severity > 0) {
        totalSeverity += severity;
        count++;
      }
    }
    return (count == 0) ? 0.0 : totalSeverity / count;
  }

  Widget _buildInsightRow({
    required IconData icon,
    required String title,
    required String data,
    required num change,
    bool isLowerGood = true,
  }) {
    final theme = Theme.of(context);
    String changeText = '';
    Color changeColor = Colors.grey[600]!;

    if (change != 0) {
      final String prefix = change > 0 ? '+' : '';
      changeText = '($prefix${change.toStringAsFixed(0)} vs. last month)';
      
      if ((change > 0 && isLowerGood) || (change < 0 && !isLowerGood)) {
        changeColor = Colors.red[400]!;
      } else {
        changeColor = Colors.green[400]!;
      }
    } else {
      changeText = '(No change vs. last month)';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface
                )),
                const SizedBox(height: 4),
                Text(changeText, style: TextStyle(color: changeColor, fontSize: 14)),
              ],
            ),
          ),
          Text(
            data,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  BarChartData _buildWeeklyChartData(ThemeData theme) {
    List<int> weeklyTotals = [0, 0, 0, 0];
    for (var attack in _thisMonthData) {
      if (attack.date.day <= 7) {
        weeklyTotals[0]++;
      } else if (attack.date.day <= 14) weeklyTotals[1]++;
      else if (attack.date.day <= 21) weeklyTotals[2]++;
      else weeklyTotals[3]++;
    }

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              String text = '';
              switch (value.toInt()) {
                case 0: text = 'Week 1'; break;
                case 1: text = 'Week 2'; break;
                case 2: text = 'Week 3'; break;
                case 3: text = 'Week 4'; break;
              }
              return Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Text(text, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              );
            },
          ),
        ),
      ),
      barGroups: [
        _createBarData(0, weeklyTotals[0].toDouble(), theme.colorScheme.primary),
        _createBarData(1, weeklyTotals[1].toDouble(), theme.colorScheme.primary),
        _createBarData(2, weeklyTotals[2].toDouble(), theme.colorScheme.primary),
        _createBarData(3, weeklyTotals[3].toDouble(), theme.colorScheme.primary),
      ],
    );
  }

  BarChartGroupData _createBarData(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 20,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }
}