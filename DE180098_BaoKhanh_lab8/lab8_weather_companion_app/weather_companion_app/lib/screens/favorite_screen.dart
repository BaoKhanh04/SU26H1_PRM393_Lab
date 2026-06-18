import 'package:flutter/material.dart';
import '../models/city_model.dart';
import '../services/storage_service.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final StorageService _storageService = StorageService();
  List<CityModel> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final list = await _storageService.getFavoriteCities();
    setState(() {
      _favorites = list;
      _isLoading = false;
    });
  }

  Future<void> _removeFavorite(CityModel city) async {
    await _storageService.removeFavoriteCity(city);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed ${city.name} from favorites'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await _storageService.saveFavoriteCity(city);
            _loadFavorites();
          },
        ),
      ),
    );
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Cities'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.star_outline_rounded,
                        size: 72,
                        color: theme.colorScheme.primary.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No favorite cities yet.',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Search and add cities from Home.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final city = _favorites[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Dismissible(
                        key: Key('${city.name}_${city.latitude}_${city.longitude}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) {
                          _removeFavorite(city);
                        },
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.location_on_rounded, color: theme.colorScheme.primary),
                          ),
                          title: Text(
                            city.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(city.country.isNotEmpty ? city.country : 'Unknown Country'),
                          trailing: IconButton(
                            icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
                            onPressed: () => _removeFavorite(city),
                            tooltip: 'Remove from favorites',
                          ),
                          onTap: () {
                            Navigator.pop(context, city);
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
