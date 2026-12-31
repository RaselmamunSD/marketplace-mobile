import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../catalog/presentation/bloc/catalog_cubit.dart';
import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';
import '../widgets/listing_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchCtrl = TextEditingController();
  List<ListingEntity> _latest = const [];
  List<ListingEntity> _recommended = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLatest();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLatest() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = sl<ListingsRepository>();
      final result = await repo.fetchLatest(limit: 12);
      List<ListingEntity> recs = const [];
      try {
        recs = await repo.fetchPersonalizedRecommendations(limit: 6);
      } catch (_) {
        try {
          recs = await repo.fetchTrendingRecommendations(limit: 6);
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _latest = result.items;
          _recommended = recs;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  IconData _categoryIcon(String? icon) {
    switch (icon) {
      case 'smartphone':
        return Icons.smartphone_rounded;
      case 'laptop':
        return Icons.laptop_mac_rounded;
      case 'car':
        return Icons.directions_car_rounded;
      case 'home':
        return Icons.home_work_rounded;
      case 'sofa':
        return Icons.chair_rounded;
      case 'shirt':
        return Icons.checkroom_rounded;
      case 'briefcase':
        return Icons.work_outline_rounded;
      case 'wrench':
        return Icons.build_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final isBn = lang == 'bn';
    final s = AppStrings(lang);
    final categories = context.watch<CatalogCubit>().state.categories;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppTheme.emerald,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 9),
            Text(
              s.appName,
              style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.2),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isBn ? 'নোটিফিকেশন' : 'Notifications',
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: s.stores,
            onPressed: () => context.push('/stores'),
            icon: const Icon(Icons.storefront_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                side: BorderSide(
                  color: isDark ? const Color(0xFF334155) : AppTheme.emeraldBorder,
                ),
                foregroundColor: isDark ? Colors.white : AppTheme.emerald,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              onPressed: () =>
                  context.read<AppSettingsCubit>().setLocale(isBn ? 'en' : 'bn'),
              child: Text(isBn ? 'EN' : 'বাংলা', style: const TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.emerald,
        onRefresh: () async {
          await context.read<CatalogCubit>().loadInitial();
          await _loadLatest();
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // Soft Mint Hero Header matching AponBazar Web
            Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
              decoration: BoxDecoration(
                gradient: isDark
                    ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppTheme.emerald.withValues(alpha: 0.16),
                          AppTheme.darkCanvas,
                        ],
                      )
                    : const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFEEF9F4)],
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBn
                        ? 'সহজে কেনাবেচা করুন সারা বাংলাদেশে।'
                        : 'Buy & sell safely across Bangladesh.',
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.24,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isBn
                        ? 'AI স্মার্ট সার্চ, ভেরিফায়েড স্টোর ও নিরাপদ চ্যাট।'
                        : 'AI smart search, verified stores & direct chat.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Pill Search Bar with Camera & Search Action
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isDark ? const Color(0xFF283548) : AppTheme.emeraldBorder,
                      ),
                      boxShadow: [
                        if (!isDark)
                          BoxShadow(
                            color: AppTheme.emerald.withValues(alpha: 0.10),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: AppTheme.emerald, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (val) =>
                                context.go('/search?q=${Uri.encodeComponent(val.trim())}'),
                            decoration: InputDecoration(
                              hintText: s.searchHint,
                              filled: false,
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: s.searchByImage,
                          onPressed: () => context.go('/search'),
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            color: Color(0xFF64748B),
                            size: 20,
                          ),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            minimumSize: Size.zero,
                          ),
                          onPressed: () => context
                              .go('/search?q=${Uri.encodeComponent(_searchCtrl.text.trim())}'),
                          child: Text(
                            isBn ? 'খুঁজুন' : 'Search',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.categories,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      TextButton(
                        onPressed: () => context.go('/search'),
                        child: Text(s.allAds),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 94,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, idx) {
                        final cat = categories[idx];
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => context.go('/search?category_id=${cat.id}'),
                          child: SizedBox(
                            width: 78,
                            child: Column(
                              children: [
                                Container(
                                  height: 56,
                                  width: 56,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppTheme.emerald.withValues(alpha: 0.16)
                                        : AppTheme.emeraldSoft,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: isDark
                                          ? AppTheme.emerald.withValues(alpha: 0.25)
                                          : AppTheme.emeraldBorder,
                                    ),
                                  ),
                                  child: Icon(
                                    _categoryIcon(cat.icon),
                                    color: AppTheme.emerald,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  cat.label(lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_recommended.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: AppTheme.emeraldSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                size: 15,
                                color: AppTheme.emerald,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s.recommended,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        TextButton(onPressed: () => context.go('/search'), child: Text(s.allAds)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 242,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _recommended.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, idx) => SizedBox(
                          width: 168,
                          child: ListingCard(listing: _recommended[idx], locale: lang),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.latestAds,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      TextButton(onPressed: () => context.go('/search'), child: Text(s.allAds)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(36),
                      child: Center(child: CircularProgressIndicator(color: AppTheme.emerald)),
                    )
                  else if (_error != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(Icons.cloud_off_rounded, size: 32, color: Color(0xFF94A3B8)),
                            const SizedBox(height: 8),
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            FilledButton(onPressed: _loadLatest, child: Text(s.retry)),
                          ],
                        ),
                      ),
                    )
                  else if (_latest.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Center(child: Text(s.noAds)),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _latest.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemBuilder: (_, idx) => ListingCard(listing: _latest[idx], locale: lang),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
