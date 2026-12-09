import 'package:ditonton/data/models/episode_model.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:equatable/equatable.dart';

class SeasonDetailResponse extends Equatable {
  const SeasonDetailResponse({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.airDate,
    required this.seasonNumber,
    required this.episodes,
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? airDate;
  final int seasonNumber;
  final List<EpisodeModel> episodes;

  factory SeasonDetailResponse.fromJson(Map<String, dynamic> json) =>
      SeasonDetailResponse(
        id: json['id'],
        name: json['name'] ?? '',
        overview: json['overview'] ?? '',
        posterPath: json['poster_path'],
        airDate: json['air_date'],
        seasonNumber: json['season_number'] ?? 0,
        episodes: List<EpisodeModel>.from((json['episodes'] ?? const [])
            .map((x) => EpisodeModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'overview': overview,
        'poster_path': posterPath,
        'air_date': airDate,
        'season_number': seasonNumber,
        'episodes': List<dynamic>.from(episodes.map((x) => x.toJson())),
      };

  SeasonDetail toEntity() => SeasonDetail(
        id: id,
        name: name,
        overview: overview,
        posterPath: posterPath,
        airDate: airDate,
        seasonNumber: seasonNumber,
        episodes: episodes.map((e) => e.toEntity()).toList(),
      );

  @override
  List<Object?> get props =>
      [id, name, overview, posterPath, airDate, seasonNumber, episodes];
}
