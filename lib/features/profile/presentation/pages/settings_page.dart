import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _bioSupported = false;
  bool _bioBusy = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final supported = await sl<BiometricAuthService>().isSupported();
    if (mounted) setState(() => _bioSupported = supported);
  }

  Future<void> _toggleBiometric(bool targetValue, bool isBn) async {
    if (_bioBusy) return;
    setState(() => _bioBusy = true);
    final bioService = sl<BiometricAuthService>();
    final result = await bioService.authenticate(
      reason: targetValue
          ? (isBn
              ? 'বায়োমেট্রিক লক চালু করতে যাচাই করুন'
              : 'Verify biometrics to enable App Lock')
          : (isBn
              ? 'বায়োমেট্রিক লক বন্ধ করতে যাচাই করুন'
              : 'Verify biometrics to disable App Lock'),
    );
    if (!mounted) return;
    setState(() => _bioBusy = false);

    if (result == BiometricStatus.success) {
      await context.read<AppSettingsCubit>().setBiometricEnabled(targetValue);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            targetValue
                ? (isBn ? 'ফিঙ্গারপ্রিন্ট / ফেস আইডি লক চালু হয়েছে।' : 'Biometric lock enabled.')
                : (isBn ? 'ফিঙ্গারপ্রিন্ট / ফেস আইডি লক বন্ধ হয়েছে।' : 'Biometric lock disabled.'),
          ),
        ),
      );
    } else if (result == BiometricStatus.notEnrolled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBn
                ? 'প্রথমে ফোনের Settings থেকে ফিঙ্গারপ্রিন্ট বা ফেস আইডি সেট করুন।'
                : 'Please enroll Fingerprint or Face ID in device settings first.',
          ),
        ),
      );
    } else if (result == BiometricStatus.notAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBn
                ? 'এই ডিভাইসে বায়োমেট্রিক সুবিধা পাওয়া যায়নি।'
                : 'Biometric authentication is not available on this device.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsCubit>().state;
    final lang = settings.locale.languageCode;
    final isBn = lang == 'bn';
    final s = AppStrings(lang);
    final isAuth = context.watch<AuthBloc>().state.isAuthenticated;

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(s.darkMode),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.themeMode == ThemeMode.dark,
            onChanged: (_) => context.read<AppSettingsCubit>().toggleTheme(),
          ),
          SwitchListTile(
            title: Text(
              isBn ? 'বায়োমেট্রিক লক (ফিঙ্গারপ্রিন্ট / ফেস আইডি)' : 'Biometric App Lock',
            ),
            subtitle: Text(
              _bioSupported
                  ? (isBn
                      ? 'অ্যাপ খোলার সময় ফিঙ্গারপ্রিন্ট বা ফেস আইডি চাইবে'
                      : 'Require Fingerprint or Face ID to unlock the app')
                  : (isBn
                      ? 'এই ডিভাইসে বায়োমেট্রিক পাওয়া যায়নি'
                      : 'Biometrics not available on this device'),
              style: const TextStyle(fontSize: 12),
            ),
            secondary: const Icon(Icons.fingerprint_rounded, color: AppTheme.emerald),
            value: settings.biometricEnabled,
            onChanged: (!_bioSupported || _bioBusy)
                ? null
                : (val) => _toggleBiometric(val, isBn),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(s.language),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'bn', label: Text('বাংলা')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {lang},
              onSelectionChanged: (set) =>
                  context.read<AppSettingsCubit>().setLocale(set.first),
            ),
          ),
          if (isAuth) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.devices_other),
              title: Text(s.logoutAll),
              onTap: () {
                context.read<AuthBloc>().add(const AuthLogoutRequested(allDevices: true));
                context.go('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: Text(s.deleteAccount, style: const TextStyle(color: Colors.red)),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(s.deleteAccount),
                    content: const Text('This anonymizes your profile and logs out all devices.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  context.read<AuthBloc>().add(const AuthDeleteAccountRequested());
                  context.go('/home');
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
