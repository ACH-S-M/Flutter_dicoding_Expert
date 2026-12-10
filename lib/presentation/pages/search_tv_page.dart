import 'package:ditonton/common/constants.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/widgets/tv_card_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SearchTVPage extends StatelessWidget {
  static const routeName = '/search-tv';

  const SearchTVPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Search TV Series')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: Key('search_tv_field'),
              onSubmitted: (query) {
                if (query.trim().isEmpty) return;
                context.read<SearchTVsBloc>().add(
                  SearchQuerySubmitted(query.trim()),
                );
              },
              decoration: InputDecoration(
                hintText: 'Search title',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
            ),
            SizedBox(height: 16),
            Text('Search Result', style: heading6),
            Expanded(
              child: BlocBuilder<SearchTVsBloc, ListState<TV>>(
                builder: (context, state) {
                  return switch (state) {
                    ListLoading() => Center(child: CircularProgressIndicator()),
                    ListLoaded(items: final result) when result.isEmpty =>
                      Center(
                        key: Key('empty_message'),
                        child: Text('No TV series found'),
                      ),
                    ListLoaded(items: final result) => ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemBuilder: (_, index) => TVCard(result[index]),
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
