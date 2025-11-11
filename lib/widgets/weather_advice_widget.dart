import 'package:flutter/material.dart';
import 'dart:math';

class WeatherAdviceWidget extends StatefulWidget {
  const WeatherAdviceWidget({super.key});

  @override
  State<WeatherAdviceWidget> createState() => _WeatherAdviceWidgetState();
}

class _WeatherAdviceWidgetState extends State<WeatherAdviceWidget> {
  List<Map<String, String>> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  void _fetchWeatherData() {
    final mockData = {
      'pressure_now': 1010.0,
      'pressure_24_hours_ago': 1016.0,
      'humidity_now': 65.0,
      'humidity_forecast_3hr': 90.0,
      'temp_now': 22.0,
      'temp_forecast_3hr': 28.0,
      'temp_static': 22.0,
      'humidity_static': 65.0,
    };

    Future.delayed(const Duration(seconds: 1), () {
      List<Map<String, String>> generatedAlerts = _generateAlerts(mockData);
      setState(() {
        _alerts = generatedAlerts;
        _isLoading = false;
      });
    });
  }

  List<Map<String, String>> _generateAlerts(Map<String, double> data) {
    final List<Map<String, String>> alerts = [];
    final pressureNow = data['pressure_now']!;
    final pressure24hAgo = data['pressure_24_hours_ago']!;
    final humidityNow = data['humidity_now']!;
    final humidityForecast = data['humidity_forecast_3hr']!;
    final tempNow = data['temp_now']!;
    final tempForecast = data['temp_forecast_3hr']!;
    final humidityStatic = data['humidity_static']!;
    final tempStatic = data['temp_static']!;

    if (pressureNow < (pressure24hAgo - 5)) {
      alerts.add({
        'title': 'Drop in biometric pressure detected',
        'subtitle': 'Carry your medicines',
      });
    }
    if (humidityForecast > (humidityNow + 20)) {
      alerts.add({
        'title': 'Rapid humidity increase detected',
        'subtitle': 'Try to stay indoors',
      });
    }
    if ((tempForecast - tempNow).abs() > 5) {
      alerts.add({
        'title': 'Rapid temperature change detected',
        'subtitle': 'Avoid sudden exposure',
      });
    }
    if (alerts.isEmpty) {
      alerts.add({
        'title': 'All Clear!',
        'subtitle': 'Weather conditions look stable.',
      });
    }
    return alerts;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: _alerts.map((alert) {
              final title = alert['title']!;
              final subtitle = alert['subtitle']!;

              return Card(
                elevation: 2,
                shadowColor: Colors.black.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/weather_alert_icon.png',
                        width: 50,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onBackground,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: TextStyle(color: theme.primaryColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
  }
}