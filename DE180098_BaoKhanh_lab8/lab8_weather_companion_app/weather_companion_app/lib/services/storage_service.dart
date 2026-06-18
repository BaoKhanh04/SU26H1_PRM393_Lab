import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/city_model.dart';

class StorageService {
  static const String _favoritesKey = 'favorite_cities';
  static const String _themeKey = 'app_theme_mode';

  // Save Favorite City
  Future<void> saveFavoriteCity(CityModel city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteCities();
    
    // Avoid duplicates based on name and coords
    final exists = favorites.any((c) => 
      c.name.toLowerCase() == city.name.toLowerCase() && 
      (c.latitude - city.latitude).abs() < 0.01 && 
      (c.longitude - city.longitude).abs() < 0.01
    );

    if (!exists) {
      favorites.add(city);
      final jsonList = favorites.map((c) => json.encode(c.toJson())).toList();
      await prefs.setStringList(_favoritesKey, jsonList);
    }
  }

  // Remove Favorite City
  Future<void> removeFavoriteCity(CityModel city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteCities();
    
    favorites.removeWhere((c) => 
      c.name.toLowerCase() == city.name.toLowerCase() && 
      (c.latitude - city.latitude).abs() < 0.01 && 
      (c.longitude - city.longitude).abs() < 0.01
    );
    
    final jsonList = favorites.map((c) => json.encode(c.toJson())).toList();
    await prefs.setStringList(_favoritesKey, jsonList);
  }

  // Get Favorite Cities
  Future<List<CityModel>> getFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = prefs.getStringList(_favoritesKey);
    if (stringList == null) return [];
    
    try {
      return stringList.map((s) => CityModel.fromJson(json.decode(s) as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  // Check if a city is in favorites
  Future<bool> isFavorite(CityModel city) async {
    final favorites = await getFavoriteCities();
    return favorites.any((c) => 
      c.name.toLowerCase() == city.name.toLowerCase() && 
      (c.latitude - city.latitude).abs() < 0.01 && 
      (c.longitude - city.longitude).abs() < 0.01
    );
  }

  // Get and Save Theme setting
  Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }
}
