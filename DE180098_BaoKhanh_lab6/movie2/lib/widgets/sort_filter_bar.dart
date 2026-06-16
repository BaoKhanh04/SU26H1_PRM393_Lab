import 'package:flutter/material.dart';

class SortFilterBar extends StatelessWidget {
  final String selectedSort;
  final bool hasAdvancedFilters;
  final ValueChanged<String> onSortChanged;
  final VoidCallback onFilterTap;
  final int resultCount;

  const SortFilterBar({
    super.key,
    required this.selectedSort,
    required this.hasAdvancedFilters,
    required this.onSortChanged,
    required this.onFilterTap,
    required this.resultCount,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Text(
          '$resultCount result${resultCount != 1 ? 's' : ''}',
          style: TextStyle(
            color: isDark
                ? Colors.white.withValues(alpha: 0.35)
                : cs.onSurface.withValues(alpha: 0.35),
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 12),
        Icon(Icons.sort,
            color: isDark
                ? Colors.white.withValues(alpha: 0.35)
                : cs.onSurface.withValues(alpha: 0.35),
            size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: DropdownButton<String>(
            value: selectedSort,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor:
                isDark ? const Color(0xFF2A2A2A) : Colors.white,
            style: TextStyle(
              color: isDark ? Colors.white : cs.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            icon: Icon(Icons.keyboard_arrow_down,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.35)
                    : cs.onSurface.withValues(alpha: 0.35),
                size: 18),
            items: const [
              DropdownMenuItem(value: 'A-Z', child: Text('A–Z')),
              DropdownMenuItem(value: 'Z-A', child: Text('Z–A')),
              DropdownMenuItem(value: 'YearAsc', child: Text('Year ↑')),
              DropdownMenuItem(value: 'YearDesc', child: Text('Year ↓')),
              DropdownMenuItem(value: 'RatingAsc', child: Text('Rating ↑')),
              DropdownMenuItem(value: 'RatingDesc', child: Text('Rating ↓')),
            ],
            onChanged: (v) {
              if (v != null) onSortChanged(v);
            },
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onFilterTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: hasAdvancedFilters
                  ? cs.primary.withValues(alpha: 0.15)
                  : (isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFEEEEEE)),
              borderRadius: BorderRadius.circular(10),
              border: hasAdvancedFilters
                  ? Border.all(color: cs.primary.withValues(alpha: 0.4))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.tune,
                  size: 16,
                  color: hasAdvancedFilters
                      ? cs.primary
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.5)
                          : cs.onSurface.withValues(alpha: 0.5)),
                ),
                if (hasAdvancedFilters) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: cs.primary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text('!',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
