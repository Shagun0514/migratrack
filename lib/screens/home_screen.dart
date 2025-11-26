import 'package:flutter/material.dart';
import 'package:migraineflutter/widgets/weather_advice_widget.dart';
import 'package:migraineflutter/models/daily_log.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final Map<DateTime, DailyLog> dailyLogs;
  final Function(DateTime, DailyLog) updateDailyLog;
  // 1. Accept the attack data
  final Map<DateTime, DateTimeRange> savedAttacks;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.dailyLogs,
    required this.updateDailyLog,
    required this.savedAttacks, // 2. Add to constructor
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Add state for quick inputs
  double _waterIntake = 2.0;
  double _sleepHours = 7.0;
  bool _hadAlcohol = false;
  bool _hadCaffeine = false; // Default set to false (not ticked)
  bool _didExercise = false;
  DateTime get _todayKey {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DailyLog get _todayLog {
    return widget.dailyLogs[_todayKey] ?? DailyLog.defaults(_todayKey);
  }

  // --- 3. NEW: Function to calculate days ---
  String _calculateDaysAttackFree() {
    if (widget.savedAttacks.isEmpty) {
      return "..."; // Show this if no attacks are logged yet
    }

    // Get all attack dates
    final attackDates = widget.savedAttacks.keys.toList();

    // Sort them to find the most recent (latest) one
    attackDates.sort((a, b) => b.compareTo(a));
    final lastAttackDate = attackDates.first;

    // Get today's date (with time reset to 00:00)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Calculate the difference in days
    final difference = today.difference(lastAttackDate).inDays;

    return difference.toString();
  }
  // --- END OF NEW FUNCTION ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final currentLog = _todayLog;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MigraTrack'),
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        actions: [
          IconButton(
              icon: const Icon(Icons.history_outlined), onPressed: () {}),
          IconButton(
              icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
        ],
      ),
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
              _buildHeader(
                  context, theme, size), // This will now use the function
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Text(
                            'To know you better',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onBackground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 120,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            physics: const ClampingScrollPhysics(),
                            padding: const EdgeInsets.only(left: 24, right: 8),
                            children: [
                              // --- All your Quick Input Cards ---
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Water intake',
                                imagePath:
                                    'assets/images/water_intake_icon.png',
                                child: Text(
                                    '${currentLog.waterIntake.toStringAsFixed(1)} L',
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(color: Colors.white)),
                                onTap: () async {
                                  final newValue = await _showSliderDialog(
                                      title: 'Water Intake',
                                      imagePath:
                                          'assets/images/water_intake_icon.png',
                                      value: currentLog.waterIntake,
                                      min: 0,
                                      max: 5,
                                      divisions: 10,
                                      unit: 'L');
                                  if (newValue != null) {
                                    widget.updateDailyLog(
                                        _todayKey,
                                        currentLog.copyWith(
                                            waterIntake: newValue));
                                  }
                                },
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Sleep hours',
                                imagePath: 'assets/images/sleep_hours_icon.png',
                                child: Text(
                                    '${currentLog.sleepHours.toStringAsFixed(1)} hrs',
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(color: Colors.white)),
                                onTap: () async {
                                  final newValue = await _showSliderDialog(
                                      title: 'Sleep Hours',
                                      imagePath:
                                          'assets/images/sleep_hours_icon.png',
                                      value: currentLog.sleepHours,
                                      min: 0,
                                      max: 12,
                                      divisions: 24,
                                      unit: 'hrs');
                                  if (newValue != null) {
                                    widget.updateDailyLog(
                                        _todayKey,
                                        currentLog.copyWith(
                                            sleepHours: newValue));
                                  }
                                },
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Caffeine',
                                imagePath: 'assets/images/caffeine_icon.png',
                                child: null,
                                onTap: () async {
                                  final newValue = await _showToggleDialog(
                                    title: 'Caffeine',
                                    imagePath:
                                        'assets/images/caffeine_icon.png',
                                    currentValue: currentLog.hadCaffeine,
                                  );
                                  if (newValue != null) {
                                    widget.updateDailyLog(
                                        _todayKey,
                                        currentLog.copyWith(
                                            hadCaffeine: newValue));
                                  }
                                },
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Alcohol',
                                imagePath: 'assets/images/alcohol_icon.png',
                                child: null,
                                onTap: () async {
                                  final newValue = await _showToggleDialog(
                                    title: 'Alcohol',
                                    imagePath: 'assets/images/alcohol_icon.png',
                                    currentValue: currentLog.hadAlcohol,
                                  );
                                  if (newValue != null) {
                                    widget.updateDailyLog(
                                        _todayKey,
                                        currentLog.copyWith(
                                            hadAlcohol: newValue));
                                  }
                                },
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Exercise',
                                imagePath: 'assets/images/exercise_icon.png',
                                child: null,
                                onTap: () async {
                                  final result = await _showExerciseDialog();
                                  if (result != null &&
                                      result['didExercise'] == true) {
                                    widget.updateDailyLog(_todayKey,
                                        currentLog.copyWith(didExercise: true));
                                  } else if (result != null &&
                                      result['didExercise'] == false) {
                                    widget.updateDailyLog(
                                        _todayKey,
                                        currentLog.copyWith(
                                            didExercise: false));
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Text(
                            'Our advice for Today',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onBackground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Add constrained height with internal scroll
// Weather Widget - No height constraint
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: const WeatherAdviceWidget(),
                        ),

                        const SizedBox(height: 100),
                      ],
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

  // --- Helper Widget for the Fixed Header (UPDATED) ---
  Widget _buildHeader(BuildContext context, ThemeData theme, Size size) {
    const double headerHeight = 250.0;

    // --- 4. Call the calculation function ---
    final String days = _calculateDaysAttackFree();
    final String dayLabel = (days == "1") ? "day" : "days";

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
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu,
                            color: Colors.white, size: 30),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_none,
                            color: Colors.white, size: 30),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Hey ${widget.userName}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You have been attack-free for',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                    ),
                  ),

                  // --- 5. Display the dynamic text ---
                  Text(
                    days == "..."
                        ? days
                        : "$days $dayLabel", // Show "..." or "5 days"
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // --- END OF FIX ---
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper for Quick Input Cards (Unchanged) ---
  Widget _buildQuickInputCard({
    required ThemeData theme,
    required String title,
    required String imagePath,
    required Widget? child,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 100,
      child: Card(
        color: theme.primaryColor,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(imagePath, width: 40, height: 40),
                const SizedBox(height: 8),
                SizedBox(
                    height: 20,
                    child: Center(
                      child: child ?? Container(),
                    )),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper for Slider Dialog (Unchanged) ---
  Future<double?> _showSliderDialog({
    required String title,
    required String imagePath,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String unit,
  }) {
    return showDialog<double>(
      context: context,
      builder: (context) {
        double localValue = value;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardTheme.color,
              title: Text(title,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(imagePath, width: 60, height: 60),
                  const SizedBox(height: 16),
                  Text('${localValue.toStringAsFixed(1)} $unit',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(color: Theme.of(context).primaryColor)),
                  Slider(
                    value: localValue,
                    min: min,
                    max: max,
                    divisions: divisions,
                    label: localValue.toStringAsFixed(1),
                    onChanged: (newValue) {
                      setDialogState(() => localValue = newValue);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.pop(context),
                ),
                TextButton(
                  child: const Text('OK'),
                  onPressed: () => Navigator.pop(context, localValue),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- Helper for Yes/No Toggle Dialogs (Unchanged) ---
  Future<bool?> _showToggleDialog({
    required String title,
    required String imagePath,
    required bool currentValue,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        bool localValue = currentValue;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardTheme.color,
              title: Text('Did you have $title today?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(imagePath, width: 60, height: 60),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: Text(localValue ? 'Yes' : 'No'),
                    value: localValue,
                    onChanged: (newValue) {
                      setDialogState(() => localValue = newValue);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.pop(context),
                ),
                TextButton(
                  child: const Text('OK'),
                  onPressed: () => Navigator.pop(context, localValue),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- Helper for Exercise Dialog (Unchanged) ---
  Future<Map<String, dynamic>?> _showExerciseDialog() {
    String selectedExercise = 'Walking';
    double duration = 30;
    final otherController = TextEditingController();
    bool isOther = false;

    final List<String> exerciseOptions = [
      'Walking',
      'Jogging',
      'Yoga',
      'Cycling',
      'Other'
    ];

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardTheme.color,
              title: const Text('Log Your Exercise'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset('assets/images/exercise_icon.png',
                        width: 60, height: 60),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: selectedExercise,
                      items: exerciseOptions.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setDialogState(() {
                          selectedExercise = newValue!;
                          isOther = newValue == 'Other';
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Exercise Type',
                        filled: false,
                      ),
                    ),
                    if (isOther)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: TextField(
                          controller: otherController,
                          decoration: const InputDecoration(
                            labelText: 'What exercise?',
                            filled: false,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Text('Duration: ${duration.round()} minutes'),
                    Slider(
                      value: duration,
                      min: 0,
                      max: 120,
                      divisions: 12,
                      label: '${duration.round()} min',
                      onChanged: (newValue) {
                        setDialogState(() => duration = newValue);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () =>
                      Navigator.pop(context, {'didExercise': false}),
                ),
                TextButton(
                  child: const Text('Save'),
                  onPressed: () {
                    Navigator.pop(context, {
                      'didExercise': true,
                      'details':
                          isOther ? otherController.text : selectedExercise,
                      'duration': duration,
                    });
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
