import 'package:ditonton/data/models/genre_model.dart';
import 'package:ditonton/data/models/season_model.dart';
import 'package:ditonton/domain/entities/tv_detail.dart';
import 'package:equatable/equatable.dart';

class TvDetailResponse extends Equatable {
  const TvDetailResponse({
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
  final List<GenreModel> genres;
  final String? firstAirDate;
  final String? lastAirDate;
  final String status;
  final int numberOfSeasons;
  final int numberOfEpisodes;
  final List<int> episodeRunTime;
  final double voteAverage;
  final int voteCount;
  final List<SeasonModel> seasons;

  factory TvDetailResponse.fromJson(Map<String, dynamic> json) =>
      TvDetailResponse(
        id: json['id'],
        name: json['name'] ?? '',
        originalName: json['original_name'] ?? '',
        overview: json['overview'] ?? '',
        posterPath: json['poster_path'],
        backdropPath: json['backdrop_path'],
        genres: List<GenreModel>.from(
            (json['genres'] ?? const []).map((x) => GenreModel.fromJson(x))),
        firstAirDate: json['first_air_date'],
        lastAirDate: json['last_air_date'],
        status: json['status'] ?? '',
        numberOfSeasons: json['number_of_seasons'] ?? 0,
        numberOfEpisodes: json['number_of_episodes'] ?? 0,
        episodeRunTime: List<int>.from(
            (json['episode_run_time'] ?? const []).map((x) => x)),
        voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
        voteCount: json['vote_count'] ?? 0,
        seasons: List<SeasonModel>.from(
            (json['seasons'] ?? const []).map((x) => SeasonModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'original_name': originalName,
        'overview': overview,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
        'genres': List<dynamic>.from(genres.map((x) => x.toJson())),
        'first_air_date': firstAirDate,
        'last_air_date': lastAirDate,
        'status': status,
        'number_of_seasons': numberOfSeasons,
        'number_of_episodes': numberOfEpisodes,
        'episode_run_time': List<dynamic>.from(episodeRunTime.map((x) => x)),
        'vote_average': voteAverage,
        'vote_count': voteCount,
        'seasons': List<dynamic>.from(seasons.map((x) => x.toJson())),
      };

  TvDetail toEntity() => TvDetail(
        id: id,
        name: name,
        originalName: originalName,
        overview: overview,
        posterPath: posterPath,
        backdropPath: backdropPath,
        genres: genres.map((genre) => genre.toEntity()).toList(),
        firstAirDate: firstAirDate,
        lastAirDate: lastAirDate,
        status: status,
        numberOfSeasons: numberOfSeasons,
        numberOfEpisodes: numberOfEpisodes,
        episodeRunTime: episodeRunTime,
        voteAverage: voteAverage,
        voteCount: voteCount,
        seasons: seasons.map((season) => season.toEntity()).toList(),
      );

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
