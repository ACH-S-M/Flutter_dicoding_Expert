import 'package:ditonton/domain/repositories/tv_repository.dart';

class GetTVWatchlistStatus {
  final TVRepository repository;

  GetTVWatchlistStatus(this.repository);

  Future<bool> execute(int id) async {
    return repository.isAddedToWatchlist(id);
  }
}
