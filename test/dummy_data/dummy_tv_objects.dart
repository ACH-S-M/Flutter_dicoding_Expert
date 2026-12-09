import 'package:ditonton/data/models/episode_model.dart';
import 'package:ditonton/data/models/genre_model.dart';
import 'package:ditonton/data/models/season_detail_model.dart';
import 'package:ditonton/data/models/season_model.dart';
import 'package:ditonton/data/models/tv_detail_model.dart';
import 'package:ditonton/data/models/tv_model.dart';
import 'package:ditonton/data/models/tv_table.dart';
import 'package:ditonton/domain/entities/episode.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/season.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/entities/tv_detail.dart';

/// Sesuai dengan item pertama di file tv_*.json (list).
const testTvModel = TvModel(
  id: 1,
  name: 'Name',
  originalName: 'Original Name',
  overview: 'Overview',
  posterPath: '/path.jpg',
  backdropPath: '/path.jpg',
  genreIds: [18, 9648],
  popularity: 1.0,
  firstAirDate: '2020-05-05',
  voteAverage: 1.0,
  voteCount: 1,
);

const testTvModelList = <TvModel>[testTvModel];

const testTv = Tv(
  id: 1,
  name: 'Name',
  originalName: 'Original Name',
  overview: 'Overview',
  posterPath: '/path.jpg',
  backdropPath: '/path.jpg',
  genreIds: [18, 9648],
  popularity: 1.0,
  firstAirDate: '2020-05-05',
  voteAverage: 1.0,
  voteCount: 1,
);

const testTvList = <Tv>[testTv];

/// Sesuai dengan tv_detail.json.
final testTvDetailResponse = TvDetailResponse(
  id: 1,
  name: 'Name',
  originalName: 'Original Name',
  overview: 'Overview',
  posterPath: '/poster.jpg',
  backdropPath: '/backdrop.jpg',
  genres: [GenreModel(id: 18, name: 'Drama')],
  firstAirDate: '2016-07-15',
  lastAirDate: '2022-07-01',
  status: 'Ended',
  numberOfSeasons: 4,
  numberOfEpisodes: 34,
  episodeRunTime: const [45],
  voteAverage: 8.6,
  voteCount: 17000,
  seasons: const [
    SeasonModel(
      id: 77680,
      name: 'Season 1',
      overview: 'Season overview',
      posterPath: '/season1.jpg',
      airDate: '2016-07-15',
      seasonNumber: 1,
      episodeCount: 8,
    ),
  ],
);

const testSeason = Season(
  id: 77680,
  name: 'Season 1',
  overview: 'Season overview',
  posterPath: '/season1.jpg',
  airDate: '2016-07-15',
  seasonNumber: 1,
  episodeCount: 8,
);

final testTvDetail = TvDetail(
  id: 1,
  name: 'Name',
  originalName: 'Original Name',
  overview: 'Overview',
  posterPath: '/poster.jpg',
  backdropPath: '/backdrop.jpg',
  genres: [Genre(id: 18, name: 'Drama')],
  firstAirDate: '2016-07-15',
  lastAirDate: '2022-07-01',
  status: 'Ended',
  numberOfSeasons: 4,
  numberOfEpisodes: 34,
  episodeRunTime: const [45],
  voteAverage: 8.6,
  voteCount: 17000,
  seasons: const [testSeason],
);

/// Sesuai dengan tv_season_detail.json.
const testSeasonDetailResponse = SeasonDetailResponse(
  id: 77680,
  name: 'Season 1',
  overview: 'Season overview',
  posterPath: '/season1.jpg',
  airDate: '2016-07-15',
  seasonNumber: 1,
  episodes: [
    EpisodeModel(
      id: 1198665,
      name: 'Chapter One',
      overview: 'Episode overview',
      stillPath: '/still.jpg',
      airDate: '2016-07-15',
      episodeNumber: 1,
      seasonNumber: 1,
      runtime: 48,
      voteAverage: 8.2,
    ),
  ],
);

const testEpisode = Episode(
  id: 1198665,
  name: 'Chapter One',
  overview: 'Episode overview',
  stillPath: '/still.jpg',
  airDate: '2016-07-15',
  episodeNumber: 1,
  seasonNumber: 1,
  runtime: 48,
  voteAverage: 8.2,
);

const testSeasonDetail = SeasonDetail(
  id: 77680,
  name: 'Season 1',
  overview: 'Season overview',
  posterPath: '/season1.jpg',
  airDate: '2016-07-15',
  seasonNumber: 1,
  episodes: [testEpisode],
);

const testWatchlistTv = Tv.watchlist(
  id: 1,
  name: 'Name',
  posterPath: '/poster.jpg',
  overview: 'Overview',
);

const testTvTable = TvTable(
  id: 1,
  name: 'Name',
  posterPath: '/poster.jpg',
  overview: 'Overview',
);

final testTvMap = {
  'id': 1,
  'name': 'Name',
  'posterPath': '/poster.jpg',
  'overview': 'Overview',
};
