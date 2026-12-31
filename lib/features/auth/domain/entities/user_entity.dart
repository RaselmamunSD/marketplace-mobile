import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.isVerifiedSeller = false,
    this.preferredLang = 'bn',
    this.bio,
  });

  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final bool emailVerified;
  final bool phoneVerified;
  final bool isVerifiedSeller;
  final String preferredLang;
  final String? bio;

  @override
  List<Object?> get props => [id, fullName, email, phone, phoneVerified, isVerifiedSeller, preferredLang];
}
