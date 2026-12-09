part of 'movie_detail_bloc.dart';

class MovieDetailState extends Equatable {
  final RequestState movieState;
  final MovieDetail? movie;
  final RequestState recommendationState;
  final List<Movie> recommendations;
  final String message;
  final bool isAddedToWatchlist;

  /// Pesan hasil tambah / hapus watchlist. Dikosongkan setiap kali aksi
  /// watchlist dimulai, sehingga UI bisa menampilkan pesan yang sama lagi.
  final String watchlistMessage;

  const MovieDetailState({
    this.movieState = RequestState.Empty,
    this.movie,
    this.recommendationState = RequestState.Empty,
    this.recommendations = const [],
    this.message = '',
    this.isAddedToWatchlist = false,
    this.watchlistMessage = '',
  });

  MovieDetailState copyWith({
    RequestState? movieState,
    MovieDetail? movie,
    RequestState? recommendationState,
    List<Movie>? recommendations,
    String? message,
    bool? isAddedToWatchlist,
    String? watchlistMessage,
  }) {
    return MovieDetailState(
      movieState: movieState ?? this.movieState,
      movie: movie ?? this.movie,
      recommendationState: recommendationState ?? this.recommendationState,
      recommendations: recommendations ?? this.recommendations,
      message: message ?? this.message,
      isAddedToWatchlist: isAddedToWatchlist ?? this.isAddedToWatchlist,
      watchlistMessage: watchlistMessage ?? this.watchlistMessage,
    );
  }

  @override
  List<Object?> get props => [
        movieState,
        movie,
        recommendationState,
        recommendations,
        message,
        isAddedToWatchlist,
        watchlistMessage,
      ];
}
