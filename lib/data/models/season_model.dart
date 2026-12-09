import 'package:ditonton/domain/entities/season.dart';
import 'package:equatable/equatable.dart';

class SeasonModel extends Equatable {
  const SeasonModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.airDate,
    required this.seasonNumber,
    required this.episodeCount,
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? airDate;
  final int seasonNumber;
  final int episodeCount;

  factory SeasonModel.fromJson(Map<String, dynamic> json) => SeasonModel(
        id: json['id'],
        name: json['name'] ?? '',
        overview: json['overview'] ?? '',
        posterPath: json['poster_path'],
        airDate: json['air_date'],
        seasonNumber: json['season_number'] ?? 0,
        episodeCount: json['episode_count'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'overview': overview,
        'poster_path': posterPath,
        'air_date': airDate,
        'season_number': seasonNumber,
        'episode_count': episodeCount,
      };

  Season toEntity() => Season(
        id: id,
        name: name,
        overview: overview,
        posterPath: posterPath,
        airDate: airDate,
        seasonNumber: seasonNumber,
        episodeCount: episodeCount,
      );

  @override
  List<Object?> get props =>
      [id, name, overview, posterPath, airDate, seasonNumber, episodeCount];
}
