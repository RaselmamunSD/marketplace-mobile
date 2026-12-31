import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/widgets/login_gate_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/my_ads_cubit.dart';
import '../widgets/listing_card.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late final FavoritesCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<FavoritesCubit>();
    if (context.read<AuthBloc>().state.isAuthenticated) {
      _cubit.load();
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);
    final isAuth = context.watch<AuthBloc>().state.isAuthenticated;

    if (!isAuth) {
      return Scaffold(
        appBar: AppBar(title: Text(s.favorites)),
        body: LoginGateCard(
          title: s.favorites,
          subtitle: s.loginRequired,
          icon: Icons.favorite_outline_rounded,
          badgeIcon: Icons.star_rounded,
          loginLabel: s.login,
          registerLabel: s.register,
        ),
      );
    }

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(s.favorites)),
        body: RefreshIndicator(
          onRefresh: _cubit.load,
          child: BlocBuilder<FavoritesCubit, ListingsListState>(
            builder: (context, state) {
              if (state.loading) return const Center(child: CircularProgressIndicator());
              if (state.items.isEmpty) return Center(child: Text(s.noAds));
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (_, idx) => ListingCard(listing: state.items[idx], locale: lang),
              );
            },
          ),
        ),
      ),
    );
  }
}
