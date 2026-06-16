import 'package:flutter/material.dart';
import '../data/movie_data.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favCount = allMovies.where((m) => m.isFavorite).length;
    final recentlyViewed = allMovies.where((m) => m.lastViewed != null).length;

    final topGenres = <String, int>{};
    for (final m in allMovies) {
      for (final g in m.genres) {
        topGenres[g] = (topGenres[g] ?? 0) + 1;
      }
    }
    final sortedGenres = topGenres.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topRated = List<Movie>.from(allMovies)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final top5 = topRated.take(5).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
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
              'Dashboard',
              style: TextStyle(
                color: isDark ? Colors.white : cs.onSurface,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 24),

            // Stats grid
            _StatsGrid(
              favCount: favCount,
              recentlyViewed: recentlyViewed,
              isDark: isDark,
            ),
            const SizedBox(height: 24),

            // Top Rated Movies
            _SectionLabel(label: 'TOP RATED', isDark: isDark),
            const SizedBox(height: 12),
            ...top5.asMap().entries.map((e) => _TopRatedRow(
                  rank: e.key + 1,
                  movie: e.value,
                  isDark: isDark,
                )),

            const SizedBox(height: 24),

            // Genre Distribution
            _SectionLabel(label: 'GENRE DISTRIBUTION', isDark: isDark),
            const SizedBox(height: 12),
            ...sortedGenres.take(8).map((e) {
              final pct = e.value / allMovies.length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.key,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.7)
                                : cs.onSurface.withValues(alpha: 0.7),
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${e.value} movies',
                          style: TextStyle(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.2)
                                : cs.onSurface.withValues(alpha: 0.25),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : cs.onSurface.withValues(alpha: 0.06),
                        valueColor: AlwaysStoppedAnimation(cs.primary),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final int favCount;
  final int recentlyViewed;
  final bool isDark;

  const _StatsGrid({
    required this.favCount,
    required this.recentlyViewed,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isWide = constraints.maxWidth >= 500;

        if (isWide) {
          return Row(
            children: [
              Expanded(child: _StatCard(label: 'Movies', value: '${allMovies.length}', icon: Icons.movie, color: cs.primary, isDark: isDark)),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'Favorites', value: '$favCount', icon: Icons.favorite, color: AppColors.secondary, isDark: isDark)),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'Viewed', value: '$recentlyViewed', icon: Icons.visibility, color: Colors.teal, isDark: isDark)),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'Genres', value: '${allGenres.length}', icon: Icons.category, color: Colors.purple, isDark: isDark)),
            ],
          );
        }

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: (constraints.maxWidth - 10) / 2,
              child: _StatCard(label: 'Movies', value: '${allMovies.length}', icon: Icons.movie, color: cs.primary, isDark: isDark),
            ),
            SizedBox(
              width: (constraints.maxWidth - 10) / 2,
              child: _StatCard(label: 'Favorites', value: '$favCount', icon: Icons.favorite, color: AppColors.secondary, isDark: isDark),
            ),
            SizedBox(
              width: (constraints.maxWidth - 10) / 2,
              child: _StatCard(label: 'Viewed', value: '$recentlyViewed', icon: Icons.visibility, color: Colors.teal, isDark: isDark),
            ),
            SizedBox(
              width: (constraints.maxWidth - 10) / 2,
              child: _StatCard(label: 'Genres', value: '${allGenres.length}', icon: Icons.category, color: Colors.purple, isDark: isDark),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.06)),
        boxShadow: isDark
            ? null
            : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : cs.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.3)
                  : cs.onSurface.withValues(alpha: 0.3),
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;

  const _SectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: isDark
            ? Colors.white.withValues(alpha: 0.4)
            : Colors.grey.withValues(alpha: 0.6),
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _TopRatedRow extends StatelessWidget {
  final int rank;
  final Movie movie;
  final bool isDark;

  const _TopRatedRow({
    required this.rank,
    required this.movie,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: rank <= 3
                  ? AppColors.gold.withValues(alpha: 0.15)
                  : (isDark ? AppColors.chipDark : Colors.grey.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              '#$rank',
              style: TextStyle(
                color: rank <= 3
                    ? AppColors.gold
                    : (isDark ? Colors.white.withValues(alpha: 0.35) : Colors.grey),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              movie.title,
              style: TextStyle(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.7)
                    : Colors.grey.shade700,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 14),
          const SizedBox(width: 3),
          Text(
            movie.rating.toStringAsFixed(1),
            style: const TextStyle(
              color: Color(0xFFFFC107),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
