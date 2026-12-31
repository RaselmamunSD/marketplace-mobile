import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);
    final auth = context.watch<AuthBloc>().state;

    return Scaffold(
      appBar: AppBar(title: Text(s.profile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (auth.user != null) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    auth.user!.fullName.isNotEmpty ? auth.user!.fullName[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(auth.user!.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(auth.user!.phone ?? auth.user!.email ?? ''),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(s.myAds),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/my-ads'),
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(s.loginRequired),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: () => context.push('/login'), child: Text(s.login)),
                  ],
                ),
              ),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(s.stores),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/stores'),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(s.settings),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings'),
          ),
          if (auth.user != null)
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text(s.logout, style: const TextStyle(color: Colors.red)),
              onTap: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
            ),
        ],
      ),
    );
  }
}
