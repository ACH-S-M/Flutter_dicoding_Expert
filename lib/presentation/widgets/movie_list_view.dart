import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/widgets/movie_card_list.dart';
import 'package:flutter/material.dart';

/// Daftar movie vertikal dengan state loading / error,
/// dipakai oleh halaman popular, top rated, dan watchlist movie.
class MovieListView extends StatelessWidget {
  final ListState<Movie> state;

  const MovieListView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ListLoading() => Center(
          child: CircularProgressIndicator(),
        ),
      ListLoaded(items: final movies) => ListView.builder(
          itemBuilder: (context, index) => MovieCard(movies[index]),
          itemCount: movies.length,
        ),
      ListError(:final message) => Center(
          key: Key('error_message'),
          child: Text(message),
        ),
      ListEmpty() => const SizedBox.shrink(),
    };
  }
}
