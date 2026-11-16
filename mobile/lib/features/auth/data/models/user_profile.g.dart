// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  firstName: json['firstName'] as String?,
  lastName: json['lastName'] as String?,
  displayName: json['displayName'] as String?,
  avatarObjectKey: json['avatarObjectKey'] as String?,
  onboardingCompletedAt: json['onboardingCompletedAt'] == null
      ? null
      : DateTime.parse(json['onboardingCompletedAt'] as String),
);

Map<String, dynamic> _$UserProfileToJson(
  _UserProfile instance,
) => <String, dynamic>{
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'displayName': instance.displayName,
  'avatarObjectKey': instance.avatarObjectKey,
  'onboardingCompletedAt': instance.onboardingCompletedAt?.toIso8601String(),
};
