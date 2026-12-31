import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/widgets/login_gate_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);
    final auth = context.watch<AuthBloc>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(s.profile)),
      body: auth.user == null
          ? LoginGateCard(
              title: s.profile,
              subtitle: s.loginRequired,
              icon: Icons.person_outline_rounded,
              badgeIcon: Icons.verified_user_rounded,
              loginLabel: s.login,
              registerLabel: s.register,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: isDark
                        ? LinearGradient(
                            colors: [
                              AppTheme.emerald.withValues(alpha: 0.22),
                              AppTheme.darkSurface,
                            ],
                          )
                        : const LinearGradient(
                            colors: [AppTheme.emeraldSoft, Color(0xFFFFFFFF)],
                          ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1F2937) : AppTheme.emeraldBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.emerald,
                        child: Text(
                          auth.user!.fullName.isNotEmpty
                              ? auth.user!.fullName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.user!.fullName,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              auth.user!.phone ?? auth.user!.email ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: _MenuIcon(Icons.inventory_2_outlined, isDark: isDark),
                        title: Text(s.myAds, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/my-ads'),
                      ),
                      const Divider(height: 1, indent: 64),
                      ListTile(
                        leading: _MenuIcon(Icons.notifications_outlined, isDark: isDark),
                        title: Text(
                          lang == 'bn' ? 'নোটিফিকেশন' : 'Notifications',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/notifications'),
                      ),
                      const Divider(height: 1, indent: 64),
                      ListTile(
                        leading: _MenuIcon(Icons.storefront_outlined, isDark: isDark),
                        title: Text(s.stores, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/stores'),
                      ),
                      const Divider(height: 1, indent: 64),
                      ListTile(
                        leading: _MenuIcon(Icons.settings_outlined, isDark: isDark),
                        title: Text(s.settings, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
                    ),
                    title: Text(
                      s.logout,
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
                    ),
                    onTap: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
                  ),
                ),
              ],
            ),
    );
  }
}

class _MenuIcon extends StatelessWidget {
  const _MenuIcon(this.icon, {required this.isDark});
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.emerald.withValues(alpha: 0.16) : AppTheme.emeraldSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: AppTheme.emerald, size: 20),
    );
  }
}
