import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/season.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/entities/tv_detail.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class TvDetailPage extends StatefulWidget {
  static const ROUTE_NAME = '/detail-tv';

  final int id;
  const TvDetailPage({super.key, required this.id});

  @override
  State<TvDetailPage> createState() => _TvDetailPageState();
}

class _TvDetailPageState extends State<TvDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<TvDetailBloc>()
      ..add(FetchTvDetail(widget.id))
      ..add(LoadTvWatchlistStatus(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TvDetailBloc, TvDetailState>(
        listenWhen: (previous, current) =>
            previous.watchlistMessage != current.watchlistMessage &&
            current.watchlistMessage.isNotEmpty,
        listener: (context, state) =>
            _showWatchlistMessage(context, state.watchlistMessage),
        builder: (context, state) {
          if (state.tvState == RequestState.Loading) {
            return Center(
              child: CircularProgressIndicator(),
            );
          } else if (state.tvState == RequestState.Loaded &&
              state.tv != null) {
            return SafeArea(
              child: TvDetailContent(
                state.tv!,
                state.recommendations,
                state.isAddedToWatchlist,
              ),
            );
          } else if (state.tvState == RequestState.Error) {
            return SafeArea(
              child: Center(
                key: Key('error_message'),
                child: Text(
                  state.message.isNotEmpty
                      ? state.message
                      : 'Failed to load data',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Container();
        },
      ),
    );
  }

  void _showWatchlistMessage(BuildContext context, String message) {
    if (message == TvDetailBloc.watchlistAddSuccessMessage ||
        message == TvDetailBloc.watchlistRemoveSuccessMessage) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } else {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            content: Text(message),
          );
        },
      );
    }
  }
}

class TvDetailContent extends StatelessWidget {
  final TvDetail tv;
  final List<Tv> recommendations;
  final bool isAddedWatchlist;

  const TvDetailContent(this.tv, this.recommendations, this.isAddedWatchlist,
      {super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: '$BASE_IMAGE_URL${tv.posterPath}',
          width: screenWidth,
          placeholder: (context, url) => Center(
            child: CircularProgressIndicator(),
          ),
          errorWidget: (context, url, error) => Icon(Icons.error),
        ),
        Container(
          margin: const EdgeInsets.only(top: 48 + 8),
          child: DraggableScrollableSheet(
            minChildSize: 0.25,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: kRichBlack,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.only(
                  left: 16,
                  top: 16,
                  right: 16,
                ),
                child: Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tv.name,
                              style: kHeading5,
                            ),
                            _WatchlistButton(
                              tv: tv,
                              isAddedWatchlist: isAddedWatchlist,
                            ),
                            if (tv.genres.isNotEmpty)
                              Text(
                                _showGenres(tv.genres),
                              ),
                            SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: _buildInfoChips(),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                RatingBarIndicator(
                                  rating: tv.voteAverage / 2,
                                  itemCount: 5,
                                  itemBuilder: (context, index) => Icon(
                                    Icons.star,
                                    color: kMikadoYellow,
                                  ),
                                  itemSize: 24,
                                ),
                                SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    tv.voteAverage.toStringAsFixed(1),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Overview',
                              style: kHeading6,
                            ),
                            Text(
                              tv.overview.isNotEmpty
                                  ? tv.overview
                                  : 'No overview available.',
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Seasons',
                              style: kHeading6,
                            ),
                            SizedBox(height: 8),
                            _SeasonList(tv: tv),
                            SizedBox(height: 16),
                            Text(
                              'Recommendations',
                              style: kHeading6,
                            ),
                            _buildRecommendations(),
                            SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        color: Colors.white,
                        height: 4,
                        width: 48,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: kRichBlack,
            foregroundColor: Colors.white,
            child: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        )
      ],
    );
  }

  List<Widget> _buildInfoChips() {
    final items = <String>[
      if (tv.firstAirDate != null && tv.firstAirDate!.length >= 4)
        tv.firstAirDate!.substring(0, 4),
      '${tv.numberOfSeasons} Seasons',
      '${tv.numberOfEpisodes} Episodes',
      if (tv.episodeRunTime.isNotEmpty) '${tv.episodeRunTime.first}m / eps',
      if (tv.status.isNotEmpty) tv.status,
    ];
    return items
        .map(
          (text) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: kDavysGrey),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(text, style: kBodyText),
          ),
        )
        .toList();
  }

  Widget _buildRecommendations() {
    return BlocBuilder<TvDetailBloc, TvDetailState>(
      builder: (context, data) {
        if (data.recommendationState == RequestState.Loading) {
          return Center(
            child: CircularProgressIndicator(),
          );
        } else if (data.recommendationState == RequestState.Error) {
          return Text(data.message);
        } else if (data.recommendationState == RequestState.Loaded) {
          if (recommendations.isEmpty) {
            return Text('No recommendations yet.');
          }
          return SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final tv = recommendations[index];
                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushReplacementNamed(
                        context,
                        TvDetailPage.ROUTE_NAME,
                        arguments: tv.id,
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.all(
                        Radius.circular(8),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: '$BASE_IMAGE_URL${tv.posterPath}',
                        width: 100,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Center(
                          child: CircularProgressIndicator(),
                        ),
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                    ),
                  ),
                );
              },
              itemCount: recommendations.length,
            ),
          );
        } else {
          return Container();
        }
      },
    );
  }

  String _showGenres(List<Genre> genres) {
    return genres.map((genre) => genre.name).join(', ');
  }
}

class _WatchlistButton extends StatelessWidget {
  final TvDetail tv;
  final bool isAddedWatchlist;

  const _WatchlistButton({required this.tv, required this.isAddedWatchlist});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: Key('watchlist_button'),
      onPressed: () {
        // Pesan hasilnya ditampilkan oleh BlocConsumer di TvDetailPage.
        context.read<TvDetailBloc>().add(
              isAddedWatchlist
                  ? RemoveTvFromWatchlist(tv)
                  : AddTvToWatchlist(tv),
            );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          isAddedWatchlist ? Icon(Icons.check) : Icon(Icons.add),
          Text('Watchlist'),
        ],
      ),
    );
  }
}

class _SeasonList extends StatelessWidget {
  final TvDetail tv;

  const _SeasonList({required this.tv});

  @override
  Widget build(BuildContext context) {
    if (tv.seasons.isEmpty) {
      return Text('No season information yet.');
    }
    return SizedBox(
      height: 210,
      child: ListView.separated(
        key: Key('season_list'),
        scrollDirection: Axis.horizontal,
        itemCount: tv.seasons.length,
        separatorBuilder: (context, index) => SizedBox(width: 8),
        itemBuilder: (context, index) =>
            SeasonCard(tvId: tv.id, tvName: tv.name, season: tv.seasons[index]),
      ),
    );
  }
}

class SeasonCard extends StatelessWidget {
  final int tvId;
  final String tvName;
  final Season season;

  const SeasonCard({
    super.key,
    required this.tvId,
    required this.tvName,
    required this.season,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          Navigator.pushNamed(
            context,
            TvSeasonDetailPage.ROUTE_NAME,
            arguments: TvSeasonDetailArgs(
              tvId: tvId,
              seasonNumber: season.seasonNumber,
              tvName: tvName,
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: season.posterPath != null
                    ? CachedNetworkImage(
                        imageUrl: '$BASE_IMAGE_URL${season.posterPath}',
                        width: 110,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      )
                    : Container(
                        width: 110,
                        color: kGrey,
                        child: Icon(Icons.tv, size: 40),
                      ),
              ),
            ),
            SizedBox(height: 4),
            Text(
              season.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: kBodyText.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              '${season.episodeCount} Episodes',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: kBodyText.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
