import 'package:equatable/equatable.dart';

class Tv extends Equatable {
  const Tv({
    required this.id,
    required this.name,
    required this.originalName,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.genreIds,
    required this.popularity,
    required this.firstAirDate,
    required this.voteAverage,
    required this.voteCount,
  });

  const Tv.watchlist({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
  })  : originalName = null,
        backdropPath = null,
        genreIds = null,
        popularity = null,
        firstAirDate = null,
        voteAverage = null,
        voteCount = null;

  final int id;
  final String? name;
  final String? originalName;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final List<int>? genreIds;
  final double? popularity;
  final String? firstAirDate;
  final double? voteAverage;
  final int? voteCount;

  @override
  List<Object?> get props => [
        id,
        name,
        originalName,
        overview,
        posterPath,
        backdropPath,
        genreIds,
        popularity,
        firstAirDate,
        voteAverage,
        voteCount,
      ];
}
