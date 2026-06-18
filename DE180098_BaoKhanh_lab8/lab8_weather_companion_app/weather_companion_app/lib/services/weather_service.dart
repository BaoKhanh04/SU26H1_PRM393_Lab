import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../utils/constants.dart';

class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  // Fetch current weather including pressure, visibility, and UV index
  Future<WeatherModel> fetchCurrentWeather(double latitude, double longitude, String cityName) async {
    final weatherUri = Uri.parse(
      '${WeatherConstants.weatherBaseUrl}?latitude=$latitude&longitude=$longitude&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,surface_pressure,visibility&daily=uv_index_max&timezone=auto',
    );

    final response = await _client.get(weatherUri);

    if (response.statusCode != 200) {
      throw Exception('Failed to retrieve weather data');
    }

    final Map<String, dynamic> weatherData = json.decode(response.body);
    final Map<String, dynamic>? current = weatherData['current'] as Map<String, dynamic>?;
    final Map<String, dynamic>? daily = weatherData['daily'] as Map<String, dynamic>?;

    if (current == null) {
      throw Exception('Weather data format is invalid');
    }

    // Extract UV index from daily max list if available
    double uvIndex = 5.0;
    if (daily != null && daily['uv_index_max'] != null) {
      final uvList = daily['uv_index_max'] as List<dynamic>;
      if (uvList.isNotEmpty) {
        uvIndex = (uvList[0] as num).toDouble();
      }
    }

    // Merge uvIndex into the current JSON map to build model
    final mergedData = Map<String, dynamic>.from(current);
    mergedData['uv_index'] = uvIndex;

    return WeatherModel.fromJson(mergedData, cityName);
  }

  // Fetch 7-day weather forecast
  Future<List<ForecastModel>> fetchForecast(double latitude, double longitude) async {
    final forecastUri = Uri.parse(
      '${WeatherConstants.weatherBaseUrl}?latitude=$latitude&longitude=$longitude&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto',
    );

    final response = await _client.get(forecastUri);

    if (response.statusCode != 200) {
      throw Exception('Failed to retrieve forecast data');
    }

    final Map<String, dynamic> weatherData = json.decode(response.body);
    final Map<String, dynamic>? daily = weatherData['daily'] as Map<String, dynamic>?;

    if (daily == null) {
      return [];
    }

    final List<dynamic> times = daily['time'] as List<dynamic>;
    final List<dynamic> codes = daily['weather_code'] as List<dynamic>;
    final List<dynamic> maxTemps = daily['temperature_2m_max'] as List<dynamic>;

    final List<ForecastModel> forecasts = [];
    for (int i = 0; i < times.length; i++) {
      final date = DateTime.parse(times[i] as String);
      final code = (codes[i] as num?)?.toInt() ?? 0;
      final temp = (maxTemps[i] as num?)?.toDouble() ?? 0.0;

      forecasts.add(ForecastModel(
        date: date,
        temperature: temp,
        weatherDescription: WeatherConstants.getWeatherDescription(code),
        weatherIcon: WeatherConstants.getWeatherEmoji(code),
      ));
    }

    return forecasts;
  }
}
