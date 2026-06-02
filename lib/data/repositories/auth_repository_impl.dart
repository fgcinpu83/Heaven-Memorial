import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/supabase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._network);

  final SupabaseAuthDatasource _remote;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = await _remote.signIn(email: email, password: password);
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = await _remote.signUp(
          email: email, password: password, fullName: fullName);
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _remote.signOut();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final model = await _remote.getCurrentUser();
      return Right(model?.toEntity());
    } catch (e) {
      return Right(null);
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getProfile(String userId) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = await _remote.getProfile(userId);
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String userId,
    String? fullName,
    String? avatarUrl,
    String? lossType,
    int? daysSinceLoss,
    bool? onboardingCompleted,
  }) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = await _remote.updateProfile(
        userId: userId,
        fullName: fullName,
        avatarUrl: avatarUrl,
        lossType: lossType,
        daysSinceLoss: daysSinceLoss,
        onboardingCompleted: onboardingCompleted,
      );
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> signInWithGoogle() async {
    try {
      await _remote.signInWithGoogle();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> signInWithApple() async {
    try {
      await _remote.signInWithApple();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordReset(String email) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await _remote.sendPasswordReset(email);
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    }
  }
}
