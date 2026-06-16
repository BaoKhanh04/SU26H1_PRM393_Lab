import '../models/movie.dart';

const List<String> allGenres = [
  'Action',
  'Drama',
  'Comedy',
  'Sci-Fi',
  'Thriller',
  'Romance',
  'Adventure',
  'Horror',
  'Crime',
];

final List<Movie> allMovies = [
  Movie(
    title: 'Inception',
    year: 2010,
    genres: ['Action', 'Sci-Fi', 'Thriller'],
    posterUrl: 'https://picsum.photos/seed/inception/200/300',
    rating: 8.8,
    description:
        'A thief who steals corporate secrets through dream-sharing technology.',
    durationMinutes: 148,
  ),
  Movie(
    title: 'The Dark Knight',
    year: 2008,
    genres: ['Action', 'Drama', 'Thriller'],
    posterUrl: 'https://picsum.photos/seed/darkknight/200/300',
    rating: 9.0,
    description:
        'Batman faces the Joker, a criminal mastermind who plunges Gotham into chaos.',
    durationMinutes: 152,
  ),
  Movie(
    title: 'Interstellar',
    year: 2014,
    genres: ['Sci-Fi', 'Drama', 'Adventure'],
    posterUrl: 'https://picsum.photos/seed/interstellar/200/300',
    rating: 8.6,
    description:
        "A team of explorers travel through a wormhole in space to ensure humanity's survival.",
    durationMinutes: 169,
  ),
  Movie(
    title: 'The Grand Budapest Hotel',
    year: 2014,
    genres: ['Comedy', 'Drama', 'Adventure'],
    posterUrl: 'https://picsum.photos/seed/budapest/200/300',
    rating: 8.1,
    description:
        'The adventures of Gustave H, a legendary concierge at a famous European hotel.',
    durationMinutes: 99,
  ),
  Movie(
    title: 'Parasite',
    year: 2019,
    genres: ['Drama', 'Thriller', 'Comedy'],
    posterUrl: 'https://picsum.photos/seed/parasite/200/300',
    rating: 8.5,
    description:
        'Greed and class discrimination threaten the symbiotic relationship between two families.',
    durationMinutes: 132,
  ),
  Movie(
    title: 'Mad Max: Fury Road',
    year: 2015,
    genres: ['Action', 'Adventure', 'Sci-Fi'],
    posterUrl: 'https://picsum.photos/seed/madmax/200/300',
    rating: 8.1,
    description:
        'In a post-apocalyptic wasteland, a woman rebels against a tyrannical ruler.',
    durationMinutes: 120,
  ),
  Movie(
    title: 'La La Land',
    year: 2016,
    genres: ['Romance', 'Drama', 'Comedy'],
    posterUrl: 'https://picsum.photos/seed/lalaland/200/300',
    rating: 8.0,
    description:
        'A jazz musician and an aspiring actress fall in love in Los Angeles.',
    durationMinutes: 128,
  ),
  Movie(
    title: 'Get Out',
    year: 2017,
    genres: ['Horror', 'Thriller', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/getout/200/300',
    rating: 7.7,
    description:
        "A young Black man visits his white girlfriend's family estate and uncovers a disturbing secret.",
    durationMinutes: 104,
  ),
  Movie(
    title: 'Avengers: Endgame',
    year: 2019,
    genres: ['Action', 'Sci-Fi', 'Adventure'],
    posterUrl: 'https://picsum.photos/seed/endgame/200/300',
    rating: 8.4,
    description:
        "The Avengers assemble once more to reverse Thanos' actions and restore order.",
    durationMinutes: 181,
  ),
  Movie(
    title: 'Dune',
    year: 2021,
    genres: ['Sci-Fi', 'Adventure', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/dune2021/200/300',
    rating: 8.0,
    description:
        "A noble family becomes embroiled in a war for control of the galaxy's most valuable asset.",
    durationMinutes: 155,
  ),
  Movie(
    title: 'Everything Everywhere All at Once',
    year: 2022,
    genres: ['Comedy', 'Sci-Fi', 'Action'],
    posterUrl: 'https://picsum.photos/seed/eeaao/200/300',
    rating: 8.0,
    description:
        'An aging Chinese immigrant is swept up in an insane adventure across the multiverse.',
    durationMinutes: 139,
  ),
  Movie(
    title: 'The Notebook',
    year: 2004,
    genres: ['Romance', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/notebook/200/300',
    rating: 7.8,
    description: 'A poor yet passionate young man falls in love with a rich girl.',
    durationMinutes: 123,
  ),
  Movie(
    title: 'Joker',
    year: 2019,
    genres: ['Drama', 'Thriller', 'Crime'],
    posterUrl: 'https://picsum.photos/seed/joker2019/200/300',
    rating: 8.4,
    description:
        "A failed comedian's descent into madness sparks a wave of violent behavior in Gotham City.",
    durationMinutes: 122,
  ),
  Movie(
    title: 'Oppenheimer',
    year: 2023,
    genres: ['Drama', 'History', 'Biography'],
    posterUrl: 'https://picsum.photos/seed/oppenheimer/200/300',
    rating: 8.9,
    description:
        'The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb.',
    durationMinutes: 180,
  ),
  Movie(
    title: 'Spider-Man: Into the Spider-Verse',
    year: 2018,
    genres: ['Action', 'Adventure', 'Animation'],
    posterUrl: 'https://picsum.photos/seed/spiderverse/200/300',
    rating: 8.4,
    description:
        'Teen Miles Morales becomes Spider-Man and must protect the multiverse alongside other Spider-People.',
    durationMinutes: 117,
  ),
  Movie(
    title: 'The Shawshank Redemption',
    year: 1994,
    genres: ['Drama'],
    posterUrl: 'https://picsum.photos/seed/shawshank/200/300',
    rating: 9.3,
    description:
        'Two imprisoned men bond over years, finding solace and eventual redemption through acts of common decency.',
    durationMinutes: 142,
  ),
];

List<Movie> get trendingMovies {
  return [
    allMovies[1],
    allMovies[0],
    allMovies[10],
    allMovies[8],
    allMovies[15],
    allMovies[13],
  ];
}

List<Movie> get topRatedMovies {
  final sorted = List<Movie>.from(allMovies)
    ..sort((a, b) => b.rating.compareTo(a.rating));
  return sorted.take(5).toList();
}
