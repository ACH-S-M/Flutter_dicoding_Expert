import 'package:ditonton/presentation/provider/on_the_air_tvs_notifier.dart';
import 'package:ditonton/presentation/widgets/tv_list_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
    Future.microtask(
        () => Provider.of<OnTheAirTvsNotifier>(context, listen: false).fetchOnTheAirTvs());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('On The Air TV Series'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Consumer<OnTheAirTvsNotifier>(
          builder: (context, data, child) => TvListView(
            state: data.state,
            tvs: data.tvs,
            message: data.message,
          ),
        ),
      ),
    );
  }
}
