import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/widgets/tv_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnTheAirTvsPage extends StatefulWidget {
  static const ROUTE_NAME = '/on-the-air-tv';

  const OnTheAirTvsPage({super.key});

  @override
  State<OnTheAirTvsPage> createState() => _OnTheAirTvsPageState();
}

class _OnTheAirTvsPageState extends State<OnTheAirTvsPage> {
  @override
  void initState() {
    super.initState();
    context.read<OnTheAirTvsBloc>().add(const FetchListRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('On The Air TV Series'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: BlocBuilder<OnTheAirTvsBloc, ListState<Tv>>(
          builder: (context, state) => TvListView(state: state),
        ),
      ),
    );
  }
}
