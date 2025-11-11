import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class AddAttackScreen extends StatefulWidget {
  const AddAttackScreen({super.key});

  @override
  State<AddAttackScreen> createState() => _AddAttackScreenState();
}

class _AddAttackScreenState extends State<AddAttackScreen> {
  // --- State Variables ---
  final List<DateTimeRange> _savedAttacks = [];
  DateTime _focusedDay = DateTime.now();
  DateTime? _startDate;
  DateTime? _endDate;
  RangeSelectionMode _rangeSelectionMode = RangeSelectionMode.toggledOn;
  
  final Map<String, int> _selectedSymptoms = {};
  final List<String> _symptoms = [
    'Nausea', 'Lightheadedness', 'Blurred Vision', 'Eye Pain', 'Neck Pain', 
    'Photophobia', 'Phonophobia', 'Aura', 'Vomiting', 'Dizziness', 'Fatigue'
  ];

  // --- Calendar Functions ---
  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (_startDate == null) {
      setState(() {
        _startDate = selectedDay;
        _endDate = selectedDay;
        _focusedDay = focusedDay;
      });
    } else if (_startDate != null && _endDate == _startDate) {
      if (selectedDay.isAfter(_startDate!)) {
        setState(() {
          _endDate = selectedDay;
          _focusedDay = focusedDay;
        });
      } else {
        setState(() {
          _startDate = selectedDay;
          _endDate = selectedDay;
          _focusedDay = focusedDay;
        });
      }
    } else {
      setState(() {
        _startDate = selectedDay;
        _endDate = selectedDay;
        _focusedDay = focusedDay;
      });
    }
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
                icon: Icon(Icons.sentiment_satisfied, color: Colors.green, size: 35),
                onPressed: () {
                  setState(() => _selectedSymptoms[symptom] = 0); // Low
                  Navigator.pop(context);
                },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_neutral, color: Colors.orange, size: 35),
                onPressed: () {
                  setState(() => _selectedSymptoms[symptom] = 1); // Medium
                  Navigator.pop(context);
                },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_very_dissatisfied, color: Colors.red, size: 35),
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
    setState(() {
      _savedAttacks.add(DateTimeRange(start: _startDate!, end: _endDate!));
      _startDate = null;
      _endDate = null;
      _selectedSymptoms.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Attack saved!'), backgroundColor: Colors.green),
    );
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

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
                          Text(
                            'Log Attack Dates',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onBackground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // --- NEW CALENDAR ---
                          Card(
                            clipBehavior: Clip.antiAlias,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey[200]!)
                            ),
                            child: TableCalendar(
                              firstDay: DateTime(2000, 1, 1),
                              lastDay: DateTime(3000, 12, 31),
                              focusedDay: _focusedDay,
                              selectedDayPredicate: (day) => isSameDay(_startDate, day),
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
                                headerTitleBuilder: (context, day) {
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        DateFormat.yMMMM().format(day),
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                      const Icon(Icons.arrow_drop_down),
                                    ],
                                  );
                                },
                                disabledBuilder: (context, day, focusedDay) {
                                  return Center(
                                    child: Text(
                                      day.day.toString(),
                                      style: TextStyle(color: Colors.grey[400]),
                                    ),
                                  );
                                },
                                markerBuilder: (context, day, events) {
                                  bool isSaved = _savedAttacks.any((range) =>
                                      (day.isAfter(range.start) || isSameDay(day, range.start)) &&
                                      (day.isBefore(range.end) || isSameDay(day, range.end)));
                                  
                                  if (isSaved) {
                                    return Center(
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          border: Border.all(color: theme.primaryColor, width: 2),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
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
                              final isSelected = _selectedSymptoms.containsKey(symptom);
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
                                selectedColor: theme.primaryColor.withOpacity(0.2),
                                checkmarkColor: theme.primaryColor,
                                labelStyle: TextStyle(
                                  color: isSelected ? theme.primaryColor : Colors.grey[700],
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: isSelected ? theme.primaryColor : Colors.grey[300]!,
                                  ),
                                ),
                                backgroundColor: Colors.white,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 40),

                          // --- Save Button ---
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

  // --- Helper Widget for the Fixed Header (FIXED) ---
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
              padding: const EdgeInsets.only(left: 16.0, right: 24.0), // Adjusted padding
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      // --- THIS IS THE FIX ---
                      // 1. Wrap the Text in an Expanded
                      const Expanded(
                        child: Text(
                          'Having a Migraine Attack?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // 2. Add your new image
                      Image.asset(
                        'assets/images/doctor_clipboard_icon.png',
                        height: 60,
                      )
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
}