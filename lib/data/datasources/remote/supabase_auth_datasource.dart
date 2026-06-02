import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/user_model.dart';

class SupabaseAuthDatasource {
  SupabaseAuthDatasource(this._client);

  final SupabaseClient _client;

  // ── Auth Operations ──────────────────────────────────────

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw const AuthException(message: 'Sign in failed. No user returned.');
      }
      return await _fetchProfile(response.user!.id, response.user!.email!);
    } on AuthException {
      rethrow;
    } on AuthApiException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      throw AuthException(message: 'Sign in error: $e');
    }
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      if (response.user == null) {
        throw const AuthException(message: 'Sign up failed. No user returned.');
      }
      // Create profile row
      await _createProfile(response.user!.id, email, fullName);
      return await _fetchProfile(response.user!.id, email);
    } on AuthException {
      rethrow;
    } on AuthApiException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      throw AuthException(message: 'Sign up error: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw AuthException(message: 'Sign out error: $e');
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;
      return await _fetchProfile(user.id, user.email ?? '');
    } catch (e) {
      return null;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'heaven-memorial://auth-callback',
      );
    } catch (e) {
      throw AuthException(message: 'Google sign-in error: $e');
    }
  }

  Future<void> signInWithApple() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: 'heaven-memorial://auth-callback',
      );
    } catch (e) {
      throw AuthException(message: 'Apple sign-in error: $e');
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw AuthException(message: 'Password reset error: $e');
    }
  }

  // ── Profile Operations ───────────────────────────────────

  Future<UserModel> getProfile(String userId) async {
    final user = _client.auth.currentUser;
    return _fetchProfile(userId, user?.email ?? '');
  }

  Future<UserModel> updateProfile({
    required String userId,
    String? fullName,
    String? avatarUrl,
    String? lossType,
    int? daysSinceLoss,
    bool? onboardingCompleted,
    bool? isPremium,
  }) async {
    try {
      final updates = <String, dynamic>{
        SupabaseConstants.colUpdatedAt: DateTime.now().toIso8601String(),
        if (fullName != null) SupabaseConstants.colFullName: fullName,
        if (avatarUrl != null) SupabaseConstants.colAvatarUrl: avatarUrl,
        if (lossType != null) SupabaseConstants.colLossType: lossType,
        if (daysSinceLoss != null)
          SupabaseConstants.colDaysSinceLoss: daysSinceLoss,
        if (onboardingCompleted != null)
          SupabaseConstants.colOnboardingCompleted: onboardingCompleted,
        if (isPremium != null) SupabaseConstants.colIsPremium: isPremium,
      };

      final response = await _client
          .from(SupabaseConstants.profilesTable)
          .update(updates)
          .eq(SupabaseConstants.colId, userId)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: 'Profile update error: $e');
    }
  }

  // ── Private Helpers ──────────────────────────────────────

  Future<UserModel> _fetchProfile(String userId, String email) async {
    try {
      final data = await _client
          .from(SupabaseConstants.profilesTable)
          .select()
          .eq(SupabaseConstants.colId, userId)
          .maybeSingle();

      if (data == null) {
        // Profile may not exist yet — return minimal model
        return UserModel(id: userId, email: email);
      }
      return UserModel.fromJson({...data, 'email': email});
    } catch (e) {
      throw ServerException(message: 'Profile fetch error: $e');
    }
  }

  Future<void> _createProfile(
      String userId, String email, String fullName) async {
    try {
      await _client.from(SupabaseConstants.profilesTable).upsert({
        SupabaseConstants.colId: userId,
        SupabaseConstants.colEmail: email,
        SupabaseConstants.colFullName: fullName,
      });
    } catch (e) {
      // Profile creation is best-effort; trigger handles it via Supabase function
    }
  }
}
