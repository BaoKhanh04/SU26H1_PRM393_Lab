import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';
import '../screens/movie_detail_screen.dart';

class MovieCard extends StatefulWidget {
  final Movie movie;
  final bool isTablet;
  final int index;

  const MovieCard({
    super.key,
    required this.movie,
    required this.isTablet,
    this.index = 0,
  });

  @override
  State<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<MovieCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    final delay = (widget.index * 60).clamp(0, 300);
    _controller = AnimationController(
      duration: Duration(milliseconds: 300 + delay),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
            .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToDetail() {
    widget.movie.lastViewed = DateTime.now();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            MovieDetailScreen(movie: widget.movie),
        transitionsBuilder: (context, anim, secondaryAnimation, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final m = widget.movie;
    final posterH = widget.isTablet ? 88.0 : 110.0;
    final posterW = posterH * 0.67;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            _navigateToDetail();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: cs.onSurface.withValues(alpha: 0.06)),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4)),
                      ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                    ),
                    child: Image.network(
                      m.posterUrl,
                      width: posterW,
                      height: posterH,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: posterW,
                        height: posterH,
                        color: isDark
                            ? const Color(0xFF2A2A2A)
                            : Colors.grey.shade200,
                        child: Icon(Icons.movie,
                            color: isDark ? Colors.white12 : Colors.black12,
                            size: 28),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            m.title,
                            style: TextStyle(
                              color: isDark ? Colors.white : cs.onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 11,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.3)
                                      : cs.onSurface.withValues(alpha: 0.3)),
                              const SizedBox(width: 4),
                              Text(
                                '${m.year}',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.35)
                                      : cs.onSurface.withValues(alpha: 0.35),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.schedule_outlined,
                                  size: 11,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.3)
                                      : cs.onSurface.withValues(alpha: 0.3)),
                              const SizedBox(width: 3),
                              Text(
                                m.formattedDuration,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.35)
                                      : cs.onSurface.withValues(alpha: 0.35),
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.star_rounded,
                                  size: 13, color: Color(0xFFFFC107)),
                              const SizedBox(width: 3),
                              Text(
                                m.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                    color: Color(0xFFFFC107),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: m.genres.take(2).map((g) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: cs.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: cs.primary.withValues(alpha: 0.25)),
                              ),
                              child: Text(
                                g,
                                style: TextStyle(
                                    color: cs.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600),
                              ),
                            )).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => setState(() => m.isFavorite = !m.isFavorite),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          m.isFavorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(m.isFavorite),
                          color: m.isFavorite
                              ? cs.primary
                              : (isDark ? Colors.white12 : Colors.black12),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
