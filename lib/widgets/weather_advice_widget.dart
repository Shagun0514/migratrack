import 'package:flutter/material.dart';
import 'package:migraineflutter/services/api_service.dart';

class WeatherAdviceWidget extends StatefulWidget {
  // --- Removed the period-tracking properties ---
  const WeatherAdviceWidget({super.key});

  @override
  State<WeatherAdviceWidget> createState() => _WeatherAdviceWidgetState();
}

class _WeatherAdviceWidgetState extends State<WeatherAdviceWidget> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String _advice = '';
  String _weatherDescription = '';
  double? _temperature;
  double? _feelsLike;
  double? _pressure;
  int? _humidity;
  int? _aqi;
  String? _aqiLevel;
  Color _aqiColor = Colors.green;
  IconData _weatherIcon = Icons.wb_sunny;

  @override
  void initState() {
    super.initState();
    _fetchWeatherAdvice();
  }

  // --- Removed period tracking logic ---

  Future<void> _fetchWeatherAdvice() async {
    setState(() => _isLoading = true);

    try {
      final response = await _apiService.getWeatherAdvice();

      if (response['success'] == true) {
        final weatherData = response['weather'];
        final advice = response['advice'] ?? 'No advice available';

        setState(() {
          _advice = advice;
          _weatherDescription = weatherData['description'] ?? 'Clear';
          _temperature = weatherData['temperature']?.toDouble();
          _feelsLike = weatherData['feelsLike']?.toDouble();
          _pressure = weatherData['pressure']?.toDouble();
          _humidity = weatherData['humidity']?.toInt();
          _aqi = weatherData['aqi']?.toInt();
          _aqiLevel = weatherData['aqiLevel'] ?? 'Good';
          _aqiColor = _getAQIColor(_aqi ?? 0);
          _weatherIcon = _getWeatherIcon(_weatherDescription.toLowerCase());
          _isLoading = false;
        });
      } else {
        setState(() {
          _advice = 'Unable to fetch weather data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _advice = 'Error fetching weather';
        _isLoading = false;
      });
    }
  }

  Color _getAQIColor(int aqi) {
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.yellow[700]!;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;
    return Colors.red[900]!;
  }

  IconData _getWeatherIcon(String description) {
    if (description.contains('clear')) return Icons.wb_sunny;
    if (description.contains('cloud')) return Icons.cloud;
    if (description.contains('rain')) return Icons.umbrella;
    if (description.contains('snow')) return Icons.ac_unit;
    if (description.contains('thunder')) return Icons.flash_on;
    if (description.contains('mist') ||
        description.contains('fog') ||
        description.contains('haze')) return Icons.blur_on;
    return Icons.wb_cloudy;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Card(
        color: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with icon and refresh
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(_weatherIcon,
                        size: 28, color: theme.colorScheme.secondary),
                    const SizedBox(width: 10),
                    Text(
                      'Weather & Air Quality',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: _fetchWeatherAdvice,
                  tooltip: 'Refresh weather data',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Temperature and Description
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_temperature != null) ...[
                  Text(
                    '${_temperature!.round()}°C',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _weatherDescription,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (_feelsLike != null)
                        Text(
                          'Feels like ${_feelsLike!.round()}°C',
                          style:
                              TextStyle(color: Colors.grey[400], fontSize: 14),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Weather Details Grid
            Row(
              children: [
                Expanded(
                  child: _buildDetailTile(
                    icon: Icons.speed,
                    label: 'Pressure',
                    value:
                        _pressure != null ? '${_pressure!.round()} hPa' : 'N/A',
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDetailTile(
                    icon: Icons.water_drop,
                    label: 'Humidity',
                    value: _humidity != null ? '$_humidity%' : 'N/A',
                    theme: theme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // AQI Section - BIG AND BEAUTIFUL
            if (_aqi != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _aqiColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _aqiColor, width: 2),
                ),
                child: Row(
                  children: [
                    Icon(Icons.air, color: _aqiColor, size: 36),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Air Quality Index',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[400],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$_aqi',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: _aqiColor,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _aqiLevel ?? 'Unknown',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _aqiColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Advice Section
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.orange, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _advice,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 26, color: theme.colorScheme.secondary),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
        ],
      ),
    );
  }
}
