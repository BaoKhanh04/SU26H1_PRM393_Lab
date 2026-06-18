import 'package:flutter/material.dart';
import '../models/city_model.dart';
import '../models/forecast_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/storage_service.dart';
import '../widgets/weather_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/city_search_delegate.dart';
import 'favorite_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final StorageService _storageService = StorageService();

  late CityModel _currentCity;
  Future<WeatherModel>? _weatherFuture;
  Future<List<ForecastModel>>? _forecastFuture;
  bool _isFavorite = false;
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    // Default startup city: Da Nang
    _currentCity = CityModel(
      name: 'Da Nang',
      latitude: 16.0678,
      longitude: 108.2208,
      country: 'Vietnam',
    );
    _loadCityWeatherData(_currentCity);
  }

  void _loadCityWeatherData(CityModel city) {
    setState(() {
      _currentCity = city;
      _weatherFuture = _weatherService.fetchCurrentWeather(
        city.latitude,
        city.longitude,
        city.country.isNotEmpty ? '${city.name}, ${city.country}' : city.name,
      );
      _forecastFuture = _weatherService.fetchForecast(city.latitude, city.longitude);
    });

    _checkIfFavorite(city);

    // Simulate Notification for Extreme Heat (>35C) when app loads
    _weatherFuture!.then((weather) {
      if (_isInitialLoad) {
        _isInitialLoad = false;
        if (weather.temperature > 35.0) {
          // Delayed to ensure build is stable
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showExtremeHeatDialog(weather.temperature);
          });
        }
      }
    }).catchError((_) {});
  }

  Future<void> _checkIfFavorite(CityModel city) async {
    final fav = await _storageService.isFavorite(city);
    if (mounted) {
      setState(() {
        _isFavorite = fav;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await _storageService.removeFavoriteCity(_currentCity);
    } else {
      await _storageService.saveFavoriteCity(_currentCity);
    }
    setState(() {
      _isFavorite = !_isFavorite;
    });
  }

  void _showExtremeHeatDialog(double temp) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 10),
            Text('Weather Alert'),
          ],
        ),
        content: Text(
          'Good morning!\n\nToday is very hot (${temp.toStringAsFixed(1)}°C).\nRemember to drink water and stay hydrated.',
          style: const TextStyle(fontSize: 16, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Companion Pro'),
        actions: [
          // Theme Toggle
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: widget.onThemeToggle,
            tooltip: 'Toggle Theme',
          ),
          // Favorites Screen Navigate
          IconButton(
            icon: const Icon(Icons.star_border_rounded),
            onPressed: () async {
              final selected = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoriteScreen()),
              );
              if (selected != null && selected is CityModel) {
                _loadCityWeatherData(selected);
              }
            },
            tooltip: 'Favorite Cities',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              // Elegant Custom Search Bar
              InkWell(
                onTap: () async {
                  final selected = await showSearch<CityModel?>(
                    context: context,
                    delegate: CitySearchDelegate(),
                  );
                  if (selected != null) {
                    _loadCityWeatherData(selected);
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                      const SizedBox(width: 12),
                      Text(
                        'Search city...',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Weather Details Section (Current + 7-Day + Recommendation)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _loadCityWeatherData(_currentCity);
                  },
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Current Weather Display (FutureBuilder<WeatherModel>)
                      FutureBuilder<WeatherModel>(
                        future: _weatherFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const SizedBox(
                              height: 200,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          } else if (snapshot.hasError) {
                            return _buildErrorCard(snapshot.error.toString());
                          } else if (snapshot.hasData) {
                            final weather = snapshot.data!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Current Weather',
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    // Add to Favorites Button
                                    TextButton.icon(
                                      onPressed: _toggleFavorite,
                                      icon: Icon(
                                        _isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                        color: _isFavorite ? Colors.amber : theme.colorScheme.primary,
                                      ),
                                      label: Text(
                                        _isFavorite ? 'Favorited' : 'Favorite',
                                        style: TextStyle(
                                          color: _isFavorite ? Colors.amber[700] : theme.colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                WeatherCard(weather: weather),
                                const SizedBox(height: 12),
                                RecommendationCard(weather: weather),
                              ],
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                      const SizedBox(height: 16),

                      // 7-Day Forecast Section (FutureBuilder<List<ForecastModel>>)
                      Text(
                        '7-Day Forecast',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 170,
                        child: FutureBuilder<List<ForecastModel>>(
                          future: _forecastFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            } else if (snapshot.hasError) {
                              return Center(
                                child: Text(
                                  'Could not load forecast.',
                                  style: TextStyle(color: theme.colorScheme.error),
                                ),
                              );
                            } else if (snapshot.hasData) {
                              final forecasts = snapshot.data!;
                              if (forecasts.isEmpty) {
                                return const Center(child: Text('No forecast data.'));
                              }
                              return ListView.builder(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: forecasts.length,
                                itemBuilder: (context, index) {
                                  return ForecastCard(forecast: forecasts[index]);
                                },
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard(String errorMessage) {
    final theme = Theme.of(context);
    final cleanError = errorMessage.replaceFirst('Exception: ', '');

    return Card(
      color: theme.colorScheme.errorContainer.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: theme.colorScheme.error.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Icon(Icons.error_outline_rounded, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cleanError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _loadCityWeatherData(_currentCity),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
