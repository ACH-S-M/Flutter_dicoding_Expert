import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/widgets/tv_card_list.dart';
import 'package:flutter/material.dart';

/// Daftar TV series vertikal dengan state loading / error / kosong,
/// dipakai oleh halaman popular, top rated, on the air, dan watchlist.
class TvListView extends StatelessWidget {
  final RequestState state;
  final List<Tv> tvs;
  final String message;
  final String emptyMessage;

  const TvListView({
    super.key,
    required this.state,
    required this.tvs,
    required this.message,
    this.emptyMessage = 'No TV series found',
  });

  @override
  Widget build(BuildContext context) {
    if (state == RequestState.Loading) {
      return Center(
        child: CircularProgressIndicator(),
      );
    } else if (state == RequestState.Loaded) {
      if (tvs.isEmpty) {
        return Center(
          key: Key('empty_message'),
          child: Text(emptyMessage, textAlign: TextAlign.center),
        );
      }
      return ListView.builder(
        itemBuilder: (context, index) => TvCard(tvs[index]),
        itemCount: tvs.length,
      );
    } else {
      return Center(
        key: Key('error_message'),
        child: Text(
          message.isNotEmpty ? message : 'Failed to load data',
          textAlign: TextAlign.center,
        ),
      );
    }
  }
}
