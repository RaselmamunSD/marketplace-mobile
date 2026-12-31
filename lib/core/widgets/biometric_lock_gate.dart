import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../app/theme.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../security/biometric_auth_service.dart';
import '../settings/app_settings_cubit.dart';

/// Wraps the app router and requires Fingerprint / Face ID unlock when
/// biometric lock is enabled and a user session is active.
class BiometricLockGate extends StatefulWidget {
  const BiometricLockGate({super.key, required this.child});

  final Widget child;

  @override
  State<BiometricLockGate> createState() => _BiometricLockGateState();
}

class _BiometricLockGateState extends State<BiometricLockGate> with WidgetsBindingObserver {
  bool _locked = false;
  bool _busy = false;
  bool _initialChecked = false;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndLock(initial: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      final settings = context.read<AppSettingsCubit>().state;
      final isAuth = context.read<AuthBloc>().state.isAuthenticated;
      if (settings.biometricEnabled && isAuth && !_locked) {
        setState(() => _locked = true);
      }
    } else if (state == AppLifecycleState.resumed && _locked && !_busy) {
      _unlock();
    }
  }

  Future<void> _checkAndLock({bool initial = false}) async {
    if (!mounted) return;
    final settings = context.read<AppSettingsCubit>().state;
    final isAuth = context.read<AuthBloc>().state.isAuthenticated;
    if (initial && !_initialChecked) {
      _initialChecked = true;
      if (settings.biometricEnabled && isAuth) {
        setState(() => _locked = true);
        await _unlock();
      }
    }
  }

  Future<void> _unlock() async {
    if (_busy || !mounted) return;
    final isBn = context.read<AppSettingsCubit>().state.locale.languageCode == 'bn';
    setState(() {
      _busy = true;
      _statusMsg = null;
    });
    final result = await sl<BiometricAuthService>().authenticate(
      reason: isBn
          ? 'আপন বাজার আনলক করতে ফিঙ্গারপ্রিন্ট বা ফেস আইডি ব্যবহার করুন'
          : 'Use Fingerprint or Face ID to unlock AponBazar',
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result == BiometricStatus.success) {
        _locked = false;
      } else if (result == BiometricStatus.notEnrolled) {
        _statusMsg = isBn
            ? 'ফোনে কোনো ফিঙ্গারপ্রিন্ট বা ফেস আইডি সেট করা নেই।'
            : 'No biometrics enrolled on this device.';
      } else if (result == BiometricStatus.lockedOut) {
        _statusMsg = isBn
            ? 'অনেকবার ভুল চেষ্টা হয়েছে। ফোনের পাসকোড দিয়ে চেষ্টা করুন।'
            : 'Biometrics temporarily locked. Try again later.';
      } else if (result == BiometricStatus.notAvailable) {
        // Never permanently trap a user if hardware/OS reports biometrics unavailable
        _locked = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = context.watch<AuthBloc>().state.isAuthenticated;
    final bioEnabled = context.watch<AppSettingsCubit>().state.biometricEnabled;
    final isBn = context.watch<AppSettingsCubit>().state.locale.languageCode == 'bn';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!_locked || !isAuth || !bioEnabled) {
      return widget.child;
    }

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: Material(
            color: isDark ? AppTheme.darkCanvas : const Color(0xFFF8FCFA),
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark
                                ? AppTheme.emerald.withValues(alpha: 0.16)
                                : AppTheme.emeraldSoft,
                            border: Border.all(
                              color: isDark ? AppTheme.emeraldLight : AppTheme.emeraldBorder,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.fingerprint_rounded,
                            size: 52,
                            color: AppTheme.emerald,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          isBn ? 'আপন বাজার লক করা আছে' : 'AponBazar is Locked',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isBn
                              ? 'চালিয়ে যেতে ফিঙ্গারপ্রিন্ট বা ফেস আইডি দিয়ে আনলক করুন।'
                              : 'Verify with Fingerprint or Face ID to continue.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                        ),
                        if (_statusMsg != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _statusMsg!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12.5, color: Colors.orange),
                          ),
                        ],
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _unlock,
                            icon: const Icon(Icons.fingerprint_rounded),
                            label: Text(
                              isBn ? 'আনলক করুন' : 'Unlock with Biometrics',
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () {
                            setState(() => _locked = false);
                            context.read<AuthBloc>().add(const AuthLogoutRequested());
                          },
                          child: Text(
                            isBn ? 'লগআউট করে পাসওয়ার্ড দিয়ে লগইন করুন' : 'Log out & use password',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
