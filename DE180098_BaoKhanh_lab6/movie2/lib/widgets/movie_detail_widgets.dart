import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MetaBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final bool isDark;

  const MetaBadge({
    super.key,
    required this.icon,
    required this.label,
    this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? (isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class GenreTag extends StatelessWidget {
  final String genre;
  final bool isDark;

  const GenreTag({super.key, required this.genre, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
      ),
      child: Text(genre,
          style: TextStyle(
              color: cs.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13)),
    );
  }
}

class StarRatingDisplay extends StatelessWidget {
  final double rating;

  const StarRatingDisplay({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(10, (i) => Icon(
        Icons.star_rounded,
        size: 22,
        color: i < rating.round()
            ? AppColors.gold
            : Colors.grey.withValues(alpha: 0.15),
      )),
    );
  }
}
