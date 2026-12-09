import 'package:ditonton/domain/entities/episode.dart';
import 'package:equatable/equatable.dart';

class EpisodeModel extends Equatable {
  const EpisodeModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.stillPath,
    required this.airDate,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.runtime,
    required this.voteAverage,
  });

  final int id;
  final String name;
  final String overview;
  final String? stillPath;
  final String? airDate;
  final int episodeNumber;
  final int seasonNumber;
  final int? runtime;
  final double voteAverage;

  factory EpisodeModel.fromJson(Map<String, dynamic> json) => EpisodeModel(
        id: json['id'],
        name: json['name'] ?? '',
        overview: json['overview'] ?? '',
        stillPath: json['still_path'],
        airDate: json['air_date'],
        episodeNumber: json['episode_number'] ?? 0,
        seasonNumber: json['season_number'] ?? 0,
        runtime: json['runtime'],
        voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'overview': overview,
        'still_path': stillPath,
        'air_date': airDate,
        'episode_number': episodeNumber,
        'season_number': seasonNumber,
        'runtime': runtime,
        'vote_average': voteAverage,
      };

  Episode toEntity() => Episode(
        id: id,
        name: name,
        overview: overview,
        stillPath: stillPath,
        airDate: airDate,
        episodeNumber: episodeNumber,
        seasonNumber: seasonNumber,
        runtime: runtime,
        voteAverage: voteAverage,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        overview,
        stillPath,
        airDate,
        episodeNumber,
        seasonNumber,
        runtime,
        voteAverage,
      ];
}
