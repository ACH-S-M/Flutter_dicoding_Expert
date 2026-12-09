import 'dart:convert';

import 'package:ditonton/common/exception.dart';
import 'package:ditonton/data/models/season_detail_model.dart';
import 'package:ditonton/data/models/tv_detail_model.dart';
import 'package:ditonton/data/models/tv_model.dart';
import 'package:ditonton/data/models/tv_response.dart';
import 'package:http/http.dart' as http;

abstract class TvRemoteDataSource {
  Future<List<TvModel>> getOnTheAirTvs();
  Future<List<TvModel>> getPopularTvs();
  Future<List<TvModel>> getTopRatedTvs();
  Future<TvDetailResponse> getTvDetail(int id);
  Future<List<TvModel>> getTvRecommendations(int id);
  Future<SeasonDetailResponse> getSeasonDetail(int tvId, int seasonNumber);
  Future<List<TvModel>> searchTvs(String query);
}

class TvRemoteDataSourceImpl implements TvRemoteDataSource {
  static const apiKey = 'api_key=2174d146bb9c0eab47529b2e77d6b526';
  static const baseUrl = 'https://api.themoviedb.org/3';

  final http.Client client;

  TvRemoteDataSourceImpl({required this.client});

  Future<http.Response> _get(String path, [String extraQuery = '']) =>
      client.get(Uri.parse('$baseUrl$path?$apiKey$extraQuery'));

  Future<List<TvModel>> _getTvList(
    String path, [
    String extraQuery = '',
  ]) async {
    final response = await _get(path, extraQuery);

    if (response.statusCode == 200) {
      return TvResponse.fromJson(json.decode(response.body)).tvList;
    } else {
      throw ServerException();
    }
  }

  @override
  Future<List<TvModel>> getOnTheAirTvs() => _getTvList('/tv/on_the_air');

  @override
  Future<List<TvModel>> getPopularTvs() => _getTvList('/tv/popular');

  @override
  Future<List<TvModel>> getTopRatedTvs() => _getTvList('/tv/top_rated');

  @override
  Future<List<TvModel>> getTvRecommendations(int id) =>
      _getTvList('/tv/$id/recommendations');

  @override
  Future<List<TvModel>> searchTvs(String query) =>
      _getTvList('/search/tv', '&query=${Uri.encodeQueryComponent(query)}');

  @override
  Future<TvDetailResponse> getTvDetail(int id) async {
    final response = await _get('/tv/$id');

    if (response.statusCode == 200) {
      return TvDetailResponse.fromJson(json.decode(response.body));
    } else {
      throw ServerException();
    }
  }

  @override
  Future<SeasonDetailResponse> getSeasonDetail(
    int tvId,
    int seasonNumber,
  ) async {
    final response = await _get('/tv/$tvId/season/$seasonNumber');

    if (response.statusCode == 200) {
      return SeasonDetailResponse.fromJson(json.decode(response.body));
    } else {
      throw ServerException();
    }
  }
}
