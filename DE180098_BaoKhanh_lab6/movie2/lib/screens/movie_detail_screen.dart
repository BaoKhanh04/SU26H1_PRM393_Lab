import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final m = widget.movie;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor:
                  isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              leading: IconButton(
                icon: Icon(Icons.arrow_back,
                    color: isDark ? Colors.white : cs.onSurface),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      m.posterUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: isDark
                            ? AppColors.cardDark
                            : Colors.grey.shade300,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            isDark
                                ? AppColors.surfaceDark
                                : AppColors.surfaceLight,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 60,
                      child: Text(
                        m.title,
                        style: TextStyle(
                          color: isDark ? Colors.white : cs.onSurface,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    m.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color:
                        m.isFavorite ? cs.primary : (isDark ? Colors.white : cs.onSurface),
                  ),
                  onPressed: () => setState(() => m.isFavorite = !m.isFavorite),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      MetaBadge(
                          icon: Icons.calendar_today_outlined,
                          label: '${m.year}',
                          isDark: isDark),
                      MetaBadge(
                          icon: Icons.schedule_outlined,
                          label: m.formattedDuration,
                          isDark: isDark),
                      MetaBadge(
                          icon: Icons.star_rounded,
                          label: m.rating.toStringAsFixed(1),
                          color: AppColors.gold,
                          isDark: isDark),
                      ...m.genres
                          .map((g) => GenreTag(genre: g, isDark: isDark)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  StarRatingDisplay(rating: m.rating),
                  const SizedBox(height: 6),
                  Text(
                    '${m.rating}/10 · IMDb-style rating',
                    style: TextStyle(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.3)
                          : cs.onSurface.withValues(alpha: 0.3),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'OVERVIEW',
                    style: TextStyle(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.4)
                          : cs.onSurface.withValues(alpha: 0.4),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    m.description,
                    style: TextStyle(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.8)
                          : cs.onSurface.withValues(alpha: 0.75),
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          setState(() => m.isFavorite = !m.isFavorite),
                      icon: Icon(
                          m.isFavorite ? Icons.favorite : Icons.favorite_border),
                      label: Text(m.isFavorite
                          ? 'Remove from Favorites'
                          : 'Add to Favorites'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            m.isFavorite ? const Color(0xFF2A2A2A) : cs.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
