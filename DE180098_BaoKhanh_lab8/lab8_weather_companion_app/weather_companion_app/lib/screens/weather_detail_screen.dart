import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';

class WeatherDetailScreen extends StatelessWidget {
  final WeatherModel weather;

  const WeatherDetailScreen({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final emoji = WeatherConstants.getWeatherEmoji(weather.weatherCode);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Details'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // City and Main Weather Header
              Center(
                child: Column(
                  children: [
                    Text(
                      weather.cityName,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      emoji,
                      style: const TextStyle(fontSize: 64),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      weather.weatherDescription,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${weather.temperature.toStringAsFixed(1)}°C',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Detailed Indexes',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              // Grid of 6 Weather metrics
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.15,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildDetailGridCard(
                      context,
                      icon: Icons.thermostat,
                      iconColor: Colors.orange,
                      label: 'Temperature',
                      value: '${weather.temperature.toStringAsFixed(1)}°C',
                      subtitle: 'Feels like ${weather.feelsLike.toStringAsFixed(1)}°C',
                    ),
                    _buildDetailGridCard(
                      context,
                      icon: Icons.water_drop,
                      iconColor: Colors.blue,
                      label: 'Humidity',
                      value: '${weather.humidity}%',
                      subtitle: _getHumidityLevel(weather.humidity),
                    ),
                    _buildDetailGridCard(
                      context,
                      icon: Icons.air,
                      iconColor: Colors.teal,
                      label: 'Wind Speed',
                      value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
                      subtitle: _getWindBeaufort(weather.windSpeed),
                    ),
                    _buildDetailGridCard(
                      context,
                      icon: Icons.compress,
                      iconColor: Colors.indigo,
                      label: 'Pressure',
                      value: '${weather.pressure.toStringAsFixed(1)} hPa',
                      subtitle: weather.pressure > 1013 ? 'High pressure' : 'Low pressure',
                    ),
                    _buildDetailGridCard(
                      context,
                      icon: Icons.visibility,
                      iconColor: Colors.purple,
                      label: 'Visibility',
                      value: '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                      subtitle: weather.visibility >= 10000 ? 'Clear view' : 'Low visibility',
                    ),
                    _buildDetailGridCard(
                      context,
                      icon: Icons.wb_sunny,
                      iconColor: Colors.amber,
                      label: 'UV Index',
                      value: weather.uvIndex.toStringAsFixed(1),
                      subtitle: _getUvRisk(weather.uvIndex),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailGridCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getHumidityLevel(int hum) {
    if (hum < 30) return 'Dry air';
    if (hum <= 60) return 'Comfortable';
    return 'Humid air';
  }

  String _getWindBeaufort(double speed) {
    if (speed < 5) return 'Calm';
    if (speed < 20) return 'Gentle breeze';
    if (speed < 40) return 'Moderate breeze';
    return 'Strong wind';
  }

  String _getUvRisk(double uv) {
    if (uv <= 2) return 'Low Risk';
    if (uv <= 5) return 'Moderate Risk';
    if (uv <= 7) return 'High Risk';
    return 'Very High Risk';
  }
}
