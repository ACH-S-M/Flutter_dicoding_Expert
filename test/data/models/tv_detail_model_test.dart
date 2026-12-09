import 'dart:convert';

import 'package:ditonton/data/models/season_detail_model.dart';
import 'package:ditonton/data/models/tv_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../json_reader.dart';

void main() {
  group('TvDetailResponse', () {
    test('fromJson should return a valid model', () {
      final Map<String, dynamic> jsonMap = json.decode(
        readJson('dummy_data/tv_detail.json'),
      );
      expect(TvDetailResponse.fromJson(jsonMap), testTvDetailResponse);
    });

    test('toJson should produce a map that can be parsed back', () {
      expect(
        TvDetailResponse.fromJson(testTvDetailResponse.toJson()),
        testTvDetailResponse,
      );
    });

    test('toEntity should return TvDetail entity with seasons', () {
      expect(testTvDetailResponse.toEntity(), testTvDetail);
    });

    test('fromJson should handle null and missing values', () {
      final result = TvDetailResponse.fromJson({'id': 5});
      expect(result.genres, isEmpty);
      expect(result.seasons, isEmpty);
      expect(result.episodeRunTime, isEmpty);
      expect(result.status, '');
      expect(result.numberOfSeasons, 0);
    });
  });

  group('SeasonDetailResponse', () {
    test('fromJson should return a valid model', () {
      final Map<String, dynamic> jsonMap = json.decode(
        readJson('dummy_data/tv_season_detail.json'),
      );
      expect(SeasonDetailResponse.fromJson(jsonMap), testSeasonDetailResponse);
    });

    test('toJson should produce a map that can be parsed back', () {
      expect(
        SeasonDetailResponse.fromJson(testSeasonDetailResponse.toJson()),
        testSeasonDetailResponse,
      );
    });

    test('toEntity should return SeasonDetail entity with episodes', () {
      expect(testSeasonDetailResponse.toEntity(), testSeasonDetail);
    });

    test('fromJson should handle missing episodes', () {
      final result = SeasonDetailResponse.fromJson({'id': 3});
      expect(result.episodes, isEmpty);
      expect(result.name, '');
    });
  });
}
