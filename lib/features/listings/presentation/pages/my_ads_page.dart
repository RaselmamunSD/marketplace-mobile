import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../bloc/my_ads_cubit.dart';

class MyAdsPage extends StatefulWidget {
  const MyAdsPage({super.key});

  @override
  State<MyAdsPage> createState() => _MyAdsPageState();
}

class _MyAdsPageState extends State<MyAdsPage> {
  late final MyAdsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<MyAdsCubit>()..load();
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

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(s.myAds)),
        body: RefreshIndicator(
          onRefresh: _cubit.load,
          child: BlocBuilder<MyAdsCubit, ListingsListState>(
            builder: (context, state) {
              if (state.loading) return const Center(child: CircularProgressIndicator());
              if (state.items.isEmpty) return Center(child: Text(s.noAds));
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final ad = state.items[idx];
                  return Card(
                    child: ListTile(
                      onTap: () => context.push('/item/${ad.slug}'),
                      title: Text(ad.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        '${formatBdt(ad.priceBdt, locale: lang)} • ${ad.status.toUpperCase()} • ${ad.viewsCount} views',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (action) => _cubit.runAction(ad.id, action),
                        itemBuilder: (_) => [
                          if (ad.status == 'draft')
                            const PopupMenuItem(value: 'publish', child: Text('Publish')),
                          if (ad.status == 'active') ...[
                            const PopupMenuItem(value: 'pause', child: Text('Pause')),
                            const PopupMenuItem(value: 'reserve', child: Text('Mark Reserved')),
                            const PopupMenuItem(value: 'sold', child: Text('Mark Sold')),
                          ],
                          if (ad.status == 'paused')
                            const PopupMenuItem(value: 'resume', child: Text('Resume')),
                          const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                          const PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
