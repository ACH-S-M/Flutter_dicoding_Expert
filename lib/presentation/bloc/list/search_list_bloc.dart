import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

final class SearchQuerySubmitted extends SearchEvent {
  final String query;

  const SearchQuerySubmitted(this.query);

  @override
  List<Object?> get props => [query];
}

/// BLoC dasar untuk pencarian.
///
/// Event diproses dengan [restartable], jadi kalau pengguna mencari lagi
/// sebelum hasil sebelumnya datang, hanya hasil pencarian terakhir yang
/// ditampilkan.
abstract class SearchListBloc<T> extends Bloc<SearchEvent, ListState<T>> {
  SearchListBloc(Future<Either<Failure, List<T>>> Function(String query) search)
      : super(ListEmpty<T>()) {
    on<SearchQuerySubmitted>(
      (event, emit) async {
        emit(ListLoading<T>());
        final result = await search(event.query);
        emit(result.fold(
          (failure) => ListError<T>(failure.message),
          (items) => ListLoaded<T>(items),
        ));
      },
      transformer: restartable(),
    );
  }
}
