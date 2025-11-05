import 'package:flutter/material.dart';
import 'package:migraineflutter/widgets/weather_advice_widget.dart'; // 1. Import new widget

// 2. Convert to StatefulWidget
class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  
  // 3. Add state for quick inputs
  double _waterIntake = 2.0;
  double _sleepHours = 7.0;
  bool _hadAlcohol = false;
  bool _hadCaffeine = true;
  bool _didExercise = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MigraTrack'),
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        actions: [
          IconButton(icon: const Icon(Icons.history_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0), // Remove horizontal
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. "Hello" Header Card ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildHeaderCard(context, theme),
              ),
              const SizedBox(height: 24),

              // --- 2. "To know you better" Section ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'To know you better',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // --- 4. NEW: Horizontal Scroller ---
              SizedBox(
                height: 150, // Give the scroller a fixed height
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  children: [
                    _buildQuickInputCard(
                      theme: theme,
                      title: 'Water Intake',
                      icon: Icons.water_drop_outlined,
                      child: Text('${_waterIntake.toStringAsFixed(1)} L', style: theme.textTheme.headlineSmall),
                      onTap: () async {
                        // Show a simple slider dialog
                        final newValue = await _showSliderDialog(
                          title: 'Water Intake', value: _waterIntake, min: 0, max: 5, divisions: 10
                        );
                        if (newValue != null) setState(() => _waterIntake = newValue);
                      },
                    ),
                    _buildQuickInputCard(
                      theme: theme,
                      title: 'Sleep',
                      icon: Icons.bedtime_outlined,
                      child: Text('${_sleepHours.toStringAsFixed(1)} hrs', style: theme.textTheme.headlineSmall),
                      onTap: () async {
                        final newValue = await _showSliderDialog(
                          title: 'Sleep Hours', value: _sleepHours, min: 0, max: 12, divisions: 24
                        );
                        if (newValue != null) setState(() => _sleepHours = newValue);
                      },
                    ),
                    _buildQuickInputCard(
                      theme: theme,
                      title: 'Caffeine',
                      icon: Icons.coffee_outlined,
                      child: Icon(_hadCaffeine ? Icons.check_circle : Icons.cancel_outlined, size: 40, color: _hadCaffeine ? Colors.green : Colors.red),
                      onTap: () => setState(() => _hadCaffeine = !_hadCaffeine),
                    ),
                    _buildQuickInputCard(
                      theme: theme,
                      title: 'Alcohol',
                      icon: Icons.liquor_outlined,
                      child: Icon(_hadAlcohol ? Icons.check_circle : Icons.cancel_outlined, size: 40, color: _hadAlcohol ? Colors.green : Colors.red),
                      onTap: () => setState(() => _hadAlcohol = !_hadAlcohol),
                    ),
                    _buildQuickInputCard(
                      theme: theme,
                      title: 'Exercise',
                      icon: Icons.directions_walk_outlined,
                      child: Icon(_didExercise ? Icons.check_circle : Icons.cancel_outlined, size: 40, color: _didExercise ? Colors.green : Colors.red),
                      onTap: () => setState(() => _didExercise = !_didExercise),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // --- 3. "Advice for Today" Section ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Advice for Today',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // --- 5. NEW: Weather Widget ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: WeatherAdviceWidget(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // --- 6. NEW: Helper for Quick Input Cards ---
  Widget _buildQuickInputCard({
    required ThemeData theme,
    required String title,
    required IconData icon,
    required Widget child,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 140, // Fixed width for each card
      child: Card(
        color: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 28, color: theme.colorScheme.secondary),
                const Spacer(),
                SizedBox(height: 40, child: Align(alignment: Alignment.centerLeft, child: child)),
                const Spacer(),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  // --- 7. NEW: Helper for Slider Dialog ---
  Future<double?> _showSliderDialog({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
  }) {
    return showDialog<double>(
      context: context,
      builder: (context) {
        double localValue = value; // Use a stateful builder to update slider
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(localValue.toStringAsFixed(1), style: Theme.of(context).textTheme.headlineMedium),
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

  // (This is the same as before, just uses widget.userName)
  Widget _buildHeaderCard(BuildContext context, ThemeData theme) {
    final String displayName = widget.userName; // Use widget.userName
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello $displayName!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You have been attack-free for',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[300],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '15 days',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Icon(
                Icons.self_improvement,
                size: 80,
                color: theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}