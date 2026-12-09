import 'dart:convert';

import 'package:ditonton/data/models/movie_detail_model.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../json_reader.dart';

void main() {
  late MovieDetailResponse model;

  setUp(() {
    final Map<String, dynamic> jsonMap = json.decode(
      readJson('dummy_data/movie_detail.json'),
    );
    model = MovieDetailResponse.fromJson(jsonMap);
  });

  test('fromJson should read every field from the API response', () {
    expect(model.id, 1);
    expect(model.title, 'Title');
    expect(model.originalTitle, 'Original Title');
    expect(model.imdbId, 'imdb1');
    expect(model.budget, 100);
    expect(model.popularity, 1.0);
    expect(model.genres.single.name, 'Action');
  });

  test('toJson should produce a map that can be parsed back', () {
    final result = model.toJson();

    expect(result['id'], 1);
    expect(result['poster_path'], '/path.jpg');
    expect(result['genres'], [
      {'id': 1, 'name': 'Action'},
    ]);
    expect(MovieDetailResponse.fromJson(result), model);
  });

  test('toEntity should map the fields used by the app', () {
    final entity = model.toEntity();

    expect(entity.id, model.id);
    expect(entity.title, model.title);
    expect(entity.runtime, model.runtime);
    expect(entity.voteAverage, model.voteAverage);
    expect(entity.genres, const [Genre(id: 1, name: 'Action')]);
  });
}
