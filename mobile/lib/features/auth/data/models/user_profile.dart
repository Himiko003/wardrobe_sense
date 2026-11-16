import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    String? firstName,
    String? lastName,
    String? displayName,
    String? avatarObjectKey,
    DateTime? onboardingCompletedAt,
  }) = _UserProfile;

  const UserProfile._();

  bool get onboardingCompleted => onboardingCompletedAt != null;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
