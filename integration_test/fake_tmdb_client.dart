import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// HTTP client palsu yang meniru respons API TMDB, supaya integration test
/// tidak bergantung pada koneksi internet dan datanya selalu sama.
const fakeTVId = 9001;
const fakeTVName = 'Integration Show';
const fakeSearchTVName = 'Searched Show';
const fakeMovieId = 8001;
const fakeMovieTitle = 'Integration Movie';
const fakeSearchMovieTitle = 'Searched Movie';

Map<String, dynamic> _movieItem(int id, String title) => {
  'adult': false,
  'backdrop_path': '/backdrop$id.jpg',
  'genre_ids': [28],
  'id': id,
  'original_title': title,
  'overview': 'Overview of $title',
  'popularity': 10.0,
  'poster_path': '/poster$id.jpg',
  'release_date': '2020-01-01',
  'title': title,
  'video': false,
  'vote_average': 7.0,
  'vote_count': 100,
};

final _movieDetail = {
  ..._movieItem(fakeMovieId, fakeMovieTitle),
  'budget': 1000,
  'genres': [
    {'id': 28, 'name': 'Action'},
  ],
  'homepage': '',
  'imdb_id': 'tt0000001',
  'original_language': 'en',
  'revenue': 2000,
  'runtime': 95,
  'status': 'Released',
  'tagline': '',
};

Map<String, dynamic> _tvItem(int id, String name) => {
  'id': id,
  'name': name,
  'original_name': name,
  'overview': 'Overview of $name',
  'poster_path': '/poster$id.jpg',
  'backdrop_path': '/backdrop$id.jpg',
  'genre_ids': [18],
  'popularity': 10.0,
  'first_air_date': '2020-01-01',
  'vote_average': 8.0,
  'vote_count': 100,
};

final _tvDetail = {
  ..._tvItem(fakeTVId, fakeTVName),
  'genres': [
    {'id': 18, 'name': 'Drama'},
  ],
  'last_air_date': '2021-01-01',
  'status': 'Ended',
  'number_of_seasons': 1,
  'number_of_episodes': 2,
  'episode_run_time': [45],
  'seasons': [
    {
      'id': 1,
      'name': 'Season 1',
      'overview': 'First season',
      'poster_path': null,
      'air_date': '2020-01-01',
      'season_number': 1,
      'episode_count': 2,
    },
  ],
};

final _seasonDetail = {
  'id': 1,
  'name': 'Season 1',
  'overview': 'First season',
  'poster_path': null,
  'air_date': '2020-01-01',
  'season_number': 1,
  'episodes': [
    {
      'id': 11,
      'name': 'Pilot',
      'overview': 'The first episode',
      'still_path': null,
      'air_date': '2020-01-01',
      'episode_number': 1,
      'season_number': 1,
      'runtime': 45,
      'vote_average': 7.5,
    },
    {
      'id': 12,
      'name': 'Second Episode',
      'overview': 'The second episode',
      'still_path': null,
      'air_date': '2020-01-08',
      'episode_number': 2,
      'season_number': 1,
      'runtime': 44,
      'vote_average': 7.8,
    },
  ],
};

http.Client createFakeTmdbClient() {
  return MockClient((request) async {
    final path = request.url.path.replaceFirst('/3', '');
    Object body;
    if (path == '/movie/$fakeMovieId') {
      body = _movieDetail;
    } else if (path == '/movie/$fakeMovieId/recommendations') {
      body = {'results': []};
    } else if (path.startsWith('/movie/')) {
      body = {
        'results': [_movieItem(fakeMovieId, fakeMovieTitle)],
      };
    } else if (path == '/search/movie') {
      body = {
        'results': [_movieItem(fakeMovieId + 1, fakeSearchMovieTitle)],
      };
    } else if (path == '/search/tv') {
      body = {
        'results': [_tvItem(fakeTVId + 1, fakeSearchTVName)],
      };
    } else if (path == '/tv/$fakeTVId') {
      body = _tvDetail;
    } else if (path == '/tv/$fakeTVId/season/1') {
      body = _seasonDetail;
    } else if (path == '/tv/$fakeTVId/recommendations') {
      body = {'results': []};
    } else if (path.startsWith('/tv/')) {
      body = {
        'results': [_tvItem(fakeTVId, fakeTVName)],
      };
    } else {
      return http.Response('Not Found', 404);
    }
    return http.Response(
      json.encode(body),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
}
