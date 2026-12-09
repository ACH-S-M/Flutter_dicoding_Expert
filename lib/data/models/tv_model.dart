import 'package:ditonton/domain/entities/tv.dart';
import 'package:equatable/equatable.dart';

class TvModel extends Equatable {
  const TvModel({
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

  final int id;
  final String name;
  final String originalName;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final List<int> genreIds;
  final double popularity;
  final String? firstAirDate;
  final double voteAverage;
  final int voteCount;

  factory TvModel.fromJson(Map<String, dynamic> json) => TvModel(
        id: json['id'],
        name: json['name'] ?? '',
        originalName: json['original_name'] ?? '',
        overview: json['overview'] ?? '',
        posterPath: json['poster_path'],
        backdropPath: json['backdrop_path'],
        genreIds: List<int>.from((json['genre_ids'] ?? const []).map((x) => x)),
        popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
        firstAirDate: json['first_air_date'],
        voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
        voteCount: json['vote_count'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'original_name': originalName,
        'overview': overview,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
        'genre_ids': List<dynamic>.from(genreIds.map((x) => x)),
        'popularity': popularity,
        'first_air_date': firstAirDate,
        'vote_average': voteAverage,
        'vote_count': voteCount,
      };

  Tv toEntity() => Tv(
        id: id,
        name: name,
        originalName: originalName,
        overview: overview,
        posterPath: posterPath,
        backdropPath: backdropPath,
        genreIds: genreIds,
        popularity: popularity,
        firstAirDate: firstAirDate,
        voteAverage: voteAverage,
        voteCount: voteCount,
      );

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
