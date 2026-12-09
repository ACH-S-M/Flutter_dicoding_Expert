import 'package:ditonton/common/constants.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:ditonton/presentation/widgets/app_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ditonton/presentation/widgets/network_poster.dart';

class HomeMoviePage extends StatefulWidget {
  static const routeName = '/home';

  const HomeMoviePage({super.key});

  @override
  State<HomeMoviePage> createState() => _HomeMoviePageState();
}

class _HomeMoviePageState extends State<HomeMoviePage> {
  @override
  void initState() {
    super.initState();
    context.read<NowPlayingMoviesBloc>().add(const FetchListRequested());
    context.read<PopularMoviesBloc>().add(const FetchListRequested());
    context.read<TopRatedMoviesBloc>().add(const FetchListRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(currentRoute: HomeMoviePage.routeName),
      appBar: AppBar(
        title: Text('Ditonton'),
        actions: [
          IconButton(
            key: const Key('search_movie_button'),
            onPressed: () {
              Navigator.pushNamed(context, SearchPage.routeName);
            },
            icon: Icon(Icons.search),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Now Playing', style: kHeading6),
              BlocBuilder<NowPlayingMoviesBloc, ListState<Movie>>(
                builder: (context, state) => _buildSection(state),
              ),
              _buildSubHeading(
                title: 'Popular',
                onTap: () =>
                    Navigator.pushNamed(context, PopularMoviesPage.routeName),
              ),
              BlocBuilder<PopularMoviesBloc, ListState<Movie>>(
                builder: (context, state) => _buildSection(state),
              ),
              _buildSubHeading(
                title: 'Top Rated',
                onTap: () =>
                    Navigator.pushNamed(context, TopRatedMoviesPage.routeName),
              ),
              BlocBuilder<TopRatedMoviesBloc, ListState<Movie>>(
                builder: (context, state) => _buildSection(state),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(ListState<Movie> state) {
    return switch (state) {
      ListLoading() => Center(child: CircularProgressIndicator()),
      ListLoaded(items: final movies) => MovieList(movies),
      ListError() => Text('Failed'),
      ListEmpty() => const SizedBox.shrink(),
    };
  }

  Row _buildSubHeading({required String title, required Function() onTap}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: kHeading6,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text('See More'), Icon(Icons.arrow_forward_ios)],
            ),
          ),
        ),
      ],
    );
  }
}

class MovieList extends StatelessWidget {
  final List<Movie> movies;

  const MovieList(this.movies, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return Container(
            padding: const EdgeInsets.all(8),
            child: InkWell(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  MovieDetailPage.routeName,
                  arguments: movie.id,
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                child: NetworkPoster(movie.posterPath),
              ),
            ),
          );
        },
        itemCount: movies.length,
      ),
    );
  }
}
