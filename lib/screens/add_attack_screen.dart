import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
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
  // --- State Variables ---
  DateTime _focusedDay = DateTime.now();
  DateTime? _startDate;
  DateTime? _endDate;
  RangeSelectionMode _rangeSelectionMode = RangeSelectionMode.toggledOn;

  DailyLog? _selectedDayLog;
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

  // --- Calendar Functions ---
  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    // This logic allows selecting a single day or a range
    if (!isSameDay(_startDate, selectedDay)) {
      if (_startDate == null) {
        _startDate = selectedDay;
        _endDate = selectedDay;
      } else if (_startDate != null && _endDate == _startDate) {
        if (selectedDay.isAfter(_startDate!)) {
          _endDate = selectedDay;
        } else {
          _startDate = selectedDay;
        }
      } else {
        _startDate = selectedDay;
        _endDate = selectedDay;
      }
    }

    _focusedDay = focusedDay;

    // Check for today's log
    final dateKey =
        DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
    final todayKey =
        DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    if (isSameDay(dateKey, todayKey)) {
      _selectedDayLog = widget.dailyLogs[dateKey];
    } else {
      _selectedDayLog = null;
    }
    setState(() {});
  }

  // --- NEW: Function to show Month/Year Picker ---
  void _showMonthYearPicker(BuildContext context) {
    showDatePicker(
      context: context,
      initialDate: _focusedDay,
      firstDate: DateTime(2000), // Your range start
      lastDate: DateTime(3000), // Your range end
      initialDatePickerMode: DatePickerMode.year, // Start with year selection
    ).then((pickedDate) {
      // When a date is picked, move the calendar to that month
      if (pickedDate != null) {
        setState(() {
          _focusedDay = pickedDate;
        });
      }
    });
  }

  // --- Symptom Severity Pop-up Function ---
  void _showSeverityDialog(String symptom) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('How intense was your $symptom?'),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: Icon(Icons.sentiment_satisfied,
                    color: Colors.green, size: 35),
                onPressed: () {
                  setState(() => _selectedSymptoms[symptom] = 0); // Low
                  Navigator.pop(context);
                },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_neutral,
                    color: Colors.orange, size: 35),
                onPressed: () {
                  setState(() => _selectedSymptoms[symptom] = 1); // Medium
                  Navigator.pop(context);
                },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_very_dissatisfied,
                    color: Colors.red, size: 35),
                onPressed: () {
                  setState(() => _selectedSymptoms[symptom] = 2); // High
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Save Attack Function ---
  void _saveAttack() {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a start and end date.')),
      );
      return;
    }
    widget.onSaveAttack(DateTimeRange(start: _startDate!, end: _endDate!));
    setState(() {
      _startDate = null;
      _endDate = null;
      _selectedSymptoms.clear();
      _selectedDayLog = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Attack saved!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            'assets/images/light_blue_gradient_bg.png',
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),
          Column(
            children: [
              _buildHeader(context, theme, size),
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
                          Text(
                            'Log Attack Dates',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onBackground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            clipBehavior: Clip.antiAlias,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey[200]!)),
                            child: TableCalendar(
                              firstDay: DateTime(2000, 1, 1),
                              lastDay: DateTime(3000, 12, 31),
                              focusedDay: _focusedDay,
                              selectedDayPredicate: (day) =>
                                  isSameDay(_startDate, day),
                              rangeStartDay: _startDate,
                              rangeEndDay: _endDate,
                              rangeSelectionMode: _rangeSelectionMode,
                              onDaySelected: _onDaySelected,
                              onRangeSelected: (start, end, focused) {
                                setState(() {
                                  _startDate = start;
                                  _endDate = end ?? start;
                                  _focusedDay = focused;
                                });
                              },
                              enabledDayPredicate: (day) {
                                return !day.isAfter(DateTime.now());
                              },
                              headerStyle: HeaderStyle(
                                titleCentered: true,
                                formatButtonVisible: false,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                ),
                                titleTextStyle: const TextStyle(fontSize: 0),
                              ),
                              calendarBuilders: CalendarBuilders(
                                // --- THIS IS THE FIX ---
                                headerTitleBuilder: (context, day) {
                                  return GestureDetector(
                                    onTap: () {
                                      _showMonthYearPicker(context);
                                    },
                                    child: Container(
                                      color: Colors.grey[
                                          100], // Makes the whole area tappable
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            DateFormat.yMMMM().format(day),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18),
                                          ),
                                          const Icon(Icons.arrow_drop_down),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                // --- END OF FIX ---

                                disabledBuilder: (context, day, focusedDay) {
                                  return Center(
                                    child: Text(
                                      day.day.toString(),
                                      style: TextStyle(color: Colors.grey[400]),
                                    ),
                                  );
                                },

                                defaultBuilder: (context, day, focusedDay) {
                                  final dateKey =
                                      DateTime(day.year, day.month, day.day);
                                  if (widget.savedAttacks
                                      .containsKey(dateKey)) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: theme.primaryColor,
                                            width: 2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                          child: Text(day.day.toString())),
                                    );
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Text(
                            'What were your symptoms?',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onBackground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: _symptoms.map((symptom) {
                              final isSelected =
                                  _selectedSymptoms.containsKey(symptom);
                              return FilterChip(
                                label: Text(symptom),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      _showSeverityDialog(symptom);
                                    } else {
                                      _selectedSymptoms.remove(symptom);
                                    }
                                  });
                                },
                                selectedColor:
                                    theme.primaryColor.withOpacity(0.2),
                                checkmarkColor: theme.primaryColor,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? theme.primaryColor
                                      : Colors.grey[700],
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: isSelected
                                        ? theme.primaryColor
                                        : Colors.grey[300]!,
                                  ),
                                ),
                                backgroundColor: Colors.white,
                              );
                            }).toList(),
                          ),
                          if (_selectedDayLog != null)
                            _buildDailyLogSummary(_selectedDayLog!, theme),
                          const SizedBox(height: 40),
                          ElevatedButton(
                            onPressed: _saveAttack,
                            child: const Text('Save Attack'),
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

  // --- Helper Widget for the Fixed Header ---
  Widget _buildHeader(BuildContext context, ThemeData theme, Size size) {
    const double headerHeight = 150.0;
    return Container(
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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 24.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Log a New Attack',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Image.asset(
                        'assets/images/doctor_clipboard_icon.png',
                        height: 60,
                      )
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

  // --- Helper Widget for Today's Log Summary ---
  Widget _buildDailyLogSummary(DailyLog log, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(top: 30.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Today's Log",
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onBackground,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildLogSummaryRow(theme, Icons.water_drop_outlined, 'Water Intake',
              '${log.waterIntake.toStringAsFixed(1)} L'),
          _buildLogSummaryRow(theme, Icons.bedtime_outlined, 'Sleep',
              '${log.sleepHours.toStringAsFixed(1)} hrs'),
          _buildLogSummaryRow(theme, Icons.coffee_outlined, 'Caffeine',
              log.hadCaffeine ? 'Yes' : 'No'),
          _buildLogSummaryRow(theme, Icons.liquor_outlined, 'Alcohol',
              log.hadAlcohol ? 'Yes' : 'No'),
          _buildLogSummaryRow(theme, Icons.directions_walk_outlined, 'Exercise',
              log.didExercise ? 'Yes' : 'No'),
        ],
      ),
    );
  }

  // --- Helper for formatting a single log row ---
  Widget _buildLogSummaryRow(
      ThemeData theme, IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, color: theme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Text('$title:', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }

  // --- Helper to check if two dates are the same day ---
  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return false;
    }
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
