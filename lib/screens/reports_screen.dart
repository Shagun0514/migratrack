import 'dart:convert';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:migraineflutter/models/migraine_attack.dart';
import 'package:migraineflutter/screens/add_attack_screen.dart';
import 'package:migraineflutter/services/api_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ApiService _apiService = ApiService();

  List<MigraineAttack> _thisMonthData = [];
  List<MigraineAttack> _lastMonthData = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAttacks();
  }

  Future<void> _loadAttacks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getAttacks();
      if (response['success'] == true && response['attacks'] != null) {
        final List<dynamic> attacksJson = response['attacks'];

        final List<MigraineAttack> allAttacks = attacksJson.map((json) {
          return MigraineAttack(
            date: DateTime.parse(json['date']),
            symptoms: Map<String, int>.from(json['symptoms'] ?? {}),
          );
        }).toList();

        final now = DateTime.now();
        final thisMonthStart = DateTime(now.year, now.month, 1);
        final lastMonthStart = DateTime(now.year, now.month - 1, 1);
        final lastMonthEnd = DateTime(now.year, now.month, 0, 23, 59, 59);

        setState(() {
          _thisMonthData = allAttacks.where((attack) {
            return attack.date.isAfter(
                    thisMonthStart.subtract(const Duration(days: 1))) &&
                attack.date.isBefore(now.add(const Duration(days: 1)));
          }).toList();

          _lastMonthData = allAttacks.where((attack) {
            return attack.date.isAfter(
                    lastMonthStart.subtract(const Duration(days: 1))) &&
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
        _errorMessage = 'Error loading attacks: $e';
        _isLoading = false;
      });
    }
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
    return count == 0 ? 0.0 : totalSeverity / count;
  }

  Future<void> _exportToCSV() async {
    if (_thisMonthData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No attacks to export this month')),
      );
      return;
    }

    try {
      List<List<dynamic>> rows = [
        ['Date', 'Day', 'Week', 'Nausea Severity', 'Symptoms']
      ];

      for (var attack in _thisMonthData) {
        final date = attack.date;
        final week = ((date.day - 1) ~/ 7) + 1;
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

      if (kIsWeb) {
        // Copy to clipboard as simple web fallback
        await Clipboard.setData(ClipboardData(text: csv));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CSV copied to clipboard (Web).'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final path =
            '${directory.path}/migraine_report_${DateTime.now().millisecondsSinceEpoch}.csv';
        final file = File(path);
        await file.writeAsString(csv);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ CSV saved at $path'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Export failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  BarChartData _buildWeeklyChartData(ThemeData theme) {
    List<int> weeklyTotals = [0, 0, 0, 0];
    for (var attack in _thisMonthData) {
      int week = ((attack.date.day - 1) ~/ 7);
      if (week >= 0 && week < 4) weeklyTotals[week]++;
    }

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              String text = '';
              switch (value.toInt()) {
                case 0:
                  text = 'Week 1';
                  break;
                case 1:
                  text = 'Week 2';
                  break;
                case 2:
                  text = 'Week 3';
                  break;
                case 3:
                  text = 'Week 4';
                  break;
              }
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(text,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              );
            },
          ),
        ),
      ),
      barGroups: List.generate(4, (index) {
        return BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: weeklyTotals[index].toDouble(),
              color: theme.colorScheme.primary,
              width: 20,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInsightRow({
    required IconData icon,
    required String title,
    required String data,
    required num change,
    bool isLowerGood = true,
  }) {
    final theme = Theme.of(context);
    String changeText;
    Color changeColor;

    if (change > 0) {
      changeText = '(+${change.toStringAsFixed(0)} vs. last month)';
      changeColor = isLowerGood ? Colors.red[400]! : Colors.green[400]!;
    } else if (change < 0) {
      changeText = '(${change.toStringAsFixed(0)} vs. last month)';
      changeColor = isLowerGood ? Colors.green[400]! : Colors.red[400]!;
    } else {
      changeText = '(No change vs. last month)';
      changeColor = Colors.grey[600]!;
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
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(changeText,
                    style: TextStyle(color: changeColor, fontSize: 14)),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final attacksThisMonth = _thisMonthData.length;
    final attacksLastMonth = _lastMonthData.length;
    final nauseaThisMonth = _calculateAvgSymptom(_thisMonthData, 'Nausea');
    final nauseaLastMonth = _calculateAvgSymptom(_lastMonthData, 'Nausea');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportToCSV,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAttacks,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AddAttackScreen(
                      dailyLogs: const {},
                      savedAttacks: const {},
                      onSaveAttack: (DateTimeRange p1) {},
                    )),
          );
          if (result == true) _loadAttacks();
        },
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 60, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text(_errorMessage!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge),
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('This Month\'s Migraine Frequency',
                          style: theme.textTheme.titleLarge),
                      const SizedBox(height: 20),
                      _thisMonthData.isEmpty
                          ? Card(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    Icon(Icons.calendar_today,
                                        size: 50, color: Colors.grey[600]),
                                    const SizedBox(height: 16),
                                    Text('No attacks logged this month',
                                        style: theme.textTheme.titleMedium,
                                        textAlign: TextAlign.center),
                                    const SizedBox(height: 8),
                                    Text(
                                        'Tap the + button below to log your first attack',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(color: Colors.grey[500]),
                                        textAlign: TextAlign.center),
                                  ],
                                ),
                              ),
                            )
                          : SizedBox(
                              height: 250,
                              child: BarChart(_buildWeeklyChartData(theme))),
                      const SizedBox(height: 30),
                      Text('Your Monthly Insights',
                          style: theme.textTheme.titleLarge),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildInsightRow(
                                icon: Icons.monitor_heart,
                                title: 'Total Attacks',
                                data: attacksThisMonth.toString(),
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
    );
  }
}

class ListToCsvConverter {
  const ListToCsvConverter();

  String convert(List<List> rows) {
    final buffer = StringBuffer();
    for (final row in rows) {
      final converted = row.map((cell) {
        final field = cell?.toString() ?? '';
        // Escape double quotes by doubling them, wrap in quotes if needed
        if (field.contains('"')) {
          final escaped = field.replaceAll('"', '""');
          return '"$escaped"';
        } else if (field.contains(',') ||
            field.contains('\n') ||
            field.contains('\r')) {
          return '"$field"';
        } else {
          return field;
        }
      }).join(',');
      buffer.writeln(converted);
    }
    return buffer.toString();
  }
}
