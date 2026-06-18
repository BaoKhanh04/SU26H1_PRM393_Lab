import '../utils/constants.dart';

class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final double windSpeed;
  final int humidity;
  final String weatherDescription;
  final int weatherCode;
  final double pressure;
  final double visibility;
  final double uvIndex;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.windSpeed,
    required this.humidity,
    required this.weatherDescription,
    required this.weatherCode,
    required this.pressure,
    required this.visibility,
    required this.uvIndex,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json, String cityName) {
    final int code = (json['weather_code'] as num?)?.toInt() ?? 0;
    
    return WeatherModel(
      cityName: cityName,
      temperature: (json['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (json['apparent_temperature'] as num?)?.toDouble() ?? 0.0,
      windSpeed: (json['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      weatherDescription: WeatherConstants.getWeatherDescription(code),
      weatherCode: code,
      pressure: (json['surface_pressure'] as num?)?.toDouble() ?? 1013.25,
      visibility: (json['visibility'] as num?)?.toDouble() ?? 10000.0,
      uvIndex: (json['uv_index'] as num?)?.toDouble() ?? 5.0,
    );
  }
}
