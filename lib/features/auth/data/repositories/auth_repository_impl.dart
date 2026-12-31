import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _api = apiClient,
        _tokens = tokenStorage;

  final ApiClient _api;
  final TokenStorage _tokens;

  Future<UserEntity> _saveAndReturnUser(Map<String, dynamic> data) async {
    await _tokens.saveTokens(
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
    );
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  @override
  Future<UserEntity?> restoreSession() async {
    final token = await _tokens.readAccessToken();
    if (token == null || token.isEmpty) return null;
    try {
      final resp = await _api.get('/users/me');
      return UserModel.fromJson(resp['data'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserEntity> login({
    required String identifier,
    required String password,
    String? totpCode,
  }) async {
    final resp = await _api.post(
      '/auth/login',
      skipAuth: true,
      data: {
        'identifier': identifier,
        'password': password,
        if (totpCode != null && totpCode.isNotEmpty) 'totp_code': totpCode,
        'platform': 'mobile',
      },
    );
    return _saveAndReturnUser(resp['data'] as Map<String, dynamic>);
  }

  @override
  Future<UserEntity> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required String preferredLang,
  }) async {
    final resp = await _api.post(
      '/auth/register',
      skipAuth: true,
      data: {
        'full_name': fullName,
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'password': password,
        'preferred_lang': preferredLang,
      },
    );
    return _saveAndReturnUser(resp['data'] as Map<String, dynamic>);
  }

  @override
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final resp = await _api.post(
      '/auth/otp/send',
      skipAuth: true,
      data: {'phone': phone, 'purpose': 'login'},
    );
    return resp['data'] as Map<String, dynamic>;
  }

  @override
  Future<UserEntity> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final resp = await _api.post(
      '/auth/otp/verify',
      skipAuth: true,
      data: {'phone': phone, 'code': code, 'purpose': 'login'},
    );
    return _saveAndReturnUser(resp['data'] as Map<String, dynamic>);
  }

  @override
  Future<UserEntity> updateProfile({
    String? fullName,
    String? bio,
    String? preferredLang,
  }) async {
    final resp = await _api.patch(
      '/users/me',
      data: {
        if (fullName != null) 'full_name': fullName,
        if (bio != null) 'bio': bio,
        if (preferredLang != null) 'preferred_lang': preferredLang,
      },
    );
    return UserModel.fromJson(resp['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout() => _tokens.clear();

  @override
  Future<void> logoutAll() async {
    await _api.post('/auth/logout-all');
    await _tokens.clear();
  }

  @override
  Future<void> deleteAccount() async {
    await _api.delete('/users/me');
    await _tokens.clear();
  }
}
