import 'dart:convert';

import 'package:ditonton/data/models/tv_model.dart';
import 'package:ditonton/data/models/tv_response.dart';
import 'package:ditonton/data/models/tv_table.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../json_reader.dart';

void main() {
  group('TvModel', () {
    test('should be a subclass of Tv entity', () {
      expect(testTvModel.toEntity(), testTv);
    });

    test('fromJson should handle null and missing values', () {
      final result = TvModel.fromJson({'id': 9});
      expect(result.name, '');
      expect(result.overview, '');
      expect(result.genreIds, <int>[]);
      expect(result.voteAverage, 0);
      expect(result.voteCount, 0);
      expect(result.posterPath, null);
    });

    test('toJson should produce a map that can be parsed back', () {
      expect(TvModel.fromJson(testTvModel.toJson()), testTvModel);
    });
  });

  group('TvResponse', () {
    test(
      'fromJson should return a valid model and skip items without poster',
      () {
        final Map<String, dynamic> jsonMap = json.decode(
          readJson('dummy_data/tv_popular.json'),
        );
        final result = TvResponse.fromJson(jsonMap);
        expect(result, const TvResponse(tvList: testTvModelList));
      },
    );

    test('toJson should return a JSON map containing proper data', () {
      final result = const TvResponse(tvList: testTvModelList).toJson();
      expect(result, {
        'results': [
          {
            'id': 1,
            'name': 'Name',
            'original_name': 'Original Name',
            'overview': 'Overview',
            'poster_path': '/path.jpg',
            'backdrop_path': '/path.jpg',
            'genre_ids': [18, 9648],
            'popularity': 1.0,
            'first_air_date': '2020-05-05',
            'vote_average': 1.0,
            'vote_count': 1,
          },
        ],
      });
    });
  });

  group('TvTable', () {
    test('fromEntity should map TvDetail to table', () {
      expect(TvTable.fromEntity(testTvDetail), testTvTable);
    });

    test('fromMap and toJson should be symmetrical', () {
      expect(TvTable.fromMap(testTvMap), testTvTable);
      expect(testTvTable.toJson(), testTvMap);
    });

    test('toEntity should return watchlist Tv', () {
      expect(testTvTable.toEntity(), testWatchlistTv);
    });
  });
}
