import 'package:ditonton/domain/entities/episode.dart';
import 'package:equatable/equatable.dart';

class SeasonDetail extends Equatable {
  const SeasonDetail({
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
  final List<Episode> episodes;

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    posterPath,
    airDate,
    seasonNumber,
    episodes,
  ];
}
