import 'package:equatable/equatable.dart';

/// State umum untuk halaman yang menampilkan daftar data (movie / tv series).
///
/// Dipakai oleh semua [FetchListBloc] dan [SearchListBloc], sehingga widget
/// cukup memeriksa tipe state-nya dengan `switch`.
sealed class ListState<T> extends Equatable {
  const ListState();

  @override
  List<Object?> get props => [];
}

/// Belum ada permintaan data.
final class ListEmpty<T> extends ListState<T> {
  const ListEmpty();
}

final class ListLoading<T> extends ListState<T> {
  const ListLoading();
}

final class ListLoaded<T> extends ListState<T> {
  final List<T> items;

  const ListLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

final class ListError<T> extends ListState<T> {
  final String message;

  const ListError(this.message);

  @override
  List<Object?> get props => [message];
}
