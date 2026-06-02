import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user_entity.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String email,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @JsonKey(name: 'loss_type') String? lossType,
    @JsonKey(name: 'days_since_loss') int? daysSinceLoss,
    @JsonKey(name: 'is_premium') @Default(false) bool isPremium,
    @JsonKey(name: 'onboarding_completed') @Default(false) bool onboardingCompleted,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

extension UserModelX on UserModel {
  UserEntity toEntity() => UserEntity(
        id: id,
        email: email,
        fullName: fullName,
        avatarUrl: avatarUrl,
        lossType: lossType,
        daysSinceLoss: daysSinceLoss,
        isPremium: isPremium,
        onboardingCompleted: onboardingCompleted,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  static UserModel fromEntity(UserEntity e) => UserModel(
        id: e.id,
        email: e.email,
        fullName: e.fullName,
        avatarUrl: e.avatarUrl,
        lossType: e.lossType,
        daysSinceLoss: e.daysSinceLoss,
        isPremium: e.isPremium,
        onboardingCompleted: e.onboardingCompleted,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
      );
}
