import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/app_strings.dart';
import '../core/settings/app_settings_cubit.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/listings/presentation/pages/ad_detail_page.dart';
import '../features/listings/presentation/pages/favorites_page.dart';
import '../features/listings/presentation/pages/home_page.dart';
import '../features/listings/presentation/pages/my_ads_page.dart';
import '../features/listings/presentation/pages/post_ad_page.dart';
import '../features/listings/presentation/pages/search_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/profile/presentation/pages/settings_page.dart';
import '../features/stores/presentation/pages/storefront_page.dart';
import '../features/stores/presentation/pages/stores_page.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _BottomNavShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomePage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/search',
            builder: (_, state) => SearchPage(
              initialCategoryId: state.uri.queryParameters['category_id'],
              initialQuery: state.uri.queryParameters['q'],
            ),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/post-ad', builder: (_, __) => const PostAdPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/saved', builder: (_, __) => const FavoritesPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
        ]),
      ],
    ),
    GoRoute(
      path: '/item/:slug',
      builder: (_, state) => AdDetailPage(slug: state.pathParameters['slug']!),
    ),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    GoRoute(path: '/my-ads', builder: (_, __) => const MyAdsPage()),
    GoRoute(path: '/stores', builder: (_, __) => const StoresPage()),
    GoRoute(
      path: '/store/:slug',
      builder: (_, state) => StorefrontPage(slug: state.pathParameters['slug']!),
    ),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
    GoRoute(path: '/notifications', builder: (_, __) => const NotificationsPage()),
  ],
);

class _BottomNavShell extends StatelessWidget {
  const _BottomNavShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE5ECE9),
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          height: 68,
          onDestinationSelected: (i) => shell.goBranch(i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: s.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.search_rounded),
              label: s.search,
            ),
            NavigationDestination(
              icon: Container(
                width: 44,
                height: 36,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
              ),
              label: s.postAd,
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_outline_rounded),
              selectedIcon: const Icon(Icons.favorite_rounded),
              label: s.saved,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: s.profile,
            ),
          ],
        ),
      ),
    );
  }
}
