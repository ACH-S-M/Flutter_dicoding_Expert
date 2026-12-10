import 'dart:convert';

import 'package:ditonton/common/exception.dart';
import 'package:ditonton/data/models/season_detail_model.dart';
import 'package:ditonton/data/models/tv_detail_model.dart';
import 'package:ditonton/data/models/tv_model.dart';
import 'package:ditonton/data/models/tv_response.dart';
import 'package:http/http.dart' as http;

abstract class TVRemoteDataSource {
  Future<List<TVModel>> getOnTheAirTVs();
  Future<List<TVModel>> getPopularTVs();
  Future<List<TVModel>> getTopRatedTVs();
  Future<TVDetailResponse> getTVDetail(int id);
  Future<List<TVModel>> getTVRecommendations(int id);
  Future<SeasonDetailResponse> getSeasonDetail(int tvId, int seasonNumber);
  Future<List<TVModel>> searchTVs(String query);
}

class TVRemoteDataSourceImpl implements TVRemoteDataSource {
  static const apiKey = 'api_key=2174d146bb9c0eab47529b2e77d6b526';
  static const baseUrl = 'https://api.themoviedb.org/3';

  final http.Client client;

  TVRemoteDataSourceImpl({required this.client});

  Future<http.Response> _get(String path, [String extraQuery = '']) =>
      client.get(Uri.parse('$baseUrl$path?$apiKey$extraQuery'));

  Future<List<TVModel>> _getTVList(
    String path, [
    String extraQuery = '',
  ]) async {
    final response = await _get(path, extraQuery);

    if (response.statusCode == 200) {
      return TVResponse.fromJson(json.decode(response.body)).tvList;
    } else {
      throw ServerException();
    }
  }

  @override
  Future<List<TVModel>> getOnTheAirTVs() => _getTVList('/tv/on_the_air');

  @override
  Future<List<TVModel>> getPopularTVs() => _getTVList('/tv/popular');

  @override
  Future<List<TVModel>> getTopRatedTVs() => _getTVList('/tv/top_rated');

  @override
  Future<List<TVModel>> getTVRecommendations(int id) =>
      _getTVList('/tv/$id/recommendations');

  @override
  Future<List<TVModel>> searchTVs(String query) =>
      _getTVList('/search/tv', '&query=${Uri.encodeQueryComponent(query)}');

  @override
  Future<TVDetailResponse> getTVDetail(int id) async {
    final response = await _get('/tv/$id');

    if (response.statusCode == 200) {
      return TVDetailResponse.fromJson(json.decode(response.body));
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
