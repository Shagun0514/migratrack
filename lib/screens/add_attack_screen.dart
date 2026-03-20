import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:migraineflutter/services/api_service.dart';
import 'package:migraineflutter/models/daily_log.dart';

class AddAttackScreen extends StatefulWidget {
  final Map<DateTime, DailyLog> dailyLogs;
  final Map<DateTime, DateTimeRange> savedAttacks;
  final Function(DateTimeRange) onSaveAttack;

  const AddAttackScreen({
    super.key,
    required this.dailyLogs,
    required this.savedAttacks,
    required this.onSaveAttack,
  });

  @override
  State<AddAttackScreen> createState() => _AddAttackScreenState();
}

class _AddAttackScreenState extends State<AddAttackScreen> {
  final ApiService _apiService = ApiService();
  final _scrollController = ScrollController();
  final _symptomsKey = GlobalKey();
  bool _isLoading = false;

  DateTime _focusedDay = DateTime.now();
  DateTime? _pendingDay;

  final Map<String, int> _selectedSymptoms = {};
  final List<String> _symptoms = [
    'Nausea',
    'Lightheadedness',
    'Blurred Vision',
    'Eye Pain',
    'Neck Pain',
    'Photophobia',
    'Phonophobia',
    'Aura',
    'Vomiting',
    'Dizziness',
    'Fatigue'
  ];

  int _duration = 0;
  int _intensity = 1;
  final TextEditingController _notesController = TextEditingController();

  List<DateTime> get _migraineDays => widget.savedAttacks.keys
      .map((d) => DateTime(d.year, d.month, d.day))
      .toList();

  void _scrollToSymptoms() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_symptomsKey.currentContext != null) {
        Scrollable.ensureVisible(
          _symptomsKey.currentContext!,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _promptForMigraine(DateTime selectedDay, DateTime focusedDay) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Log a Migraine?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _pendingDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _scrollToSymptoms();
            },
            child: const Text("Yes, log it"),
          ),
        ],
      ),
    );
  }

  void _showIntensityDialog(String symptom) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("How intense was your $symptom?"),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.sentiment_satisfied, color: Colors.green),
              onPressed: () {
                setState(() => _selectedSymptoms[symptom] = 0);
                Navigator.pop(context);
              },
            ),
            IconButton(
              icon: const Icon(Icons.sentiment_neutral, color: Colors.orange),
              onPressed: () {
                setState(() => _selectedSymptoms[symptom] = 1);
                Navigator.pop(context);
              },
            ),
            IconButton(
              icon: const Icon(Icons.sentiment_very_dissatisfied,
                  color: Colors.red),
              onPressed: () {
                setState(() => _selectedSymptoms[symptom] = 2);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAttack() async {
    if (_pendingDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a date.")),
      );
      return;
    }

    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one symptom.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _apiService.logAttack(
        date: _pendingDay!,
        symptoms: _selectedSymptoms,
        duration: _duration,
        intensity: _intensity,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "Error saving attack")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Log a New Attack"),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==========================
            // CALENDAR
            // ==========================
            Card(
              clipBehavior: Clip.antiAlias,
              child: TableCalendar(
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle:
                      const TextStyle(color: Color.fromARGB(255, 0, 0, 0), fontSize: 18),
                  leftChevronIcon:
                      const Icon(Icons.chevron_left, color: Color.fromARGB(255, 19, 6, 6)),
                  rightChevronIcon:
                      const Icon(Icons.chevron_right, color: Color.fromARGB(255, 13, 6, 6)),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(color: Colors.white70),
                  weekendStyle: TextStyle(color: Colors.white70),
                ),
                calendarStyle: CalendarStyle(
                  defaultTextStyle: const TextStyle(color: Colors.white),
                  weekendTextStyle: const TextStyle(color: Colors.white),
                  outsideTextStyle: const TextStyle(color: Colors.white30),
                  todayDecoration:
                      const BoxDecoration(color: Colors.transparent),
                  todayTextStyle: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                firstDay: DateTime(2012),
                lastDay: DateTime(2070),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_pendingDay, day),
                onDaySelected: (day, focused) {
                  _promptForMigraine(day, focused);
                },
                enabledDayPredicate: (d) => !d.isAfter(DateTime.now()),

                // FIXED calendarBuilders
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, _) {
                    if (_migraineDays.any((d) => isSameDay(d, day))) {
                      return Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: theme.colorScheme.primary, width: 2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            "${day.day}",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ==========================
            // SYMPTOMS
            // ==========================
            Text(
              'What were your symptoms?',
              key: _symptomsKey,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              children: _symptoms.map((s) {
                final selected = _selectedSymptoms.containsKey(s);
                return FilterChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (v) {
                    if (v) {
                      _showIntensityDialog(s);
                    } else {
                      setState(() => _selectedSymptoms.remove(s));
                    }
                  },
                  backgroundColor: Colors.grey[800],
                  selectedColor: theme.colorScheme.primary,
                  labelStyle: const TextStyle(color: Colors.white),
                  checkmarkColor: Colors.white,
                );
              }).toList(),
            ),

            const SizedBox(height: 40),

            // ==========================
            // SAVE BUTTON
            // ==========================
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: _saveAttack,
              child: const Text(
                'Save Attack',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
