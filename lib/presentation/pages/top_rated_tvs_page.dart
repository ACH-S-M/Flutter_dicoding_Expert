import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/widgets/tv_list_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TopRatedTVsPage extends StatefulWidget {
  static const routeName = '/top-rated-tv';

  const TopRatedTVsPage({super.key});

  @override
  State<TopRatedTVsPage> createState() => _TopRatedTVsPageState();
}

class _TopRatedTVsPageState extends State<TopRatedTVsPage> {
  @override
  void initState() {
    super.initState();
    context.read<TopRatedTVsBloc>().add(const FetchListRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Top Rated TV Series')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: BlocBuilder<TopRatedTVsBloc, ListState<TV>>(
          builder: (_, state) => TVListView(state: state),
        ),
      ),
    );
  }
}
