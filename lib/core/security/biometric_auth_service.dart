import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

enum BiometricStatus {
  success,
  cancelled,
  notAvailable,
  notEnrolled,
  lockedOut,
  failed,
}

class BiometricAuthService {
  BiometricAuthService({
    LocalAuthentication? localAuth,
    FlutterSecureStorage? storage,
  })  : _auth = localAuth ?? LocalAuthentication(),
        _storage = storage ?? const FlutterSecureStorage();

  final LocalAuthentication _auth;
  final FlutterSecureStorage _storage;

  static const _enabledKey = 'aponbazar_biometric_enabled';

  Future<bool> isSupported() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      return canCheck || isSupported;
    } on PlatformException {
      return false;
    }
  }

  Future<List<BiometricType>> availableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException {
      return const [];
    }
  }

  Future<bool> isEnabled() async {
    final val = await _storage.read(key: _enabledKey);
    return val == 'true';
  }

  Future<void> setEnabled(bool enabled) async {
    await _storage.write(key: _enabledKey, value: enabled ? 'true' : 'false');
  }

  Future<BiometricStatus> authenticate({
    required String reason,
    bool biometricOnly = false,
  }) async {
    try {
      final supported = await isSupported();
      if (!supported) return BiometricStatus.notAvailable;

      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: biometricOnly,
          useErrorDialogs: true,
        ),
      );
      return ok ? BiometricStatus.success : BiometricStatus.cancelled;
    } on PlatformException catch (e) {
      if (e.code == auth_error.notAvailable) {
        return BiometricStatus.notAvailable;
      }
      if (e.code == auth_error.notEnrolled) {
        return BiometricStatus.notEnrolled;
      }
      if (e.code == auth_error.lockedOut || e.code == auth_error.permanentlyLockedOut) {
        return BiometricStatus.lockedOut;
      }
      return BiometricStatus.failed;
    } catch (_) {
      return BiometricStatus.failed;
    }
  }
}
