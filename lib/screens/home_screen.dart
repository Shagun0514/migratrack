import 'package:flutter/material.dart';
import 'package:migraineflutter/widgets/weather_advice_widget.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- Your state variables (unchanged) ---
  double _waterIntake = 2.0;
  double _sleepHours = 7.0;
  bool _hadCaffeine = false;
  bool _hadAlcohol = false;
  bool _didExercise = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // --- Layer 1: Background Gradient (Full Screen) ---
          Image.asset(
            'assets/images/light_blue_gradient_bg.png',
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),

          // --- Layer 2: Main UI (Header + Scrollable Body) ---
          Column(
            children: [
              // --- Part 1: The Fixed Header ---
              _buildHeader(context, theme, size),

              // --- Part 2: The Scrollable Body ---
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    color: Colors.white, // White background for scroll area
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        // --- "To know you better" Section ---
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
                          height: 120, // Height for the blue cards
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 24, right: 8),
                            children: [
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Water intake',
                                imagePath: 'assets/images/water_intake_icon.png',
                                onTap: () async {
                                  final newValue = await _showSliderDialog(
                                    title: 'Water Intake', 
                                    imagePath: 'assets/images/water_intake_icon.png',
                                    value: _waterIntake, min: 0, max: 5, divisions: 10
                                  );
                                  if (newValue != null) setState(() => _waterIntake = newValue);
                                },
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Sleep hours',
                                imagePath: 'assets/images/sleep_hours_icon.png',
                                onTap: () async {
                                  final newValue = await _showSliderDialog(
                                    title: 'Sleep Hours', 
                                    imagePath: 'assets/images/sleep_hours_icon.png',
                                    value: _sleepHours, min: 0, max: 12, divisions: 24
                                  );
                                  if (newValue != null) setState(() => _sleepHours = newValue);
                                },
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Caffeine',
                                imagePath: 'assets/images/caffeine_icon.png',
                                onTap: () => setState(() => _hadCaffeine = !_hadCaffeine),
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Alcohol',
                                imagePath: 'assets/images/alcohol_icon.png',
                                onTap: () => setState(() => _hadAlcohol = !_hadAlcohol),
                              ),
                              _buildQuickInputCard(
                                theme: theme,
                                title: 'Exercise',
                                imagePath: 'assets/images/exercise_icon.png',
                                onTap: () => setState(() => _didExercise = !_didExercise),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),

                        // --- "Our advice for Today" Section ---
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
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: WeatherAdviceWidget(),
                        ),
                        const SizedBox(height: 100), // Bottom padding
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

  // --- Helper Widget for the Fixed Header ---
  Widget _buildHeader(BuildContext context, ThemeData theme, Size size) {
    const double headerHeight = 250.0;
    return Container(
      height: headerHeight,
      width: size.width,
      child: Stack(
        children: [
          // --- Blue Header Curve ---
          Image.asset(
            'assets/images/blue_header_curve.png',
            width: size.width,
            fit: BoxFit.fitWidth,
          ),
          
          // --- Header Content ---
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- App Bar Row ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white, size: 30),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_none, color: Colors.white, size: 30),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // --- "Hey Kay!" Text ---
                  Text(
                    'Hey ${widget.userName}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // --- "Attack-free" Text ---
                  Text(
                    'You have been attack-free for',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                    ),
                  ),

                  // --- "15 days" Text (Large) ---
                  Text(
                    '15 days',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48, // Large font size
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
                const SizedBox(height: 12),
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
  }) {
    return showDialog<double>(
      context: context,
      builder: (context) {
        double localValue = value;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardTheme.color,
              title: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onBackground)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(imagePath, width: 60, height: 60),
                  const SizedBox(height: 16),
                  
                  Text(
                    localValue.toStringAsFixed(1), 
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).primaryColor
                    )
                  ),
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
}