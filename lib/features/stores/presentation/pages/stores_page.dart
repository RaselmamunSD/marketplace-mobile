import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../domain/entities/store_entity.dart';
import '../../domain/repositories/stores_repository.dart';

class StoresPage extends StatefulWidget {
  const StoresPage({super.key});

  @override
  State<StoresPage> createState() => _StoresPageState();
}

class _StoresPageState extends State<StoresPage> {
  final _searchCtrl = TextEditingController();
  String? _businessType;
  bool _verifiedOnly = false;
  List<StoreEntity> _stores = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await sl<StoresRepository>().fetchStores(
        query: _searchCtrl.text.trim(),
        businessType: _businessType,
        verifiedOnly: _verifiedOnly,
      );
      if (mounted) setState(() => _stores = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);

    return Scaffold(
      appBar: AppBar(title: Text(s.stores)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(
                hintText: s.stores,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(onPressed: _load, icon: const Icon(Icons.arrow_forward)),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: Text(s.verifiedOnly),
                  selected: _verifiedOnly,
                  onSelected: (v) {
                    setState(() => _verifiedOnly = v);
                    _load();
                  },
                ),
                const SizedBox(width: 8),
                for (final t in const <(String, String)>[
                  ('electronics_shop', 'Electronics'),
                  ('car_dealer', 'Car Dealer'),
                  ('property_agency', 'Property'),
                  ('service_provider', 'Services'),
                  ('recruiter', 'Recruiter'),
                ]) ...[
                  ChoiceChip(
                    label: Text(t.$2, style: const TextStyle(fontSize: 12)),
                    selected: _businessType == t.$1,
                    onSelected: (sel) {
                      setState(() => _businessType = sel ? t.$1 : null);
                      _load();
                    },
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!),
                            const SizedBox(height: 8),
                            FilledButton(onPressed: _load, child: Text(s.retry)),
                          ],
                        ),
                      )
                    : _stores.isEmpty
                        ? Center(child: Text(s.noStores))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _stores.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, idx) {
                              final store = _stores[idx];
                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(context).colorScheme.primary,
                                    child: const Icon(Icons.storefront, color: Colors.white),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          store.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (store.isVerified)
                                        Icon(Icons.verified, size: 16, color: Theme.of(context).colorScheme.primary),
                                    ],
                                  ),
                                  subtitle: Text(
                                    '${store.businessType.replaceAll('_', ' ')} • ★ ${store.ratingAvg.toStringAsFixed(1)} (${store.reviewsCount}) • ${store.followersCount} followers',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => context.push('/store/${store.slug}'),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
