import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class StatsDashboard extends StatelessWidget {
  final int totalMovies;
  final int displayedMovies;
  final int selectedGenres;
  final int favoriteCount;

  const StatsDashboard({
    super.key,
    required this.totalMovies,
    required this.displayedMovies,
    required this.selectedGenres,
    required this.favoriteCount,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final items = [
      StatItem(
          label: 'Total',
          value: '$totalMovies',
          icon: Icons.movie,
          color: cs.primary),
      StatItem(
          label: 'Showing',
          value: '$displayedMovies',
          icon: Icons.visibility,
          color: Colors.teal),
      StatItem(
          label: 'Favorites',
          value: '$favoriteCount',
          icon: Icons.favorite,
          color: AppColors.secondary),
      StatItem(
          label: 'Genres',
          value: '$selectedGenres',
          icon: Icons.category,
          color: Colors.purple),
    ];

    return LayoutBuilder(
      builder: (ctx, constraints) {
        if (constraints.maxWidth >= 500) {
          return Row(
            children: items.map((item) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _StatCard(item: item, compact: false),
                ),
              );
            }).toList(),
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _StatCard(item: item, compact: true),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final StatItem item;
  final bool compact;

  const _StatCard({required this.item, required this.compact});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: compact ? 8 : 12,
        horizontal: compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.06)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2)),
              ],
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, color: item.color, size: 14),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.value,
                style: TextStyle(
                  color: isDark ? Colors.white : cs.onSurface,
                  fontSize: compact ? 15 : 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                item.label,
                style: TextStyle(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.35)
                      : cs.onSurface.withValues(alpha: 0.35),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
