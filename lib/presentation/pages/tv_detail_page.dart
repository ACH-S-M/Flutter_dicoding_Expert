import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/season.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/entities/tv_detail.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:ditonton/presentation/widgets/detail_sheet.dart';
import 'package:ditonton/presentation/widgets/network_poster.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TVDetailPage extends StatefulWidget {
  static const routeName = '/detail-tv';

  final int id;
  const TVDetailPage({super.key, required this.id});

  @override
  State<TVDetailPage> createState() => _TVDetailPageState();
}

class _TVDetailPageState extends State<TVDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<TVDetailBloc>()
      ..add(FetchTVDetail(widget.id))
      ..add(LoadTVWatchlistStatus(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TVDetailBloc, TVDetailState>(
        listenWhen: (previous, current) =>
            previous.watchlistMessage != current.watchlistMessage &&
            current.watchlistMessage.isNotEmpty,
        listener: (context, state) =>
            _showWatchlistMessage(context, state.watchlistMessage),
        builder: (_, state) {
          if (state.tvState == RequestState.loading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.tvState == RequestState.loaded && state.tv != null) {
            return SafeArea(
              child: TVDetailContent(
                state.tv!,
                state.recommendations,
                state.isAddedToWatchlist,
              ),
            );
          } else if (state.tvState == RequestState.error) {
            return SafeArea(child: _ErrorMessage(state.message));
          }
          return Container();
        },
      ),
    );
  }

  void _showWatchlistMessage(BuildContext context, String message) {
    if (message == TVDetailBloc.watchlistAddSuccessMessage ||
        message == TVDetailBloc.watchlistRemoveSuccessMessage) {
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

class _ErrorMessage extends StatelessWidget {
  final String message;

  const _ErrorMessage(this.message);

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const Key('error_message'),
      child: Text(
        message.isNotEmpty ? message : 'Failed to load data',
        textAlign: TextAlign.center,
      ),
    );
  }
}

class TVDetailContent extends StatelessWidget {
  final TVDetail tv;
  final List<TV> recommendations;
  final bool isAddedWatchlist;

  const TVDetailContent(
    this.tv,
    this.recommendations,
    this.isAddedWatchlist, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DetailSheet(
      posterPath: tv.posterPath,
      children: [
        Text(tv.name, style: heading5),
        WatchlistButton(
          isAddedWatchlist: isAddedWatchlist,
          // Pesan hasilnya ditampilkan oleh BlocConsumer di TVDetailPage.
          onPressed: () => context.read<TVDetailBloc>().add(
            isAddedWatchlist ? RemoveTVFromWatchlist(tv) : AddTVToWatchlist(tv),
          ),
        ),
        if (tv.genres.isNotEmpty) Text(_showGenres(tv.genres)),
        const SizedBox(height: 4),
        Wrap(spacing: 8, runSpacing: 4, children: _buildInfoChips()),
        const SizedBox(height: 4),
        RatingRow(
          voteAverage: tv.voteAverage,
          label: tv.voteAverage.toStringAsFixed(1),
        ),
        const SizedBox(height: 16),
        Text('Overview', style: heading6),
        Text(tv.overview.isNotEmpty ? tv.overview : 'No overview available.'),
        const SizedBox(height: 16),
        Text('Seasons', style: heading6),
        const SizedBox(height: 8),
        _SeasonList(tv: tv),
        const SizedBox(height: 16),
        Text('Recommendations', style: heading6),
        _TVRecommendations(recommendations),
        const SizedBox(height: 16),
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
    return items.map((text) => _InfoChip(text)).toList();
  }

  String _showGenres(List<Genre> genres) {
    return genres.map((genre) => genre.name).join(', ');
  }
}

class _InfoChip extends StatelessWidget {
  final String text;

  const _InfoChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: davysGrey),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: bodyText),
    );
  }
}

class _TVRecommendations extends StatelessWidget {
  final List<TV> recommendations;

  const _TVRecommendations(this.recommendations);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TVDetailBloc, TVDetailState>(
      builder: (_, state) => switch (state.recommendationState) {
        RequestState.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        RequestState.error => Text(state.message),
        RequestState.loaded when recommendations.isEmpty => const Text(
          'No recommendations yet.',
        ),
        RequestState.loaded => RecommendationList(
          routeName: TVDetailPage.routeName,
          items: [
            for (final tv in recommendations)
              (id: tv.id, posterPath: tv.posterPath),
          ],
        ),
        RequestState.empty => Container(),
      },
    );
  }
}

class _SeasonList extends StatelessWidget {
  final TVDetail tv;

  const _SeasonList({required this.tv});

  @override
  Widget build(BuildContext context) {
    if (tv.seasons.isEmpty) {
      return const Text('No season information yet.');
    }
    return SizedBox(
      height: 210,
      child: ListView.separated(
        key: const Key('season_list'),
        scrollDirection: Axis.horizontal,
        itemCount: tv.seasons.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) =>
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
        onTap: () => Navigator.pushNamed(
          context,
          TVSeasonDetailPage.routeName,
          arguments: TVSeasonDetailArgs(
            tvId: tvId,
            seasonNumber: season.seasonNumber,
            tvName: tvName,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: NetworkPoster(
                  season.posterPath,
                  width: 110,
                  fit: BoxFit.cover,
                  fallbackIconSize: 40,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              season.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyText.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              '${season.episodeCount} Episodes',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyText.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
