import '../models/movie.dart';

final List<Movie> movies = [
  Movie(
    id: 1,
    title: "Doraemon: Binh đoàn robot",
    posterUrl:
        "https://cdn.hstatic.net/products/200001055148/oi-sat-doi-canh-thien-than_bia_d75d7e8184c34f75ab1c76e78fe97b07_master_07aa3a22e7df49fe8b20da9fe5bd8ce4.jpg",
    overview:
        "Nobita và các bạn phải đối mặt với một binh đoàn robot khổng lồ đe dọa Trái Đất.",
    genres: ["Animation", "Adventure"],
    rating: 8.5,
    trailers: [
      Trailer(title: "Official Trailer"),
      Trailer(title: "Behind The Scenes"),
    ],
  ),
  Movie(
    id: 2,
    title: "Doraemon: Thám hiểm vùng đất mới",
    posterUrl:
        "https://bizweb.dktcdn.net/thumb/1024x1024/100/576/749/products/558b4ac9-3b9e-4648-b306-2f3b61d59e31.jpg?v=1764563311107",
    overview:
        "Nobita và Doraemon cùng các bạn bắt đầu cuộc thám hiểm vùng đất mới đầy bí ẩn.",
    genres: ["Animation", "Family"],
    rating: 8.3,
    trailers: [
      Trailer(title: "Main Trailer"),
      Trailer(title: "Teaser"),
    ],
  ),
];
