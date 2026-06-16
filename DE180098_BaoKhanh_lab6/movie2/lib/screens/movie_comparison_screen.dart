import 'package:flutter/material.dart';
import '../data/movie_data.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';

class MovieComparisonScreen extends StatefulWidget {
  const MovieComparisonScreen({super.key});

  @override
  State<MovieComparisonScreen> createState() => _MovieComparisonScreenState();
}

class _MovieComparisonScreenState extends State<MovieComparisonScreen> {
  Movie? _movieA;
  Movie? _movieB;

  void _pickMovie(bool isA) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _MoviePickerSheet(
        onPick: (movie) {
          setState(() {
            if (isA) {
              _movieA = movie;
            } else {
              _movieB = movie;
            }
          });
        },
      ),
    );
  }

  void _clearComparison() {
    setState(() {
      _movieA = null;
      _movieB = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canCompare = _movieA != null && _movieB != null;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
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
                            'Compare Movies',
                            style: TextStyle(
                              color: isDark ? Colors.white : cs.onSurface,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canCompare)
                      TextButton.icon(
                        onPressed: _clearComparison,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Reset'),
                        style: TextButton.styleFrom(
                          foregroundColor: cs.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Movie selection cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _MovieSlot(
                        label: 'Movie A',
                        movie: _movieA,
                        onTap: () => _pickMovie(true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      margin: const EdgeInsets.only(top: 60),
                      child: Icon(
                        Icons.compare_arrows,
                        color: cs.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MovieSlot(
                        label: 'Movie B',
                        movie: _movieB,
                        onTap: () => _pickMovie(false),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // VS divider
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Center(
                  child: Text(
                    canCompare ? 'VS' : 'Select two movies to compare',
                    style: TextStyle(
                      color: canCompare ? cs.primary : (isDark ? Colors.white30 : cs.onSurface.withValues(alpha: 0.3)),
                      fontSize: canCompare ? 18 : 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),

            // Comparison content
            if (canCompare)
              SliverToBoxAdapter(
                child: _ComparisonTable(movieA: _movieA!, movieB: _movieB!),
              )
            else
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.compare,
                          size: 64,
                          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Choose two movies above',
                          style: TextStyle(
                            color: isDark ? const Color(0x80FFFFFF) : cs.onSurface.withValues(alpha: 0.4),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MovieSlot extends StatelessWidget {
  final String label;
  final Movie? movie;
  final VoidCallback onTap;

  const _MovieSlot({
    required this.label,
    required this.movie,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: movie != null
                    ? cs.primary.withValues(alpha: 0.5)
                    : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200),
                width: movie != null ? 2 : 1,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            ),
            child: movie != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          movie!.posterUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: AppColors.cardDark),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.8),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: Text(
                            movie!.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        size: 32,
                        color: isDark ? Colors.white24 : Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to select',
                        style: TextStyle(
                          color: isDark ? Colors.white30 : Colors.grey.shade400,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isDark ? const Color(0x80FFFFFF) : cs.onSurface.withValues(alpha: 0.5),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  final Movie movieA;
  final Movie movieB;

  const _ComparisonTable({required this.movieA, required this.movieB});

  @override
  Widget build(BuildContext context) {
    final rows = [
      _CompareRow(
        label: 'Rating',
        aValue: movieA.rating.toStringAsFixed(1),
        bValue: movieB.rating.toStringAsFixed(1),
        aIcon: Icons.star_rounded,
        bIcon: Icons.star_rounded,
        aColor: AppColors.gold,
        bColor: AppColors.gold,
        highlightHigher: true,
        aHigher: movieA.rating > movieB.rating,
      ),
      _CompareRow(
        label: 'Year',
        aValue: '${movieA.year}',
        bValue: '${movieB.year}',
        aIcon: Icons.calendar_today_outlined,
        bIcon: Icons.calendar_today_outlined,
        highlightHigher: false,
        aHigher: movieA.year > movieB.year,
      ),
      _CompareRow(
        label: 'Duration',
        aValue: movieA.formattedDuration,
        bValue: movieB.formattedDuration,
        aIcon: Icons.schedule_outlined,
        bIcon: Icons.schedule_outlined,
        highlightHigher: false,
        aHigher: movieA.durationMinutes > movieB.durationMinutes,
      ),
      _CompareRow(
        label: 'Genres',
        aValue: movieA.genres.join(', '),
        bValue: movieB.genres.join(', '),
        isMultiLine: true,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: rows,
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  final String label;
  final String aValue;
  final String bValue;
  final IconData? aIcon;
  final IconData? bIcon;
  final Color? aColor;
  final Color? bColor;
  final bool highlightHigher;
  final bool aHigher;
  final bool isMultiLine;

  const _CompareRow({
    required this.label,
    required this.aValue,
    required this.bValue,
    this.aIcon,
    this.bIcon,
    this.aColor,
    this.bColor,
    this.highlightHigher = false,
    this.aHigher = false,
    this.isMultiLine = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark ? Colors.white : cs.onSurface;

    final aColorFinal = highlightHigher && aHigher
        ? AppColors.gold
        : (aColor ?? defaultColor);
    final bColorFinal = highlightHigher && !aHigher
        ? AppColors.gold
        : (bColor ?? defaultColor);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: isDark ? const Color(0x66FFFFFF) : cs.onSurface.withValues(alpha: 0.4),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (aIcon != null) ...[
                      Row(
                        children: [
                          Icon(aIcon, size: 16, color: aColorFinal),
                          const SizedBox(width: 4),
                          if (highlightHigher && aHigher)
                            const Icon(Icons.arrow_upward,
                                size: 14, color: AppColors.gold),
                        ],
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      aValue,
                      style: TextStyle(
                        color: aColorFinal,
                        fontSize: isMultiLine ? 13 : 16,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: isMultiLine ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: isMultiLine ? 40 : 28,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (bIcon != null) ...[
                        Row(
                          children: [
                            Icon(bIcon, size: 16, color: bColorFinal),
                            const SizedBox(width: 4),
                            if (highlightHigher && !aHigher)
                              const Icon(Icons.arrow_upward,
                                  size: 14, color: AppColors.gold),
                          ],
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        bValue,
                        style: TextStyle(
                          color: bColorFinal,
                          fontSize: isMultiLine ? 13 : 16,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: isMultiLine ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoviePickerSheet extends StatefulWidget {
  final void Function(Movie) onPick;

  const _MoviePickerSheet({required this.onPick});

  @override
  State<_MoviePickerSheet> createState() => _MoviePickerSheetState();
}

class _MoviePickerSheetState extends State<_MoviePickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Movie> get _filtered {
    if (_query.isEmpty) return allMovies;
    return allMovies
        .where((m) => m.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select a Movie',
                  style: TextStyle(
                    color: isDark ? Colors.white : cs.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  style: TextStyle(color: isDark ? Colors.white : cs.onSurface),
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search by title…',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white30 : cs.onSurface.withValues(alpha: 0.3),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.white38 : Colors.grey.shade400,
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF303030) : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: _filtered.length,
              itemBuilder: (ctx, i) {
                final m = _filtered[i];
                return ListTile(
                  onTap: () {
                    widget.onPick(m);
                    Navigator.pop(context);
                  },
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      m.posterUrl,
                      width: 40,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(width: 40, height: 60, color: AppColors.cardDark),
                    ),
                  ),
                  title: Text(
                    m.title,
                    style: TextStyle(
                      color: isDark ? Colors.white : cs.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    '${m.year} · ${m.formattedDuration} · ${m.rating}',
                    style: TextStyle(
                      color: isDark ? Colors.white38 : cs.onSurface.withValues(alpha: 0.4),
                      fontSize: 12,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: isDark ? Colors.white24 : Colors.grey.shade300,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
