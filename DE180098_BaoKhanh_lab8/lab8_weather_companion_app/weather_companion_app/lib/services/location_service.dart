import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_model.dart';
import '../utils/constants.dart';

class LocationService {
  final http.Client _client;

  LocationService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<CityModel>> searchCities(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return [];
    }

    final geocodeUri = Uri.parse(
      '${WeatherConstants.geocodingBaseUrl}?name=${Uri.encodeComponent(trimmedQuery)}&count=5&language=en&format=json',
    );

    final response = await _client.get(geocodeUri);

    if (response.statusCode != 200) {
      throw Exception('Failed to search city location');
    }

    final Map<String, dynamic> data = json.decode(response.body);
    final List<dynamic>? results = data['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) {
      return [];
    }

    return results.map((item) => CityModel.fromJson(item as Map<String, dynamic>)).toList();
  }
}
