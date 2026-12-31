import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> restoreSession();
  Future<UserEntity> login({
    required String identifier,
    required String password,
    String? totpCode,
  });
  Future<UserEntity> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required String preferredLang,
  });
  Future<Map<String, dynamic>> sendOtp(String phone);
  Future<UserEntity> verifyOtp({required String phone, required String code});
  Future<UserEntity> updateProfile({
    String? fullName,
    String? bio,
    String? preferredLang,
  });
  Future<void> logout();
  Future<void> logoutAll();
  Future<void> deleteAccount();
}
