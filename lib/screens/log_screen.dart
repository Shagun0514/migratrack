import 'package:flutter/material.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  // --- STATE VARIABLES ---
  // We need to store the values of the form fields here.
  double _sleepHours = 8.0;
  double _sleepQuality = 3.0; // 1-5 scale
  double _waterIntake = 2.0; // Liters
  bool _hadAlcohol = false;

  // We'll add more variables here as we build the form.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Log'),
        // This is the "Close" button to dismiss the pop-up
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // We use SingleChildScrollView to prevent overflow
      // when the keyboard appears or we add more fields.
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // We'll build the form in sections (Cards)
              _buildLifestyleCard(),
              const SizedBox(height: 20),
              
              // --- We will add the 'Symptom Tracker' card here later ---
              // _buildSymptomCard(), 

              // --- We will add the 'Menstrual Cycle' card here later ---
              // _buildMenstrualCard(),

              const SizedBox(height: 20),
              // A simple 'Save' button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50), // full width
                  textStyle: const TextStyle(fontSize: 18),
                ),
                onPressed: () {
                  // Later, we will add code here to save the data
                  print('--- LOG DATA ---');
                  print('Sleep: $_sleepHours hours');
                  print('Quality: $_sleepQuality');
                  print('Water: $_waterIntake L');
                  print('Alcohol: $_hadAlcohol');

                  // After saving, close the screen
                  Navigator.pop(context);
                },
                child: const Text('Save Log'),
              )
            ],
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---
  // This helps keep the main 'build' method clean.

  Widget _buildLifestyleCard() {
    return Card(
      // The theme provides the card color from main.dart
      elevation: 0, // We'll use the theme's card color
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lifestyle',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            
            // --- Sleep Hours Slider ---
            Text('How many hours did you sleep? (${_sleepHours.toStringAsFixed(1)} hrs)'),
            Slider(
              value: _sleepHours,
              min: 0.0,
              max: 12.0,
              divisions: 24, // 0.5 hour increments
              label: _sleepHours.toStringAsFixed(1),
              onChanged: (double value) {
                setState(() {
                  _sleepHours = value;
                });
              },
            ),

            // --- Sleep Quality Slider ---
            Text('How was your sleep quality? (${_sleepQuality.round()}/5)'),
            Slider(
              value: _sleepQuality,
              min: 1.0,
              max: 5.0,
              divisions: 4, // 1, 2, 3, 4, 5
              label: _sleepQuality.round().toString(),
              onChanged: (double value) {
                setState(() {
                  _sleepQuality = value;
                });
              },
            ),

            // --- Water Intake Slider ---
            Text('How much water did you drink? (${_waterIntake.toStringAsFixed(1)} L)'),
            Slider(
              value: _waterIntake,
              min: 0.0,
              max: 5.0,
              divisions: 10, // 0.5 L increments
              label: _waterIntake.toStringAsFixed(1),
              onChanged: (double value) {
                setState(() {
                  _waterIntake = value;
                });
              },
            ),

            // --- Alcohol Toggle ---
            SwitchListTile(
              title: const Text('Did you have alcohol?'),
              value: _hadAlcohol,
              onChanged: (bool value) {
                setState(() {
                  _hadAlcohol = value;
                });
              },
              secondary: Icon(_hadAlcohol ? Icons.liquor : Icons.liquor_outlined),
            ),

            // We'll add Caffeine, Exercise, Travel, etc. here
          ],
        ),
      ),
    );
  }
}