import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/widgets/tv_card_list.dart';
import 'package:flutter/material.dart';

/// Daftar TV series vertikal dengan state loading / error / kosong,
/// dipakai oleh halaman popular, top rated, on the air, dan watchlist.
class TvListView extends StatelessWidget {
  final ListState<Tv> state;
  final String emptyMessage;

  const TvListView({
    super.key,
    required this.state,
    this.emptyMessage = 'No TV series found',
  });

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ListLoading() => Center(
          child: CircularProgressIndicator(),
        ),
      ListLoaded(items: final tvs) when tvs.isEmpty => Center(
          key: Key('empty_message'),
          child: Text(emptyMessage, textAlign: TextAlign.center),
        ),
      ListLoaded(items: final tvs) => ListView.builder(
          itemBuilder: (context, index) => TvCard(tvs[index]),
          itemCount: tvs.length,
        ),
      ListError(:final message) => Center(
          key: Key('error_message'),
          child: Text(
            message.isNotEmpty ? message : 'Failed to load data',
            textAlign: TextAlign.center,
          ),
        ),
      ListEmpty() => const SizedBox.shrink(),
    };
  }
}
