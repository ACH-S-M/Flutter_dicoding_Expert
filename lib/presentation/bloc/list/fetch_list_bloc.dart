import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class FetchListEvent extends Equatable {
  const FetchListEvent();

  @override
  List<Object?> get props => [];
}

/// Minta data daftar dimuat (ulang).
final class FetchListRequested extends FetchListEvent {
  const FetchListRequested();
}

/// BLoC dasar untuk memuat daftar data tanpa parameter, misalnya
/// popular movies atau watchlist tv series.
///
/// Setiap daftar dibuat sebagai subclass tersendiri agar punya tipe sendiri
/// ketika dicari lewat `context.read` / `BlocBuilder`.
abstract class FetchListBloc<T> extends Bloc<FetchListEvent, ListState<T>> {
  FetchListBloc(Future<Either<Failure, List<T>>> Function() fetch)
    : super(ListEmpty<T>()) {
    on<FetchListRequested>((event, emit) async {
      emit(ListLoading<T>());
      final result = await fetch();
      emit(
        result.fold(
          (failure) => ListError<T>(failure.message),
          (items) => ListLoaded<T>(items),
        ),
      );
    });
  }
}
