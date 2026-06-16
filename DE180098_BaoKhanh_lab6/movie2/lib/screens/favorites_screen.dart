import 'package:flutter/material.dart';
import '../data/movie_data.dart';
import '../widgets/widgets.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favs = allMovies.where((m) => m.isFavorite).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CINESCOPE',
                  style: TextStyle(
                    color: cs.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Favorites',
                  style: TextStyle(
                    color: isDark ? Colors.white : cs.onSurface,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (favs.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${favs.length} movie${favs.length != 1 ? 's' : ''} saved',
                    style: TextStyle(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.35)
                          : cs.onSurface.withValues(alpha: 0.35),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: favs.isEmpty
                ? _FavoritesEmpty(isDark: isDark)
                : LayoutBuilder(
                    builder: (ctx, c) {
                      final isTablet = c.maxWidth >= 800;
                      if (isTablet) {
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2.8,
                          ),
                          itemCount: favs.length,
                          itemBuilder: (_, i) => MovieCard(
                              movie: favs[i], isTablet: true, index: i),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: favs.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => MovieCard(
                            movie: favs[i], isTablet: false, index: i),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FavoritesEmpty extends StatelessWidget {
  final bool isDark;
  const _FavoritesEmpty({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border,
                size: 64,
                color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08)),
            const SizedBox(height: 16),
            Text(
              'No favorites yet',
              style: TextStyle(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.5)
                    : cs.onSurface.withValues(alpha: 0.5),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap the heart icon on any movie to save it here',
              style: TextStyle(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.2)
                    : cs.onSurface.withValues(alpha: 0.3),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
