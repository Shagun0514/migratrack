import 'package:flutter/material.dart';
import 'dart:math'; // We need this for 'abs'

class WeatherAdviceWidget extends StatefulWidget {
  const WeatherAdviceWidget({super.key});

  @override
  State<WeatherAdviceWidget> createState() => _WeatherAdviceWidgetState();
}

class _WeatherAdviceWidgetState extends State<WeatherAdviceWidget> {
  List<String> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate a network call to a weather API
    _fetchWeatherData();
  }

  void _fetchWeatherData() {
    // --- THIS IS A SIMULATION ---
    final mockData = {
      'pressure_now': 1010.0,
      'pressure_24_hours_ago': 1016.0, // This will trigger the primary alert
      'humidity_now': 65.0,
      'humidity_forecast_3hr': 90.0, // This will trigger the humidity alert
      'temp_now': 22.0,
      'temp_forecast_3hr': 28.0, // This will trigger the temp alert
      'temp_static': 22.0,
      'humidity_static': 65.0,
    };

    // Delay to simulate loading
    Future.delayed(const Duration(seconds: 1), () {
      List<String> generatedAlerts = _generateAlerts(mockData);
      setState(() {
        _alerts = generatedAlerts;
        _isLoading = false;
      });
    });
  }

  List<String> _generateAlerts(Map<String, double> data) {
    final List<String> alerts = [];

    // --- Your Alert Logic ---
    final pressureNow = data['pressure_now']!;
    final pressure24hAgo = data['pressure_24_hours_ago']!;
    final humidityNow = data['humidity_now']!;
    final humidityForecast = data['humidity_forecast_3hr']!;
    final tempNow = data['temp_now']!;
    final tempForecast = data['temp_forecast_3hr']!;
    final humidityStatic = data['humidity_static']!;
    final tempStatic = data['temp_static']!;

    // 1. Primary Alert: Barometric Pressure Drop
    if (pressureNow < (pressure24hAgo - 5)) {
      alerts.add('High Risk: Significant barometric pressure drop detected.');
    }

    // 2. Secondary Alert: Rapid Humidity Change
    if (humidityForecast > (humidityNow + 20)) {
      alerts.add('Moderate Risk: Rapid humidity increase expected. Stay indoors if possible.');
    }

    // 3. Secondary Alert: Rapid Temperature Change
    if ((tempForecast - tempNow).abs() > 5) {
      alerts.add('Moderate Risk: Rapid temperature change expected. Avoid sudden exposure.');
    }

    // 4. Static Alert: Sustained Extremes
    if (humidityStatic > 80) {
      alerts.add('Low Risk: High humidity. Stay hydrated.');
    }
    if (tempStatic > 32 || tempStatic < 0) {
      alerts.add('Low Risk: Extreme temperature. Limit time outdoors.');
    }
    
    if (alerts.isEmpty) {
      alerts.add('All Clear: Weather conditions look stable. Have a great day!');
    }

    return alerts;
  }

  @override
  Widget build(BuildContext context) { // <-- THIS WAS THE FIX
    final theme = Theme.of(context);

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: _alerts.map((alert) {
                  // Style the alert based on risk
                  IconData icon;
                  Color color;
                  if (alert.startsWith('High Risk:')) {
                    icon = Icons.warning_amber_rounded;
                    color = Colors.red[400]!;
                  } else if (alert.startsWith('Moderate Risk:')) {
                    icon = Icons.warning_amber_rounded;
                    color = Colors.orange[400]!;
                  } else if (alert.startsWith('Low Risk:')) {
                    icon = Icons.info_outline_rounded;
                    color = Colors.blue[300]!;
                  } else {
                    icon = Icons.check_circle_outline_rounded;
                    color = Colors.green[400]!;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, color: color, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            alert,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }
}