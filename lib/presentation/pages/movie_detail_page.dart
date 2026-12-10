import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/widgets/detail_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class MovieDetailPage extends StatefulWidget {
  static const routeName = '/detail';

  final int id;
  const MovieDetailPage({super.key, required this.id});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<MovieDetailBloc>()
      ..add(FetchMovieDetail(widget.id))
      ..add(LoadMovieWatchlistStatus(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<MovieDetailBloc, MovieDetailState>(
        listenWhen: (previous, current) =>
            previous.watchlistMessage != current.watchlistMessage &&
            current.watchlistMessage.isNotEmpty,
        listener: (context, state) =>
            _showWatchlistMessage(context, state.watchlistMessage),
        builder: (_, state) {
          if (state.movieState == RequestState.loading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.movieState == RequestState.loaded &&
              state.movie != null) {
            return SafeArea(
              child: MovieDetailContent(
                state.movie!,
                state.recommendations,
                state.isAddedToWatchlist,
              ),
            );
          } else {
            return Text(state.message);
          }
        },
      ),
    );
  }

  void _showWatchlistMessage(BuildContext context, String message) {
    if (message == MovieDetailBloc.watchlistAddSuccessMessage ||
        message == MovieDetailBloc.watchlistRemoveSuccessMessage) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(content: Text(message)),
      );
    }
  }
}

class MovieDetailContent extends StatelessWidget {
  final MovieDetail movie;
  final List<Movie> recommendations;
  final bool isAddedWatchlist;

  const MovieDetailContent(
    this.movie,
    this.recommendations,
    this.isAddedWatchlist, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DetailSheet(
      posterPath: movie.posterPath,
      children: [
        Text(movie.title, style: heading5),
        WatchlistButton(
          isAddedWatchlist: isAddedWatchlist,
          // Pesan hasilnya ditampilkan oleh BlocConsumer di MovieDetailPage.
          onPressed: () => context.read<MovieDetailBloc>().add(
            isAddedWatchlist
                ? RemoveMovieFromWatchlist(movie)
                : AddMovieToWatchlist(movie),
          ),
        ),
        Text(_showGenres(movie.genres)),
        Text(_showDuration(movie.runtime)),
        RatingRow(
          voteAverage: movie.voteAverage,
          label: '${movie.voteAverage}',
        ),
        const SizedBox(height: 16),
        Text('Overview', style: heading6),
        Text(movie.overview),
        const SizedBox(height: 16),
        Text('Recommendations', style: heading6),
        _MovieRecommendations(recommendations),
      ],
    );
  }

  String _showGenres(List<Genre> genres) {
    return genres.map((genre) => genre.name).join(', ');
  }

  String _showDuration(int runtime) {
    final int hours = runtime ~/ 60;
    final int minutes = runtime % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}

class _MovieRecommendations extends StatelessWidget {
  final List<Movie> recommendations;

  const _MovieRecommendations(this.recommendations);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieDetailBloc, MovieDetailState>(
      builder: (_, state) => switch (state.recommendationState) {
        RequestState.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        RequestState.error => Text(state.message),
        RequestState.loaded => RecommendationList(
          routeName: MovieDetailPage.routeName,
          items: [
            for (final movie in recommendations)
              (id: movie.id, posterPath: movie.posterPath),
          ],
        ),
        RequestState.empty => Container(),
      },
    );
  }
}
