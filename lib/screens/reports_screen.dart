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
  // In a real app, this data would come from a database.
  // We simulate data for "This Month" (October) and "Last Month" (September)
  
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

    // Calculate insights
    final int attacksThisMonth = _thisMonthData.length;
    final int attacksLastMonth = _lastMonthData.length;
    final double nauseaThisMonth = _calculateAvgSymptom(_thisMonthData, 'Nausea');
    final double nauseaLastMonth = _calculateAvgSymptom(_lastMonthData, 'Nausea');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reports'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- 1. The Bar Chart ---
            Text(
              'This Month\'s Migraine Frequency',
              style: theme.textTheme.titleLarge,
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
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Card(
              color: theme.cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInsightRow(
                      icon: Icons.monitor_heart,
                      title: 'Total Attacks',
                      data: '$attacksThisMonth',
                      change: attacksThisMonth - attacksLastMonth,
                      unit: 'attacks',
                      isLowerGood: true,
                    ),
                    const Divider(color: Colors.white24),
                    _buildInsightRow(
                      icon: Icons.sick_outlined,
                      title: 'Avg. Nausea Severity',
                      data: nauseaThisMonth.toStringAsFixed(1),
                      change: nauseaThisMonth - nauseaLastMonth,
                      unit: 'level',
                      isLowerGood: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper function to calculate average symptom ---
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

  // --- Helper function to build the Insight rows ---
  Widget _buildInsightRow({
    required IconData icon,
    required String title,
    required String data,
    required num change,
    required String unit,
    bool isLowerGood = true,
  }) {
    final theme = Theme.of(context);
    String changeText = '';
    Color changeColor = Colors.grey[400]!;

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
          Icon(icon, color: theme.colorScheme.secondary, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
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

  // --- Helper function to create the Bar Chart ---
  BarChartData _buildWeeklyChartData(ThemeData theme) {
    // 1. Group attacks by week
    List<int> weeklyTotals = [0, 0, 0, 0]; // Week 1, 2, 3, 4
    for (var attack in _thisMonthData) {
      if (attack.date.day <= 7) weeklyTotals[0]++;
      else if (attack.date.day <= 14) weeklyTotals[1]++;
      else if (attack.date.day <= 21) weeklyTotals[2]++;
      else weeklyTotals[3]++;
    }

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      gridData: FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
                child: Text(text, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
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