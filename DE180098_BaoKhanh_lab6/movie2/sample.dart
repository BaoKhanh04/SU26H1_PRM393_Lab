import 'package:flutter/material.dart';

void main() {
  runApp(const ResponsiveMovieApp());
}

// ─── Model ───────────────────────────────────────────────────────────────────

class Movie {
  final String title;
  final int year;
  final List<String> genres;
  final String posterUrl;
  final double rating;
  final String description;
  bool isFavorite;

  Movie({
    required this.title,
    required this.year,
    required this.genres,
    required this.posterUrl,
    required this.rating,
    required this.description,
    this.isFavorite = false,
  });
}

// ─── Sample Data ─────────────────────────────────────────────────────────────

final List<Movie> allMovies = [
  Movie(
    title: 'Inception',
    year: 2010,
    genres: ['Action', 'Sci-Fi', 'Thriller'],
    posterUrl: 'https://picsum.photos/seed/inception/200/300',
    rating: 8.8,
    description: 'A thief who steals corporate secrets through dream-sharing technology.',
  ),
  Movie(
    title: 'The Dark Knight',
    year: 2008,
    genres: ['Action', 'Drama', 'Thriller'],
    posterUrl: 'https://picsum.photos/seed/darkknight/200/300',
    rating: 9.0,
    description: 'Batman faces the Joker, a criminal mastermind who plunges Gotham into chaos.',
  ),
  Movie(
    title: 'Interstellar',
    year: 2014,
    genres: ['Sci-Fi', 'Drama', 'Adventure'],
    posterUrl: 'https://picsum.photos/seed/interstellar/200/300',
    rating: 8.6,
    description: "A team of explorers travel through a wormhole in space to ensure humanity's survival.",
  ),
  Movie(
    title: 'The Grand Budapest Hotel',
    year: 2014,
    genres: ['Comedy', 'Drama', 'Adventure'],
    posterUrl: 'https://picsum.photos/seed/budapest/200/300',
    rating: 8.1,
    description: 'The adventures of Gustave H, a legendary concierge at a famous European hotel.',
  ),
  Movie(
    title: 'Parasite',
    year: 2019,
    genres: ['Drama', 'Thriller', 'Comedy'],
    posterUrl: 'https://picsum.photos/seed/parasite/200/300',
    rating: 8.5,
    description: 'Greed and class discrimination threaten the symbiotic relationship between two families.',
  ),
  Movie(
    title: 'Mad Max: Fury Road',
    year: 2015,
    genres: ['Action', 'Adventure', 'Sci-Fi'],
    posterUrl: 'https://picsum.photos/seed/madmax/200/300',
    rating: 8.1,
    description: 'In a post-apocalyptic wasteland, a woman rebels against a tyrannical ruler.',
  ),
  Movie(
    title: 'La La Land',
    year: 2016,
    genres: ['Romance', 'Drama', 'Comedy'],
    posterUrl: 'https://picsum.photos/seed/lalaland/200/300',
    rating: 8.0,
    description: 'A jazz musician and an aspiring actress fall in love in Los Angeles.',
  ),
  Movie(
    title: 'Get Out',
    year: 2017,
    genres: ['Horror', 'Thriller', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/getout/200/300',
    rating: 7.7,
    description: 'A young Black man visits his white girlfriend\'s family estate and uncovers a disturbing secret.',
  ),
  Movie(
    title: 'Avengers: Endgame',
    year: 2019,
    genres: ['Action', 'Sci-Fi', 'Adventure'],
    posterUrl: 'https://picsum.photos/seed/endgame/200/300',
    rating: 8.4,
    description: 'The Avengers assemble once more to reverse Thanos\' actions and restore order.',
  ),
  Movie(
    title: 'Dune',
    year: 2021,
    genres: ['Sci-Fi', 'Adventure', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/dune2021/200/300',
    rating: 8.0,
    description: "A noble family becomes embroiled in a war for control of the galaxy's most valuable asset.",
  ),
  Movie(
    title: 'Everything Everywhere All at Once',
    year: 2022,
    genres: ['Comedy', 'Sci-Fi', 'Action'],
    posterUrl: 'https://picsum.photos/seed/eeaao/200/300',
    rating: 8.0,
    description: 'An aging Chinese immigrant is swept up in an insane adventure across the multiverse.',
  ),
  Movie(
    title: 'The Notebook',
    year: 2004,
    genres: ['Romance', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/notebook/200/300',
    rating: 7.8,
    description: 'A poor yet passionate young man falls in love with a rich girl.',
  ),
];

const List<String> allGenres = [
  'Action', 'Drama', 'Comedy', 'Sci-Fi', 'Thriller',
  'Romance', 'Adventure', 'Horror',
];

// ─── App ─────────────────────────────────────────────────────────────────────

class ResponsiveMovieApp extends StatelessWidget {
  const ResponsiveMovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineScope',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE50914),
          brightness: Brightness.dark,
        ).copyWith(
          surface: const Color(0xFF0F0F0F),
          surfaceContainerHighest: const Color(0xFF1A1A1A),
          primary: const Color(0xFFE50914),
          secondary: const Color(0xFFFF6B35),
          onSurface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        fontFamily: 'sans-serif',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F0F0F),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFF2A2A2A),
          selectedColor: const Color(0xFFE50914),
          labelStyle: const TextStyle(color: Colors.white, fontSize: 13),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: const MainShell(),
    );
  }
}

// ─── Main Shell with Bottom Navigation ──────────────────────────────────────

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const GenreScreen(),
    const FavoritesScreen(),
    const SearchScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08), width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            backgroundColor: const Color(0xFF1A1A1A),
            indicatorColor: cs.primary.withOpacity(0.15),
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.movie_outlined, color: Colors.white54),
                selectedIcon: Icon(Icons.movie, color: cs.primary),
                label: 'Browse',
              ),
              NavigationDestination(
                icon: const Icon(Icons.favorite_border, color: Colors.white54),
                selectedIcon: Icon(Icons.favorite, color: cs.primary),
                label: 'Favorites',
              ),
              NavigationDestination(
                icon: const Icon(Icons.search_outlined, color: Colors.white54),
                selectedIcon: Icon(Icons.search, color: cs.primary),
                label: 'Search',
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline, color: Colors.white54),
                selectedIcon: Icon(Icons.person, color: cs.primary),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Genre Browse Screen (Lab 6 core) ───────────────────────────────────────

class GenreScreen extends StatefulWidget {
  const GenreScreen({super.key});

  @override
  State<GenreScreen> createState() => _GenreScreenState();
}

class _GenreScreenState extends State<GenreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';
  Set<String> selectedGenres = {};
  String selectedSort = 'Rating';

  final List<String> sortOptions = ['A–Z', 'Z–A', 'Year', 'Rating'];

  List<Movie> get visibleMovies {
    List<Movie> result = List.from(allMovies);

    // Filter by search
    if (searchQuery.isNotEmpty) {
      result = result
          .where((m) => m.title.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }

    // Filter by genres
    if (selectedGenres.isNotEmpty) {
      result = result
          .where((m) => m.genres.any((g) => selectedGenres.contains(g)))
          .toList();
    }

    // Sort
    switch (selectedSort) {
      case 'A–Z':
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Z–A':
        result.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'Year':
        result.sort((a, b) => b.year.compareTo(a.year));
        break;
      case 'Rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return result;
  }

  void _clearFilters() {
    setState(() {
      searchQuery = '';
      selectedGenres = {};
      selectedSort = 'Rating';
      _searchController.clear();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final movies = visibleMovies;
    final hasFilters = searchQuery.isNotEmpty || selectedGenres.isNotEmpty;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 800;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CineScope',
                            style: TextStyle(
                              color: cs.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Find a Movie',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasFilters)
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

              const SizedBox(height: 16),

              // ── Search Bar ──────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    onChanged: (v) => setState(() => searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search movies…',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
                      prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.4)),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close, color: Colors.white.withOpacity(0.4), size: 18),
                              onPressed: () => setState(() {
                                searchQuery = '';
                                _searchController.clear();
                              }),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ── Genre Chips ─────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      'Genres',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (selectedGenres.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: cs.primary,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${selectedGenres.length}',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allGenres.map((genre) {
                    final selected = selectedGenres.contains(genre);
                    return FilterChip(
                      label: Text(genre),
                      selected: selected,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            selectedGenres.add(genre);
                          } else {
                            selectedGenres.remove(genre);
                          }
                        });
                      },
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.white70,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                      ),
                      checkmarkColor: Colors.white,
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // ── Sort Bar ────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      '${movies.length} result${movies.length != 1 ? 's' : ''}',
                      style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 13),
                    ),
                    const Spacer(),
                    Icon(Icons.sort, color: Colors.white.withOpacity(0.5), size: 16),
                    const SizedBox(width: 6),
                    DropdownButton<String>(
                      value: selectedSort,
                      dropdownColor: const Color(0xFF2A2A2A),
                      underline: const SizedBox(),
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      icon: Icon(Icons.keyboard_arrow_down, color: Colors.white.withOpacity(0.5), size: 18),
                      items: sortOptions
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setState(() => selectedSort = v!),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              // ── Movie List ──────────────────────────────
              Expanded(
                child: movies.isEmpty
                    ? _EmptyState(onClear: _clearFilters)
                    : LayoutBuilder(
                        builder: (ctx, c) {
                          if (c.maxWidth >= 800) {
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 2.8,
                              ),
                              itemCount: movies.length,
                              itemBuilder: (_, i) => _MovieCard(movie: movies[i], isTablet: true),
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount: movies.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _MovieCard(movie: movies[i], isTablet: false),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Movie Card ──────────────────────────────────────────────────────────────

class _MovieCard extends StatefulWidget {
  final Movie movie;
  final bool isTablet;

  const _MovieCard({required this.movie, required this.isTablet});

  @override
  State<_MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<_MovieCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = widget.movie;
    final posterH = widget.isTablet ? 90.0 : 110.0;
    final posterW = posterH * 0.67;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: m)),
        );
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            children: [
              // Poster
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
                  errorBuilder: (_, __, ___) => Container(
                    width: posterW,
                    height: posterH,
                    color: const Color(0xFF2A2A2A),
                    child: const Icon(Icons.movie, color: Colors.white24, size: 28),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        m.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 11, color: Colors.white.withOpacity(0.4)),
                          const SizedBox(width: 4),
                          Text(
                            '${m.year}',
                            style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.star_rounded, size: 13, color: const Color(0xFFFFC107)),
                          const SizedBox(width: 3),
                          Text(
                            m.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Color(0xFFFFC107),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: m.genres
                            .take(2)
                            .map((g) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: cs.primary.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: cs.primary.withOpacity(0.3)),
                                  ),
                                  child: Text(
                                    g,
                                    style: TextStyle(color: cs.primary, fontSize: 10, fontWeight: FontWeight.w600),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              // Favorite button
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () => setState(() => m.isFavorite = !m.isFavorite),
                  child: Icon(
                    m.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: m.isFavorite ? cs.primary : Colors.white24,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onClear;
  const _EmptyState({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.movie_filter_outlined, size: 64, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 16),
          Text(
            'No movies found',
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'Try adjusting your filters',
            style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 14),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.refresh),
            label: const Text('Clear Filters'),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.primary),
          ),
        ],
      ),
    );
  }
}

// ─── Movie Detail Screen ──────────────────────────────────────────────────────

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
    final m = widget.movie;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: const Color(0xFF0F0F0F),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      m.posterUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1A1A1A)),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, const Color(0xFF0F0F0F)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Text(
                        m.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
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
                    color: m.isFavorite ? cs.primary : Colors.white,
                  ),
                  onPressed: () => setState(() => m.isFavorite = !m.isFavorite),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Meta row
                  Row(
                    children: [
                      _MetaBadge(icon: Icons.calendar_today_outlined, label: '${m.year}'),
                      const SizedBox(width: 12),
                      _MetaBadge(
                        icon: Icons.star_rounded,
                        label: m.rating.toStringAsFixed(1),
                        color: const Color(0xFFFFC107),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Genres
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: m.genres
                        .map((g) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: cs.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: cs.primary.withOpacity(0.4)),
                              ),
                              child: Text(g, style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  // Star rating display
                  Row(
                    children: List.generate(10, (i) {
                      return Icon(
                        Icons.star_rounded,
                        size: 22,
                        color: i < m.rating.round()
                            ? const Color(0xFFFFC107)
                            : Colors.white.withOpacity(0.12),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${m.rating}/10 · IMDb-style rating',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  // Description
                  Text(
                    'Overview',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    m.description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Add to favorite button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => m.isFavorite = !m.isFavorite),
                      icon: Icon(m.isFavorite ? Icons.favorite : Icons.favorite_border),
                      label: Text(m.isFavorite ? 'Remove from Favorites' : 'Add to Favorites'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: m.isFavorite ? const Color(0xFF2A2A2A) : cs.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

class _MetaBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  const _MetaBadge({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.white60;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ─── Favorites Screen ─────────────────────────────────────────────────────────

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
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
                Text('My', style: TextStyle(color: cs.primary, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 2),
                const Text('Favorites', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          Expanded(
            child: favs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_border, size: 64, color: Colors.white.withOpacity(0.12)),
                        const SizedBox(height: 16),
                        Text('No favorites yet', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 17)),
                        const SizedBox(height: 6),
                        Text('Tap ♥ on any movie to save it', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: favs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _MovieCard(movie: favs[i], isTablet: false),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Search Screen ────────────────────────────────────────────────────────────

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  List<Movie> get _results {
    if (_query.isEmpty) return [];
    return allMovies
        .where((m) => m.title.toLowerCase().contains(_query.toLowerCase()) ||
            m.genres.any((g) => g.toLowerCase().contains(_query.toLowerCase())))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final results = _results;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick', style: TextStyle(color: cs.primary, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 2)),
                const Text('Search', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _controller,
                    autofocus: false,
                    style: const TextStyle(color: Colors.white),
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search by title or genre…',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                      prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.4)),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18, color: Colors.white38),
                              onPressed: () => setState(() { _query = ''; _controller.clear(); }),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _query.isEmpty
                ? _SearchSuggestions()
                : results.isEmpty
                    ? Center(child: Text('No results for "$_query"', style: TextStyle(color: Colors.white38)))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _MovieCard(movie: results[i], isTablet: false),
                      ),
          ),
        ],
      ),
    );
  }
}

class _SearchSuggestions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Genres', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 3,
            children: allGenres.map((g) {
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                alignment: Alignment.center,
                child: Text(g, style: TextStyle(color: Colors.white.withOpacity(0.75), fontWeight: FontWeight.w600)),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Trending Now', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 12),
          ...allMovies.take(3).map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _MovieCard(movie: m, isTablet: false),
          )),
        ],
      ),
    );
  }
}

// ─── Profile Screen ───────────────────────────────────────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final favCount = allMovies.where((m) => m.isFavorite).length;
    final topGenres = <String, int>{};
    for (final m in allMovies) {
      for (final g in m.genres) {
        topGenres[g] = (topGenres[g] ?? 0) + 1;
      }
    }
    final sortedGenres = topGenres.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My', style: TextStyle(color: cs.primary, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 2)),
            const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),

            // Avatar + name
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary, cs.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(36),
                  ),
                  alignment: Alignment.center,
                  child: const Text('👤', style: TextStyle(fontSize: 32)),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Movie Enthusiast', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text('CineScope Member', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13)),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Stats
            Row(
              children: [
                _StatCard(label: 'Total Movies', value: '${allMovies.length}', icon: Icons.movie),
                const SizedBox(width: 12),
                _StatCard(label: 'Favorites', value: '$favCount', icon: Icons.favorite, color: cs.primary),
                const SizedBox(width: 12),
                _StatCard(label: 'Genres', value: '${allGenres.length}', icon: Icons.category),
              ],
            ),

            const SizedBox(height: 24),

            // Genre popularity
            Text('Genre Distribution', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1)),
            const SizedBox(height: 12),
            ...sortedGenres.take(6).map((e) {
              final pct = e.value / allMovies.length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                        Text('${e.value} movies', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: Colors.white.withOpacity(0.08),
                        valueColor: AlwaysStoppedAnimation(cs.primary),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Settings-like options
            Text('Settings', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1)),
            const SizedBox(height: 12),
            _SettingsTile(icon: Icons.notifications_outlined, label: 'Notifications'),
            _SettingsTile(icon: Icons.dark_mode_outlined, label: 'Dark Mode', trailing: Switch(value: true, onChanged: (_) {}, activeColor: cs.primary)),
            _SettingsTile(icon: Icons.language_outlined, label: 'Language'),
            _SettingsTile(icon: Icons.help_outline, label: 'Help & Support'),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const _StatCard({required this.label, required this.value, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.white54;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(
          children: [
            Icon(icon, color: c, size: 20),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: c, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 10), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  const _SettingsTile({required this.icon, required this.label, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 0),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white60, size: 18),
        ),
        title: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
        trailing: trailing ?? Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.2)),
        onTap: () {},
      ),
    );
  }
}
