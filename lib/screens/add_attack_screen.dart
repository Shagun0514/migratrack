import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class AddAttackScreen extends StatefulWidget {
  const AddAttackScreen({super.key});

  @override
  State<AddAttackScreen> createState() => _AddAttackScreenState();
}

class _AddAttackScreenState extends State<AddAttackScreen> {
  // --- 1. NEW STATE VARIABLES ---
  final _scrollController = ScrollController(); // For auto-scrolling
  final _symptomsKey = GlobalKey(); // To find the "Symptoms" title

  DateTime _focusedDay = DateTime.now();
  DateTime? _pendingDay; // The date the user has tapped (not saved yet)
  final Set<DateTime> _migraineDays = {}; // Stores ALL saved migraine dates

  // Symptom state
  final List<String> _symptoms = [
    'Nausea', 'Lightheadedness', 'Blurred Vision', 'Eye Pain', 'Neck Pain', 
    'Photophobia', 'Phonophobia', 'Aura', 'Vomiting', 'Dizziness', 'Fatigue'
  ];
  final Map<String, int> _selectedSymptoms = {};

  // --- 2. CLEAN UP CONTROLLER ---
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // --- 3. NEW AUTO-SCROLL FUNCTION ---
  void _scrollToSymptoms() {
    // Wait for the dialog to close, then scroll
    Future.delayed(const Duration(milliseconds: 100), () {
      final context = _symptomsKey.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // --- 4. UPDATED DIALOG ---
  void _promptForMigraine(DateTime selectedDay, DateTime focusedDay) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: const Text('Log a Migraine?'),
        content: Icon(
          Icons.sentiment_very_dissatisfied,
          size: 40,
          color: Theme.of(context).colorScheme.secondary,
        ),
        actions: [
          TextButton(
            child: const Text('No'),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text('Yes, log it'),
            onPressed: () {
              setState(() {
                _pendingDay = selectedDay; // Set this as the day-to-be-logged
                _focusedDay = focusedDay; 
              });
              Navigator.pop(context);
              _scrollToSymptoms(); // Auto-scroll to symptoms
            },
          ),
        ],
      ),
    );
  }

  // (This function is the same as before)
  void _showIntensityDialog(String symptom) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text('How intense was your $symptom?'),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: Icon(Icons.sentiment_satisfied, color: Colors.green, size: 35),
                onPressed: () { setState(() { _selectedSymptoms[symptom] = 0; }); Navigator.pop(context); },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_neutral, color: Colors.orange, size: 35),
                onPressed: () { setState(() { _selectedSymptoms[symptom] = 1; }); Navigator.pop(context); },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_very_dissatisfied, color: Colors.red, size: 35),
                onPressed: () { setState(() { _selectedSymptoms[symptom] = 2; }); Navigator.pop(context); },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- 5. NEW SAVE LOGIC ---
  void _saveAttack() {
    // Check for errors
    if (_pendingDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date on the calendar.')),
      );
      return;
    }
    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one symptom.')),
      );
      return;
    }

    // All good! Save the attack.
    setState(() {
      _migraineDays.add(_pendingDay!); // Add to the set of saved dates
      _pendingDay = null; // Clear the pending date
      _selectedSymptoms.clear(); // Clear the form
    });

    // You can add a "Saved!" message here
    Navigator.pop(context); // Close the screen
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log a New Attack'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController, // Assign the scroll controller
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. The Calendar ---
            Text('When did it start?', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: TableCalendar(
                headerStyle: HeaderStyle(
                  formatButtonVisible: false, titleCentered: true,
                  titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18),
                  leftChevronIcon: const Icon(Icons.chevron_left, color: Colors.white),
                  rightChevronIcon: const Icon(Icons.chevron_right, color: Colors.white),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(color: Colors.white70),
                  weekendStyle: TextStyle(color: Colors.white70),
                ),
                calendarStyle: CalendarStyle(
                  defaultTextStyle: const TextStyle(color: Colors.white),
                  weekendTextStyle: const TextStyle(color: Colors.white),
                  outsideTextStyle: const TextStyle(color: Colors.white30),
                  todayDecoration: const BoxDecoration(color: Colors.transparent),
                  todayTextStyle: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                  
                  // --- 6. STANDARD SELECTION STYLE ---
                  // This will apply to the _pendingDay (the one you're logging)
                  selectedDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(color: Colors.white),
                  disabledTextStyle: const TextStyle(color: Colors.white24),
                ),

                // --- 7. NEW BUILDER FOR SAVED DATES ---
                // This draws the purple circle on all _migraineDays
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    for (DateTime d in _migraineDays) {
                      if (isSameDay(day, d)) {
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.colorScheme.primary, width: 2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      }
                    }
                    return null; // Return null to use default builder
                  },
                ),

                firstDay: DateTime(2012, 1, 1),
                lastDay: DateTime(2070, 12, 31),
                focusedDay: _focusedDay,
                
                // --- 8. UPDATED PREDICATES ---
                // This highlights the _pendingDay
                selectedDayPredicate: (day) => isSameDay(_pendingDay, day),
                // This prompts on tap
                onDaySelected: (selectedDay, focusedDay) {
                  _promptForMigraine(selectedDay, focusedDay);
                },
                enabledDayPredicate: (day) => !day.isAfter(DateTime.now()),
              ),
            ),
            const SizedBox(height: 24),

            // --- 2. Symptom Selection ---
            Text(
              'What were your symptoms?',
              key: _symptomsKey, // Assign the key for scrolling
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              children: _symptoms.map((symptom) {
                final isSelected = _selectedSymptoms.containsKey(symptom);
                return FilterChip(
                  label: Text(symptom),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _showIntensityDialog(symptom);
                      } else {
                        _selectedSymptoms.remove(symptom);
                      }
                    });
                  },
                  backgroundColor: Colors.grey[800],
                  selectedColor: theme.colorScheme.primary,
                  labelStyle: const TextStyle(color: Colors.white),
                  checkmarkColor: Colors.white,
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            // --- 4. Save Button ---
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: _saveAttack, // --- 9. Call new save function ---
              child: const Text('Save Attack', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}