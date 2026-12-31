import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsCubit>().state;
    final lang = settings.locale.languageCode;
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
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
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
