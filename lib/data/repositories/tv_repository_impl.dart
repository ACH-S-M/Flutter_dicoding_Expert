import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:ditonton/common/exception.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/data/datasources/tv_local_data_source.dart';
import 'package:ditonton/data/datasources/tv_remote_data_source.dart';
import 'package:ditonton/data/models/tv_model.dart';
import 'package:ditonton/data/models/tv_table.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/entities/tv_detail.dart';
import 'package:ditonton/domain/repositories/tv_repository.dart';
import 'package:http/http.dart' as http;

class TVRepositoryImpl implements TVRepository {
  final TVRemoteDataSource remoteDataSource;
  final TVLocalDataSource localDataSource;

  TVRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  static const _connectionFailureMessage = 'Failed to connect to the network';
  static const _sslFailureMessage = 'Certificate not valid';

  /// Menjalankan request remote dan memetakan exception ke [Failure].
  /// `http.ClientException` ditangani juga karena di web koneksi gagal tidak
  /// melempar `SocketException`.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on ServerException {
      return Left(ServerFailure(''));
    } on SocketException {
      return Left(ConnectionFailure(_connectionFailureMessage));
    } on http.ClientException {
      return Left(ConnectionFailure(_connectionFailureMessage));
    } on TlsException {
      // Ditolak SSL pinning: sertifikat server bukan milik TMDB.
      return Left(SslFailure(_sslFailureMessage));
    }
  }

  List<TV> _toEntities(List<TVModel> models) =>
      models.map((model) => model.toEntity()).toList();

  @override
  Future<Either<Failure, List<TV>>> getOnTheAirTVs() =>
      _guard(() async => _toEntities(await remoteDataSource.getOnTheAirTVs()));

  @override
  Future<Either<Failure, List<TV>>> getPopularTVs() =>
      _guard(() async => _toEntities(await remoteDataSource.getPopularTVs()));

  @override
  Future<Either<Failure, List<TV>>> getTopRatedTVs() =>
      _guard(() async => _toEntities(await remoteDataSource.getTopRatedTVs()));

  @override
  Future<Either<Failure, TVDetail>> getTVDetail(int id) =>
      _guard(() async => (await remoteDataSource.getTVDetail(id)).toEntity());

  @override
  Future<Either<Failure, List<TV>>> getTVRecommendations(int id) => _guard(
    () async => _toEntities(await remoteDataSource.getTVRecommendations(id)),
  );

  @override
  Future<Either<Failure, SeasonDetail>> getSeasonDetail(
    int tvId,
    int seasonNumber,
  ) => _guard(
    () async =>
        (await remoteDataSource.getSeasonDetail(tvId, seasonNumber)).toEntity(),
  );

  @override
  Future<Either<Failure, List<TV>>> searchTVs(String query) =>
      _guard(() async => _toEntities(await remoteDataSource.searchTVs(query)));

  @override
  Future<Either<Failure, String>> saveWatchlist(TVDetail tv) async {
    try {
      final result = await localDataSource.insertWatchlist(
        TVTable.fromEntity(tv),
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, String>> removeWatchlist(TVDetail tv) async {
    try {
      final result = await localDataSource.removeWatchlist(
        TVTable.fromEntity(tv),
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<bool> isAddedToWatchlist(int id) async {
    try {
      final result = await localDataSource.getTVById(id);
      return result != null;
    } on DatabaseException {
      return false;
    }
  }

  @override
  Future<Either<Failure, List<TV>>> getWatchlistTVs() async {
    try {
      final result = await localDataSource.getWatchlistTVs();
      return Right(result.map((data) => data.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }
}
