import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:ditonton/data/datasources/movie_local_data_source.dart';
import 'package:ditonton/data/datasources/movie_remote_data_source.dart';
import 'package:ditonton/data/models/movie_table.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/domain/repositories/movie_repository.dart';
import 'package:ditonton/common/exception.dart';
import 'package:ditonton/common/failure.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  /// Menjalankan request remote dan memetakan exception ke [Failure].
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on ServerException {
      return Left(ServerFailure(''));
    } on SocketException {
      return Left(ConnectionFailure('Failed to connect to the network'));
    } on TlsException {
      // Ditolak SSL pinning: sertifikat server bukan milik TMDB.
      return Left(SslFailure('Certificate not valid'));
    }
  }

  @override
  Future<Either<Failure, List<Movie>>> getNowPlayingMovies() => _guard(
    () async => (await remoteDataSource.getNowPlayingMovies())
        .map((model) => model.toEntity())
        .toList(),
  );

  @override
  Future<Either<Failure, MovieDetail>> getMovieDetail(int id) => _guard(
    () async => (await remoteDataSource.getMovieDetail(id)).toEntity(),
  );

  @override
  Future<Either<Failure, List<Movie>>> getMovieRecommendations(int id) =>
      _guard(
        () async =>
            (await remoteDataSource.getMovieRecommendations(id))
                .map((model) => model.toEntity())
                .toList(),
      );

  @override
  Future<Either<Failure, List<Movie>>> getPopularMovies() => _guard(
    () async => (await remoteDataSource.getPopularMovies())
        .map((model) => model.toEntity())
        .toList(),
  );

  @override
  Future<Either<Failure, List<Movie>>> getTopRatedMovies() => _guard(
    () async => (await remoteDataSource.getTopRatedMovies())
        .map((model) => model.toEntity())
        .toList(),
  );

  @override
  Future<Either<Failure, List<Movie>>> searchMovies(String query) => _guard(
    () async =>
        (await remoteDataSource.searchMovies(query))
            .map((model) => model.toEntity())
            .toList(),
  );

  @override
  Future<Either<Failure, String>> saveWatchlist(MovieDetail movie) async {
    try {
      final result = await localDataSource.insertWatchlist(
        MovieTable.fromEntity(movie),
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, String>> removeWatchlist(MovieDetail movie) async {
    try {
      final result = await localDataSource.removeWatchlist(
        MovieTable.fromEntity(movie),
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<bool> isAddedToWatchlist(int id) async {
    try {
      final result = await localDataSource.getMovieById(id);
      return result != null;
    } on DatabaseException {
      return false;
    }
  }

  @override
  Future<Either<Failure, List<Movie>>> getWatchlistMovies() async {
    try {
      final result = await localDataSource.getWatchlistMovies();
      return Right(result.map((data) => data.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }
}
