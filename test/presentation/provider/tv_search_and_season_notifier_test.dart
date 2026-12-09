import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/usecases/get_season_detail.dart';
import 'package:ditonton/domain/usecases/search_tvs.dart';
import 'package:ditonton/presentation/provider/tv_search_notifier.dart';
import 'package:ditonton/presentation/provider/tv_season_detail_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import 'tv_search_and_season_notifier_test.mocks.dart';

@GenerateMocks([SearchTvs, GetSeasonDetail])
void main() {
  group('TvSearchNotifier', () {
    late TvSearchNotifier provider;
    late MockSearchTvs mockSearchTvs;
    late int listenerCallCount;
    const tQuery = 'name';

    setUp(() {
      listenerCallCount = 0;
      mockSearchTvs = MockSearchTvs();
      provider = TvSearchNotifier(searchTvs: mockSearchTvs)
        ..addListener(() => listenerCallCount++);
    });

    test('should change state to loading when usecase is called', () {
      when(mockSearchTvs.execute(tQuery))
          .thenAnswer((_) async => Right(testTvList));
      provider.fetchTvSearch(tQuery);
      expect(provider.state, RequestState.Loading);
    });

    test('should change search result data when data is gotten successfully',
        () async {
      when(mockSearchTvs.execute(tQuery))
          .thenAnswer((_) async => Right(testTvList));
      await provider.fetchTvSearch(tQuery);
      expect(provider.state, RequestState.Loaded);
      expect(provider.searchResult, testTvList);
      expect(listenerCallCount, 2);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockSearchTvs.execute(tQuery))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      await provider.fetchTvSearch(tQuery);
      expect(provider.state, RequestState.Error);
      expect(provider.message, 'Server Failure');
      expect(listenerCallCount, 2);
    });
  });

  group('TvSeasonDetailNotifier', () {
    late TvSeasonDetailNotifier provider;
    late MockGetSeasonDetail mockGetSeasonDetail;

    setUp(() {
      mockGetSeasonDetail = MockGetSeasonDetail();
      provider = TvSeasonDetailNotifier(getSeasonDetail: mockGetSeasonDetail);
    });

    test('should change state to loading when usecase is called', () {
      when(mockGetSeasonDetail.execute(1, 1))
          .thenAnswer((_) async => Right(testSeasonDetail));
      provider.fetchSeasonDetail(1, 1);
      expect(provider.state, RequestState.Loading);
    });

    test('should change season detail when data is gotten successfully',
        () async {
      when(mockGetSeasonDetail.execute(1, 1))
          .thenAnswer((_) async => Right(testSeasonDetail));
      await provider.fetchSeasonDetail(1, 1);
      expect(provider.state, RequestState.Loaded);
      expect(provider.seasonDetail, testSeasonDetail);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetSeasonDetail.execute(1, 1))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      await provider.fetchSeasonDetail(1, 1);
      expect(provider.state, RequestState.Error);
      expect(provider.message, 'Server Failure');
    });
  });
}
