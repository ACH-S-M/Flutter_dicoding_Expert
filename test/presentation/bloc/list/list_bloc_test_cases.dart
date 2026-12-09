import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kasus uji bersama untuk setiap turunan [FetchListBloc].
///
/// [stub] mengatur hasil use case, [verifyCalled] memastikan use case
/// dipanggil tepat sekali.
void fetchListBlocTests<T>({
  required String name,
  required FetchListBloc<T> Function() build,
  required void Function(Either<Failure, List<T>> result) stub,
  required void Function() verifyCalled,
  required List<T> items,
}) {
  group(name, () {
    test('initial state should be ListEmpty', () {
      expect(build().state, ListEmpty<T>());
    });

    blocTest<FetchListBloc<T>, ListState<T>>(
      'should emit [Loading, Loaded] when data is gotten successfully',
      build: () {
        stub(Right(items));
        return build();
      },
      act: (bloc) => bloc.add(const FetchListRequested()),
      expect: () => [ListLoading<T>(), ListLoaded<T>(items)],
      verify: (_) => verifyCalled(),
    );

    blocTest<FetchListBloc<T>, ListState<T>>(
      'should emit [Loading, Loaded] with empty list when there is no data',
      build: () {
        stub(Right(<T>[]));
        return build();
      },
      act: (bloc) => bloc.add(const FetchListRequested()),
      expect: () => [ListLoading<T>(), ListLoaded<T>(<T>[])],
    );

    blocTest<FetchListBloc<T>, ListState<T>>(
      'should emit [Loading, Error] when getting data is unsuccessful',
      build: () {
        stub(Left(ServerFailure('Server Failure')));
        return build();
      },
      act: (bloc) => bloc.add(const FetchListRequested()),
      expect: () => [ListLoading<T>(), ListError<T>('Server Failure')],
      verify: (_) => verifyCalled(),
    );
  });
}

/// Kasus uji bersama untuk setiap turunan [SearchListBloc].
///
/// [stub] mengatur hasil use case untuk [query] tertentu, dengan [delay]
/// opsional untuk mensimulasikan respons yang lambat.
void searchListBlocTests<T>({
  required String name,
  required SearchListBloc<T> Function() build,
  required void Function(
    String query,
    Either<Failure, List<T>> result, {
    Duration delay,
  })
  stub,
  required void Function(String query) verifyCalled,
  required List<T> items,
}) {
  const query = 'spiderman';

  group(name, () {
    test('initial state should be ListEmpty', () {
      expect(build().state, ListEmpty<T>());
    });

    blocTest<SearchListBloc<T>, ListState<T>>(
      'should emit [Loading, Loaded] when search is successful',
      build: () {
        stub(query, Right(items));
        return build();
      },
      act: (bloc) => bloc.add(const SearchQuerySubmitted(query)),
      expect: () => [ListLoading<T>(), ListLoaded<T>(items)],
      verify: (_) => verifyCalled(query),
    );

    blocTest<SearchListBloc<T>, ListState<T>>(
      'should emit [Loading, Loaded] with empty list when nothing is found',
      build: () {
        stub(query, Right(<T>[]));
        return build();
      },
      act: (bloc) => bloc.add(const SearchQuerySubmitted(query)),
      expect: () => [ListLoading<T>(), ListLoaded<T>(<T>[])],
    );

    blocTest<SearchListBloc<T>, ListState<T>>(
      'should emit [Loading, Error] when search is unsuccessful',
      build: () {
        stub(query, Left(ServerFailure('Server Failure')));
        return build();
      },
      act: (bloc) => bloc.add(const SearchQuerySubmitted(query)),
      expect: () => [ListLoading<T>(), ListError<T>('Server Failure')],
      verify: (_) => verifyCalled(query),
    );

    blocTest<SearchListBloc<T>, ListState<T>>(
      'should only emit the result of the latest query',
      build: () {
        stub('slow', Right(items), delay: const Duration(milliseconds: 100));
        stub('fast', Right(<T>[]));
        return build();
      },
      act: (bloc) => bloc
        ..add(const SearchQuerySubmitted('slow'))
        ..add(const SearchQuerySubmitted('fast')),
      wait: const Duration(milliseconds: 200),
      expect: () => [ListLoading<T>(), ListLoaded<T>(<T>[])],
    );
  });
}
