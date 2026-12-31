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
  ],
);

class _BottomNavShell extends StatelessWidget {
  const _BottomNavShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: s.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: s.search,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            selectedIcon: const Icon(Icons.add_circle),
            label: s.postAd,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            selectedIcon: const Icon(Icons.favorite),
            label: s.saved,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: s.profile,
          ),
        ],
      ),
    );
  }
}
