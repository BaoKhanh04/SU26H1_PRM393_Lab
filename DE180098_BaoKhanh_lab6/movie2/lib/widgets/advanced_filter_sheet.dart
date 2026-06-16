import 'package:flutter/material.dart';

class AdvancedFilterSheet extends StatefulWidget {
  final double minRating;
  final int? minYear;
  final int? maxYear;
  final void Function(double rating, int? y1, int? y2) onApply;

  const AdvancedFilterSheet({
    super.key,
    required this.minRating,
    required this.minYear,
    required this.maxYear,
    required this.onApply,
  });

  @override
  State<AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<AdvancedFilterSheet> {
  late double _minRating;
  late TextEditingController _minYearCtrl;
  late TextEditingController _maxYearCtrl;

  @override
  void initState() {
    super.initState();
    _minRating = widget.minRating;
    _minYearCtrl =
        TextEditingController(text: widget.minYear?.toString() ?? '');
    _maxYearCtrl =
        TextEditingController(text: widget.maxYear?.toString() ?? '');
  }

  @override
  void dispose() {
    _minYearCtrl.dispose();
    _maxYearCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mediaQuery = MediaQuery.of(context);

    return Container(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  'Advanced Filters',
                  style: TextStyle(
                    color: isDark ? Colors.white : cs.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Minimum Rating: ${_minRating.toStringAsFixed(1)}',
              style: TextStyle(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.7)
                    : cs.onSurface.withValues(alpha: 0.7),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Slider(
              value: _minRating,
              min: 0,
              max: 10,
              divisions: 20,
              label: _minRating.toStringAsFixed(1),
              activeColor: cs.primary,
              onChanged: (v) => setState(() => _minRating = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0',
                    style: TextStyle(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.25)
                            : cs.onSurface.withValues(alpha: 0.25),
                        fontSize: 11)),
                Text('10',
                    style: TextStyle(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.25)
                            : cs.onSurface.withValues(alpha: 0.25),
                        fontSize: 11)),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Year Range',
              style: TextStyle(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.7)
                    : cs.onSurface.withValues(alpha: 0.7),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minYearCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                        color: isDark ? Colors.white : cs.onSurface),
                    decoration: InputDecoration(
                      labelText: 'From',
                      labelStyle: TextStyle(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.35)
                              : cs.onSurface.withValues(alpha: 0.35)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : cs.onSurface.withValues(alpha: 0.1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: cs.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxYearCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                        color: isDark ? Colors.white : cs.onSurface),
                    decoration: InputDecoration(
                      labelText: 'To',
                      labelStyle: TextStyle(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.35)
                              : cs.onSurface.withValues(alpha: 0.35)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : cs.onSurface.withValues(alpha: 0.1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: cs.primary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _minRating = 0;
                        _minYearCtrl.clear();
                        _maxYearCtrl.clear();
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isDark ? Colors.white : cs.onSurface,
                      side: BorderSide(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : cs.onSurface.withValues(alpha: 0.15)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(
                        _minRating,
                        int.tryParse(_minYearCtrl.text),
                        int.tryParse(_maxYearCtrl.text),
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
