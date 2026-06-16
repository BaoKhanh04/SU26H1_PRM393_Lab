import 'package:flutter/material.dart';
import '../data/movie_data.dart';
import '../models/movie.dart';
import '../widgets/widgets.dart';

class GenreScreen extends StatefulWidget {
  const GenreScreen({super.key});

  @override
  State<GenreScreen> createState() => _GenreScreenState();
}

class _GenreScreenState extends State<GenreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _selectedGenres = {};
  String _selectedSort = 'RatingDesc';
  double _minRating = 0;
  int? _minYear;
  int? _maxYear;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Movie> get _visibleMovies {
    List<Movie> result = List.from(allMovies);

    if (_searchQuery.isNotEmpty) {
      result = result
          .where((m) =>
              m.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_selectedGenres.isNotEmpty) {
      result = result
          .where((m) => m.genres.any((g) => _selectedGenres.contains(g)))
          .toList();
    }

    if (_minRating > 0) {
      result = result.where((m) => m.rating >= _minRating).toList();
    }
    if (_minYear != null) {
      result = result.where((m) => m.year >= _minYear!).toList();
    }
    if (_maxYear != null) {
      result = result.where((m) => m.year <= _maxYear!).toList();
    }

    switch (_selectedSort) {
      case 'A-Z':
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Z-A':
        result.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'YearAsc':
        result.sort((a, b) => a.year.compareTo(b.year));
        break;
      case 'YearDesc':
        result.sort((a, b) => b.year.compareTo(a.year));
        break;
      case 'RatingAsc':
        result.sort((a, b) => a.rating.compareTo(b.rating));
        break;
      case 'RatingDesc':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return result;
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedGenres = {};
      _selectedSort = 'RatingDesc';
      _minRating = 0;
      _minYear = null;
      _maxYear = null;
      _searchController.clear();
    });
  }

  bool get _hasAdvancedFilters =>
      _minRating > 0 || _minYear != null || _maxYear != null;

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty || _selectedGenres.isNotEmpty || _hasAdvancedFilters;

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AdvancedFilterSheet(
        minRating: _minRating,
        minYear: _minYear,
        maxYear: _maxYear,
        onApply: (r, y1, y2) {
          setState(() {
            _minRating = r;
            _minYear = y1;
            _maxYear = y2;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final movies = _visibleMovies;
    final favCount = allMovies.where((m) => m.isFavorite).length;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 800;
          final isWideTablet = constraints.maxWidth >= 1200;

          return CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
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
                              'Find a Movie',
                              style: TextStyle(
                                color: isDark ? Colors.white : cs.onSurface,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_hasActiveFilters)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.clear_all, size: 18),
                          label: const Text('Clear'),
                          style: TextButton.styleFrom(
                            foregroundColor: cs.primary,
                            textStyle: const TextStyle(fontSize: 13),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Trending Carousel
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
                  child: TrendingCarousel(movies: trendingMovies),
                ),
              ),

              // Stats Dashboard
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: StatsDashboard(
                    totalMovies: allMovies.length,
                    displayedMovies: movies.length,
                    selectedGenres: _selectedGenres.length,
                    favoriteCount: favCount,
                  ),
                ),
              ),

              // Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: AnimatedSearchBar(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    onClear: () =>
                        setState(() {
                          _searchQuery = '';
                          _searchController.clear();
                        }),
                  ),
                ),
              ),

              // Genre Chips
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: GenreChipSection(
                    selectedGenres: _selectedGenres,
                    onToggle: (genre) {
                      setState(() {
                        if (_selectedGenres.contains(genre)) {
                          _selectedGenres.remove(genre);
                        } else {
                          _selectedGenres.add(genre);
                        }
                      });
                    },
                  ),
                ),
              ),

              // Sort + Filter Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: SortFilterBar(
                    selectedSort: _selectedSort,
                    hasAdvancedFilters: _hasAdvancedFilters,
                    onSortChanged: (v) => setState(() => _selectedSort = v),
                    onFilterTap: _openFilterSheet,
                    resultCount: movies.length,
                  ),
                ),
              ),

              // Movie List / Grid
              if (movies.isEmpty)
                SliverFillRemaining(
                  child: EmptyState(onClear: _clearFilters),
                )
              else if (isWideTablet)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.6,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => MovieCard(
                          movie: movies[i], isTablet: true, index: i),
                      childCount: movies.length,
                    ),
                  ),
                )
              else if (isTablet)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => MovieCard(
                          movie: movies[i], isTablet: true, index: i),
                      childCount: movies.length,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MovieCard(
                            movie: movies[i], isTablet: false, index: i),
                      ),
                      childCount: movies.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
