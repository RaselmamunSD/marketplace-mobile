import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    super.email,
    super.phone,
    super.emailVerified,
    super.phoneVerified,
    super.isVerifiedSeller,
    super.preferredLang,
    super.bio,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?) ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      emailVerified: (json['email_verified'] as bool?) ?? false,
      phoneVerified: (json['phone_verified'] as bool?) ?? false,
      isVerifiedSeller: (json['is_verified_seller'] as bool?) ?? false,
      preferredLang: (json['preferred_lang'] as String?) ?? 'bn',
      bio: json['bio'] as String?,
    );
  }
}
