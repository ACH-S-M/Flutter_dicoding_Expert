import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/usecases/get_watchlist_tvs.dart';
import 'package:flutter/foundation.dart';

class WatchlistTvNotifier extends ChangeNotifier {
  final GetWatchlistTvs usecase;

  WatchlistTvNotifier(this.usecase);

  RequestState _state = RequestState.Empty;
  RequestState get state => _state;

  List<Tv> _tvs = [];
  List<Tv> get tvs => _tvs;

  String _message = '';
  String get message => _message;

  Future<void> fetchWatchlistTvs() async {
    _state = RequestState.Loading;
    notifyListeners();

    final result = await usecase.execute();
    result.fold(
      (failure) {
        _message = failure.message;
        _state = RequestState.Error;
      },
      (tvsData) {
        _tvs = tvsData;
        _state = RequestState.Loaded;
      },
    );
    notifyListeners();
  }
}
