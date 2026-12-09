import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/episode.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/presentation/provider/tv_season_detail_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TvSeasonDetailArgs {
  final int tvId;
  final int seasonNumber;
  final String tvName;

  const TvSeasonDetailArgs({
    required this.tvId,
    required this.seasonNumber,
    required this.tvName,
  });
}

class TvSeasonDetailPage extends StatefulWidget {
  static const ROUTE_NAME = '/tv-season';

  final TvSeasonDetailArgs args;

  const TvSeasonDetailPage({super.key, required this.args});

  @override
  State<TvSeasonDetailPage> createState() => _TvSeasonDetailPageState();
}

class _TvSeasonDetailPageState extends State<TvSeasonDetailPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<TvSeasonDetailNotifier>(context, listen: false)
            .fetchSeasonDetail(widget.args.tvId, widget.args.seasonNumber));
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
      body: Consumer<TvSeasonDetailNotifier>(
        builder: (context, data, child) {
          if (data.state == RequestState.Loading) {
            return Center(child: CircularProgressIndicator());
          } else if (data.state == RequestState.Loaded &&
              data.seasonDetail != null) {
            return _SeasonContent(data.seasonDetail!);
          } else if (data.state == RequestState.Error) {
            return Center(
              key: Key('error_message'),
              child: Text(
                data.message.isNotEmpty ? data.message : 'Failed to load data',
                textAlign: TextAlign.center,
              ),
            );
          }
          return Container();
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
      itemBuilder: (context, index) {
        if (index == 0) return _buildHeader();
        if (episodes.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 32),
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

  Widget _buildHeader() {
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
                  child: season.posterPath != null
                      ? CachedNetworkImage(
                          imageUrl: '$BASE_IMAGE_URL${season.posterPath}',
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) =>
                              Icon(Icons.error),
                        )
                      : Container(
                          color: kGrey,
                          child: Icon(Icons.tv, size: 40),
                        ),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      season.name,
                      style: kHeading5,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    Text('${season.episodes.length} Episodes'),
                    if (season.airDate != null && season.airDate!.isNotEmpty)
                      Text('Aired ${season.airDate}'),
                  ],
                ),
              ),
            ],
          ),
          if (season.overview.isNotEmpty) ...[
            SizedBox(height: 16),
            Text('Overview', style: kHeading6),
            Text(season.overview),
          ],
          SizedBox(height: 16),
          Text('Episodes', style: kHeading6),
        ],
      ),
    );
  }
}

class EpisodeCard extends StatelessWidget {
  final Episode episode;

  const EpisodeCard(this.episode, {super.key});

  String _meta() {
    final parts = <String>[
      if (episode.airDate != null && episode.airDate!.isNotEmpty)
        episode.airDate!,
      if (episode.runtime != null && episode.runtime! > 0)
        '${episode.runtime}m',
      if (episode.voteAverage > 0) '★ ${episode.voteAverage.toStringAsFixed(1)}',
    ];
    return parts.join('  •  ');
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta();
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
                    child: episode.stillPath != null
                        ? CachedNetworkImage(
                            imageUrl: '$BASE_IMAGE_URL${episode.stillPath}',
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Center(child: CircularProgressIndicator()),
                            errorWidget: (context, url, error) =>
                                Icon(Icons.error),
                          )
                        : Container(
                            color: kGrey,
                            child: Icon(Icons.movie_outlined),
                          ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Episode ${episode.episodeNumber}',
                        style: kBodyText.copyWith(color: kMikadoYellow),
                      ),
                      Text(
                        episode.name,
                        style: kSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (meta.isNotEmpty)
                        Text(
                          meta,
                          style: kBodyText.copyWith(color: Colors.white70),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (episode.overview.isNotEmpty) ...[
              SizedBox(height: 8),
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
}
