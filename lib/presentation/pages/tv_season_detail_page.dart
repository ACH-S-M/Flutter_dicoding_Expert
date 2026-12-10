import 'package:ditonton/common/constants.dart';
import 'package:ditonton/domain/entities/episode.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/presentation/bloc/tv/tv_season_detail/tv_season_detail_bloc.dart';
import 'package:ditonton/presentation/widgets/network_poster.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TVSeasonDetailArgs {
  final int tvId;
  final int seasonNumber;
  final String tvName;

  const TVSeasonDetailArgs({
    required this.tvId,
    required this.seasonNumber,
    required this.tvName,
  });
}

class TVSeasonDetailPage extends StatefulWidget {
  static const routeName = '/tv-season';

  final TVSeasonDetailArgs args;

  const TVSeasonDetailPage({super.key, required this.args});

  @override
  State<TVSeasonDetailPage> createState() => _TVSeasonDetailPageState();
}

class _TVSeasonDetailPageState extends State<TVSeasonDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<TVSeasonDetailBloc>().add(
      FetchTVSeasonDetail(
        tvId: widget.args.tvId,
        seasonNumber: widget.args.seasonNumber,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.args.tvName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: BlocBuilder<TVSeasonDetailBloc, TVSeasonDetailState>(
        builder: (_, state) {
          return switch (state) {
            TVSeasonDetailLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            TVSeasonDetailLoaded(:final season) => _SeasonContent(season),
            TVSeasonDetailError(:final message) => Center(
              key: const Key('error_message'),
              child: Text(
                message.isNotEmpty ? message : 'Failed to load data',
                textAlign: TextAlign.center,
              ),
            ),
            TVSeasonDetailEmpty() => Container(),
          };
        },
      ),
    );
  }
}

class _SeasonContent extends StatelessWidget {
  final SeasonDetail season;

  const _SeasonContent(this.season);

  @override
  Widget build(BuildContext context) {
    final episodes = season.episodes;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: episodes.isEmpty ? 2 : episodes.length + 1,
      itemBuilder: (_, index) {
        if (index == 0) return _SeasonHeader(season);
        if (episodes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(
              key: Key('empty_message'),
              child: Text('No episode information yet'),
            ),
          );
        }
        return EpisodeCard(episodes[index - 1]);
      },
    );
  }
}

class _SeasonHeader extends StatelessWidget {
  final SeasonDetail season;

  const _SeasonHeader(this.season);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 90,
                  height: 135,
                  child: NetworkPoster(
                    season.posterPath,
                    fit: BoxFit.cover,
                    fallbackIconSize: 40,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: _buildSummary()),
            ],
          ),
          if (season.overview.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Overview', style: heading6),
            Text(season.overview),
          ],
          const SizedBox(height: 16),
          Text('Episodes', style: heading6),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          season.name,
          style: heading5,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text('${season.episodes.length} Episodes'),
        if (season.airDate != null && season.airDate!.isNotEmpty)
          Text('Aired ${season.airDate}'),
      ],
    );
  }
}

class EpisodeCard extends StatelessWidget {
  final Episode episode;

  const EpisodeCard(this.episode, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 120,
                    height: 68,
                    child: NetworkPoster(
                      episode.stillPath,
                      fit: BoxFit.cover,
                      fallbackIcon: Icons.movie_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildSummary()),
              ],
            ),
            if (episode.overview.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                episode.overview,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    final meta = _meta();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Episode ${episode.episodeNumber}',
          style: bodyText.copyWith(color: mikadoYellow),
        ),
        Text(
          episode.name,
          style: subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (meta.isNotEmpty)
          Text(
            meta,
            style: bodyText.copyWith(color: Colors.white70),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  String _meta() {
    final parts = <String>[
      if (episode.airDate != null && episode.airDate!.isNotEmpty)
        episode.airDate!,
      if (episode.runtime != null && episode.runtime! > 0)
        '${episode.runtime}m',
      if (episode.voteAverage > 0)
        '★ ${episode.voteAverage.toStringAsFixed(1)}',
    ];
    return parts.join('  •  ');
  }
}
