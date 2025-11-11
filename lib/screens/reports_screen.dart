import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:migraineflutter/models/migraine_attack.dart';
import 'package:migraineflutter/screens/add_attack_screen.dart';
import 'package:migraineflutter/services/api_service.dart';
 // Add this import
import 'dart:io';
import 'dart:html' as html;
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';

import 'dart:math';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // --- Services ---
  final ApiService _apiService = ApiService();
  
  // --- State Variables ---
  List<MigraineAttack> _thisMonthData = [];
  List<MigraineAttack> _lastMonthData = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAttacks();
  }

  // ===== NEW: FETCH ATTACKS FROM BACKEND =====
  Future<void> _loadAttacks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getAttacks();

      if (response['success'] == true && response['attacks'] != null) {
        final List<dynamic> attacksJson = response['attacks'];
        
        // Convert JSON to MigraineAttack objects
       final List<MigraineAttack> allAttacks = attacksJson.map((json) {
  return MigraineAttack(
    date: DateTime.parse(json['date']),
    symptoms: Map<String, int>.from(json['symptoms'] ?? {}),
  );
}).toList().cast<MigraineAttack>();


        // Filter attacks by month
        final now = DateTime.now();
        final thisMonthStart = DateTime(now.year, now.month, 1);
        final lastMonthStart = DateTime(now.year, now.month - 1, 1);
        final lastMonthEnd = DateTime(now.year, now.month, 0, 23, 59, 59);

        setState(() {
          _thisMonthData = allAttacks.where((attack) {
            return attack.date.isAfter(thisMonthStart.subtract(const Duration(days: 1))) &&
                   attack.date.isBefore(now.add(const Duration(days: 1)));
          }).toList();

          _lastMonthData = allAttacks.where((attack) {
            return attack.date.isAfter(lastMonthStart.subtract(const Duration(days: 1))) &&
                   attack.date.isBefore(lastMonthEnd.add(const Duration(days: 1)));
          }).toList();

          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load attacks';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading attacks: ${e.toString()}';
        _isLoading = false;
      });
    }
  }
 Future<void> _exportToCSV() async {
  if (_thisMonthData.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No attacks to export this month')),
    );
    return;
  }

  try {
    // Create CSV data
    List<List<dynamic>> rows = [
      ['Date', 'Day', 'Week', 'Nausea Severity', 'Symptoms']
    ];

    for (var attack in _thisMonthData) {
      final date = attack.date;
      final week = (date.day / 7).ceil();
      final nausea = attack.getSymptomSeverity('Nausea');
      final allSymptoms = attack.symptoms.entries
          .where((e) => e.value > 0)
          .map((e) => '${e.key}(${e.value})')
          .join(', ');

      rows.add([
        '${date.day}/${date.month}/${date.year}',
        date.day,
        'Week $week',
        nausea,
        allSymptoms.isEmpty ? 'None' : allSymptoms,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    // For web: trigger browser download
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'migraine_report_${DateTime.now().millisecondsSinceEpoch}.csv')
      ..click();
    html.Url.revokeObjectUrl(url);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Report downloaded to your Downloads folder!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 4),
      ),
    );
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Export failed: ${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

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
  actions: [
    IconButton(
      icon: const Icon(Icons.download),
      onPressed: _exportToCSV,
      tooltip: 'Export to CSV',
    ),
    IconButton(
      icon: const Icon(Icons.refresh),
      onPressed: _loadAttacks,
      tooltip: 'Refresh',
    ),
  ],
),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadAttacks,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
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
                      
                      // Show message if no data
                      _thisMonthData.isEmpty
                          ? Card(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 50,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No attacks logged this month',
                                      style: theme.textTheme.titleMedium,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tap the + button below to log your first attack',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey[500],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : SizedBox(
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddAttackScreen(),
            ),
          );
          
          // If an attack was added, refresh the data
          if (result == true) {
            _loadAttacks();
          }
        },
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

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

  BarChartData _buildWeeklyChartData(ThemeData theme) {
    List<int> weeklyTotals = [0, 0, 0, 0];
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
