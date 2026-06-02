import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Signs in with email and password.
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  });

  /// Registers a new account.
  Future<Either<Failure, UserEntity>> signUp({
    required String email,
    required String password,
    required String fullName,
  });

  /// Signs the current user out.
  Future<Either<Failure, void>> signOut();

  /// Returns the currently authenticated user, or null if signed out.
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Fetches the full profile from the database for [userId].
  Future<Either<Failure, UserEntity>> getProfile(String userId);

  /// Updates profile fields.
  Future<Either<Failure, UserEntity>> updateProfile({
    required String userId,
    String? fullName,
    String? avatarUrl,
    String? lossType,
    int? daysSinceLoss,
    bool? onboardingCompleted,
  });

  /// Signs in via Google OAuth.
  Future<Either<Failure, void>> signInWithGoogle();

  /// Signs in via Apple (iOS only).
  Future<Either<Failure, void>> signInWithApple();

  /// Sends a password reset email.
  Future<Either<Failure, void>> sendPasswordReset(String email);
}
