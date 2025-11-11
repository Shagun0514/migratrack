import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:migraineflutter/services/api_service.dart'; // Add this import

class AddAttackScreen extends StatefulWidget {
  const AddAttackScreen({super.key});

  @override
  State<AddAttackScreen> createState() => _AddAttackScreenState();
}

class _AddAttackScreenState extends State<AddAttackScreen> {
  // --- Services ---
  final ApiService _apiService = ApiService();
  
  // --- State Variables ---
  final _scrollController = ScrollController();
  final _symptomsKey = GlobalKey();
  bool _isLoading = false; // For showing loading indicator

  DateTime _focusedDay = DateTime.now();
  DateTime? _pendingDay;
  final Set<DateTime> _migraineDays = {};

  // Symptom state
  final List<String> _symptoms = [
    'Nausea', 'Lightheadedness', 'Blurred Vision', 'Eye Pain', 'Neck Pain', 
    'Photophobia', 'Phonophobia', 'Aura', 'Vomiting', 'Dizziness', 'Fatigue'
  ];
  final Map<String, int> _selectedSymptoms = {};

  // Additional fields (optional)
  final TextEditingController _notesController = TextEditingController();
  int? _intensity;
  int? _duration;

  @override
  void dispose() {
    _scrollController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _scrollToSymptoms() {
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
                _pendingDay = selectedDay;
                _focusedDay = focusedDay; 
              });
              Navigator.pop(context);
              _scrollToSymptoms();
            },
          ),
        ],
      ),
    );
  }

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
                onPressed: () { 
                  setState(() { _selectedSymptoms[symptom] = 0; }); 
                  Navigator.pop(context); 
                },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_neutral, color: Colors.orange, size: 35),
                onPressed: () { 
                  setState(() { _selectedSymptoms[symptom] = 1; }); 
                  Navigator.pop(context); 
                },
              ),
              IconButton(
                icon: Icon(Icons.sentiment_very_dissatisfied, color: Colors.red, size: 35),
                onPressed: () { 
                  setState(() { _selectedSymptoms[symptom] = 2; }); 
                  Navigator.pop(context); 
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ===== NEW: SAVE TO BACKEND =====
  Future<void> _saveAttack() async {
    // Validation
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

    // Show loading
    setState(() {
      _isLoading = true;
    });

    try {
      // Call backend API
      final response = await _apiService.logAttack(
        date: _pendingDay!,
        symptoms: _selectedSymptoms,
        duration: _duration,
        intensity: _intensity,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        // Success! Show message and go back
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Attack logged successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Return true to indicate success (so Reports screen can refresh)
        Navigator.pop(context, true);
      } else {
        // Error from backend
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${response['message'] ?? 'Failed to save attack'}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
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
                      formatButtonVisible: false, 
                      titleCentered: true,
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
                      selectedDecoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: const TextStyle(color: Colors.white),
                      disabledTextStyle: const TextStyle(color: Colors.white24),
                    ),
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
                        return null;
                      },
                    ),
                    firstDay: DateTime(2012, 1, 1),
                    lastDay: DateTime(2070, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(_pendingDay, day),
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
                  key: _symptomsKey,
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
                const SizedBox(height: 24),

                // --- 3. Optional: Notes Field ---
                Text('Additional Notes (Optional)', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Any triggers, medications taken, etc...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.grey[800],
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 40),

                // --- 4. Save Button ---
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: _isLoading ? null : _saveAttack,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Save Attack', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
          
          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
