class ForecastModel {
  final DateTime date;
  final double temperature;
  final String weatherDescription;
  final String weatherIcon;

  ForecastModel({
    required this.date,
    required this.temperature,
    required this.weatherDescription,
    required this.weatherIcon,
  });
}
