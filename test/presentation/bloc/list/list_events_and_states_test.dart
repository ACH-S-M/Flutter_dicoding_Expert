import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('events', () {
    test('FetchListRequested instances should be equal', () {
      // ignore: prefer_const_constructors
      expect(FetchListRequested(), FetchListRequested());
      // ignore: prefer_const_constructors
      expect(FetchListRequested().props, isEmpty);
    });

    test('SearchQuerySubmitted should be compared by query', () {
      expect(
        const SearchQuerySubmitted('a'),
        isNot(const SearchQuerySubmitted('b')),
      );
      expect(const SearchQuerySubmitted('a').props, ['a']);
    });
  });

  group('states', () {
    test('states with the same values should be equal', () {
      expect(const ListLoaded<int>([1, 2]), const ListLoaded<int>([1, 2]));
      expect(const ListError<int>('x'), const ListError<int>('x'));
    });

    test('states of different item types should not be equal', () {
      expect(const ListLoading<int>(), isNot(const ListLoading<String>()));
    });
  });
}
