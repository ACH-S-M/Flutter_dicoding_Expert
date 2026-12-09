import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/usecases/get_season_detail.dart';
import 'package:flutter/foundation.dart';

class TvSeasonDetailNotifier extends ChangeNotifier {
  final GetSeasonDetail getSeasonDetail;

  TvSeasonDetailNotifier({required this.getSeasonDetail});

  RequestState _state = RequestState.Empty;
  RequestState get state => _state;

  SeasonDetail? _seasonDetail;
  SeasonDetail? get seasonDetail => _seasonDetail;

  String _message = '';
  String get message => _message;

  Future<void> fetchSeasonDetail(int tvId, int seasonNumber) async {
    _state = RequestState.Loading;
    notifyListeners();

    final result = await getSeasonDetail.execute(tvId, seasonNumber);
    result.fold(
      (failure) {
        _message = failure.message;
        _state = RequestState.Error;
      },
      (data) {
        _seasonDetail = data;
        _state = RequestState.Loaded;
      },
    );
    notifyListeners();
  }
}
