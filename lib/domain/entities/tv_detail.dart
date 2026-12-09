import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/season.dart';
import 'package:equatable/equatable.dart';

class TvDetail extends Equatable {
  const TvDetail({
    required this.id,
    required this.name,
    required this.originalName,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.genres,
    required this.firstAirDate,
    required this.lastAirDate,
    required this.status,
    required this.numberOfSeasons,
    required this.numberOfEpisodes,
    required this.episodeRunTime,
    required this.voteAverage,
    required this.voteCount,
    required this.seasons,
  });

  final int id;
  final String name;
  final String originalName;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final List<Genre> genres;
  final String? firstAirDate;
  final String? lastAirDate;
  final String status;
  final int numberOfSeasons;
  final int numberOfEpisodes;
  final List<int> episodeRunTime;
  final double voteAverage;
  final int voteCount;
  final List<Season> seasons;

  @override
  List<Object?> get props => [
        id,
        name,
        originalName,
        overview,
        posterPath,
        backdropPath,
        genres,
        firstAirDate,
        lastAirDate,
        status,
        numberOfSeasons,
        numberOfEpisodes,
        episodeRunTime,
        voteAverage,
        voteCount,
        seasons,
      ];
}
