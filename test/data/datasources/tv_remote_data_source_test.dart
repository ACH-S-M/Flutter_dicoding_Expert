import 'dart:convert';

import 'package:ditonton/common/exception.dart';
import 'package:ditonton/data/datasources/tv_remote_data_source.dart';
import 'package:ditonton/data/models/season_detail_model.dart';
import 'package:ditonton/data/models/tv_detail_model.dart';
import 'package:ditonton/data/models/tv_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

import '../../helpers/test_helper.mocks.dart';
import '../../json_reader.dart';

void main() {
  const apiKey = 'api_key=2174d146bb9c0eab47529b2e77d6b526';
  const baseUrl = 'https://api.themoviedb.org/3';

  late TvRemoteDataSourceImpl dataSource;
  late MockHttpClient mockHttpClient;

  setUp(() {
    mockHttpClient = MockHttpClient();
    dataSource = TvRemoteDataSourceImpl(client: mockHttpClient);
  });

  void testTvList({
    required String description,
    required String url,
    required String fixture,
    required Future<dynamic> Function() call,
  }) {
    group(description, () {
      final uri = Uri.parse(url);
      final tTvList = TvResponse.fromJson(
        json.decode(readJson('dummy_data/$fixture')),
      ).tvList;

      test(
        'should return list of TvModel when the response code is 200',
        () async {
          when(mockHttpClient.get(uri)).thenAnswer(
            (_) async => http.Response(readJson('dummy_data/$fixture'), 200),
          );
          final result = await call();
          expect(result, equals(tTvList));
        },
      );

      test(
        'should throw ServerException when the response code is not 200',
        () async {
          when(mockHttpClient.get(uri))
              .thenAnswer((_) async => http.Response('Not Found', 404));
          expect(() => call(), throwsA(isA<ServerException>()));
        },
      );
    });
  }

  testTvList(
    description: 'get On The Air TV Series',
    url: '$baseUrl/tv/on_the_air?$apiKey',
    fixture: 'tv_on_the_air.json',
    call: () => dataSource.getOnTheAirTvs(),
  );
  testTvList(
    description: 'get Popular TV Series',
    url: '$baseUrl/tv/popular?$apiKey',
    fixture: 'tv_popular.json',
    call: () => dataSource.getPopularTvs(),
  );
  testTvList(
    description: 'get Top Rated TV Series',
    url: '$baseUrl/tv/top_rated?$apiKey',
    fixture: 'tv_top_rated.json',
    call: () => dataSource.getTopRatedTvs(),
  );
  testTvList(
    description: 'get TV Series recommendations',
    url: '$baseUrl/tv/1/recommendations?$apiKey',
    fixture: 'tv_recommendations.json',
    call: () => dataSource.getTvRecommendations(1),
  );
  testTvList(
    description: 'search TV Series',
    url: '$baseUrl/search/tv?$apiKey&query=breaking+bad',
    fixture: 'tv_search.json',
    call: () => dataSource.searchTvs('breaking bad'),
  );

  group('get TV Series detail', () {
    final url = Uri.parse('$baseUrl/tv/1?$apiKey');
    final tTvDetail = TvDetailResponse.fromJson(
      json.decode(readJson('dummy_data/tv_detail.json')),
    );

    test(
      'should return TvDetailResponse when the response code is 200',
      () async {
        when(mockHttpClient.get(url)).thenAnswer(
          (_) async =>
              http.Response(readJson('dummy_data/tv_detail.json'), 200),
        );
        final result = await dataSource.getTvDetail(1);
        expect(result, equals(tTvDetail));
      },
    );

    test(
      'should throw ServerException when the response code is not 200',
      () async {
        when(mockHttpClient.get(url))
            .thenAnswer((_) async => http.Response('Not Found', 404));
        expect(
          () => dataSource.getTvDetail(1),
          throwsA(isA<ServerException>()),
        );
      },
    );
  });

  group('get season detail', () {
    final url = Uri.parse('$baseUrl/tv/1/season/1?$apiKey');
    final tSeason = SeasonDetailResponse.fromJson(
      json.decode(readJson('dummy_data/tv_season_detail.json')),
    );

    test(
      'should return SeasonDetailResponse when the response code is 200',
      () async {
        when(mockHttpClient.get(url)).thenAnswer(
          (_) async =>
              http.Response(readJson('dummy_data/tv_season_detail.json'), 200),
        );
        final result = await dataSource.getSeasonDetail(1, 1);
        expect(result, equals(tSeason));
      },
    );

    test(
      'should throw ServerException when the response code is not 200',
      () async {
        when(mockHttpClient.get(url))
            .thenAnswer((_) async => http.Response('Not Found', 404));
        expect(
          () => dataSource.getSeasonDetail(1, 1),
          throwsA(isA<ServerException>()),
        );
      },
    );
  });
}
