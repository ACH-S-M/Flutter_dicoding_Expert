import 'package:ditonton/common/constants.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/widgets/tv_card_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchTvPage extends StatelessWidget {
  static const ROUTE_NAME = '/search-tv';

  const SearchTvPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search TV Series'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: Key('search_tv_field'),
              onSubmitted: (query) {
                if (query.trim().isEmpty) return;
                context
                    .read<SearchTvsBloc>()
                    .add(SearchQuerySubmitted(query.trim()));
              },
              decoration: InputDecoration(
                hintText: 'Search title',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
            ),
            SizedBox(height: 16),
            Text(
              'Search Result',
              style: kHeading6,
            ),
            Expanded(
              child: BlocBuilder<SearchTvsBloc, ListState<Tv>>(
                builder: (context, state) {
                  return switch (state) {
                    ListLoading() => Center(
                        child: CircularProgressIndicator(),
                      ),
                    ListLoaded(items: final result) when result.isEmpty =>
                      Center(
                        key: Key('empty_message'),
                        child: Text('No TV series found'),
                      ),
                    ListLoaded(items: final result) => ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemBuilder: (context, index) => TvCard(result[index]),
                        itemCount: result.length,
                      ),
                    ListError(:final message) => Center(
                        key: Key('error_message'),
                        child: Text(
                          message.isNotEmpty ? message : 'Failed to load data',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ListEmpty() => Container(),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
