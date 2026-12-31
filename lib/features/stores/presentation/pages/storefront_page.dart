import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../listings/presentation/widgets/listing_card.dart';
import '../../domain/entities/store_entity.dart';
import '../../domain/repositories/stores_repository.dart';

class StorefrontPage extends StatefulWidget {
  const StorefrontPage({super.key, required this.slug});
  final String slug;

  @override
  State<StorefrontPage> createState() => _StorefrontPageState();
}

class _StorefrontPageState extends State<StorefrontPage> {
  StoreDetailEntity? _detail;
  List<StoreReviewEntity> _reviews = const [];
  bool _loading = true;
  String? _error;
  bool _following = false;
  int _followers = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = sl<StoresRepository>();
      final detail = await repo.fetchStoreDetail(widget.slug);
      List<StoreReviewEntity> reviews = const [];
      try {
        reviews = await repo.fetchReviews(detail.store.id);
      } catch (_) {}
      if (mounted) {
        setState(() {
          _detail = detail;
          _followers = detail.store.followersCount;
          _reviews = reviews;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleFollow() async {
    final store = _detail?.store;
    if (store == null) return;
    if (!context.read<AuthBloc>().state.isAuthenticated) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please log in to follow stores.')));
      return;
    }
    final next = !_following;
    final count = await sl<StoresRepository>().setFollow(store.id, follow: next);
    if (mounted) {
      setState(() {
        _following = next;
        _followers = count;
      });
    }
  }

  Future<void> _showInquirySheet(AppStrings s) async {
    final store = _detail?.store;
    if (store == null) return;
    final user = context.read<AuthBloc>().state.user;
    final nameCtrl = TextEditingController(text: user?.fullName ?? '');
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');
    final msgCtrl = TextEditingController();

    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.sendInquiry, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: s.fullName)),
            const SizedBox(height: 8),
            TextField(controller: phoneCtrl, decoration: InputDecoration(labelText: s.phone)),
            const SizedBox(height: 8),
            TextField(
              controller: msgCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    phoneCtrl.text.trim().isEmpty ||
                    msgCtrl.text.trim().isEmpty) {
                  return;
                }
                await sl<StoresRepository>().sendLead(
                  store.id,
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  message: msgCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: Text(s.sendInquiry),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
    msgCtrl.dispose();
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inquiry sent to store.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);

    if (_loading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _detail == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error ?? s.noStores),
              const SizedBox(height: 8),
              FilledButton(onPressed: _load, child: Text(s.retry)),
            ],
          ),
        ),
      );
    }

    final store = _detail!.store;
    final branches = _detail!.branches;
    final listings = _detail!.listings;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: Text(store.name)),
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: const Icon(Icons.storefront, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      store.name,
                                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  if (store.isVerified) ...[
                                    const SizedBox(width: 6),
                                    Icon(Icons.verified, size: 18, color: Theme.of(context).colorScheme.primary),
                                  ],
                                ],
                              ),
                              Text(
                                '${store.businessType.replaceAll('_', ' ')} • $_followers followers • ★ ${store.ratingAvg.toStringAsFixed(1)} (${store.reviewsCount})',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (store.description != null && store.description!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(store.description!, style: const TextStyle(fontSize: 13)),
                    ],
                    if (store.address != null && store.address!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('📍 ${store.address!}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _toggleFollow,
                          icon: Icon(_following ? Icons.favorite : Icons.favorite_outline, size: 16),
                          label: Text(_following ? s.following : s.follow),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _showInquirySheet(s),
                          icon: const Icon(Icons.message_outlined, size: 16),
                          label: Text(s.sendInquiry),
                        ),
                        if (store.contactPhone != null && store.contactPhone!.isNotEmpty)
                          OutlinedButton.icon(
                            onPressed: () async {
                              final uri = Uri(scheme: 'tel', path: store.contactPhone);
                              if (await canLaunchUrl(uri)) await launchUrl(uri);
                            },
                            icon: const Icon(Icons.phone_outlined, size: 16),
                            label: Text(store.contactPhone!),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  tabs: [
                    Tab(text: '${s.catalog} (${listings.length})'),
                    Tab(text: '${s.branches} (${branches.length})'),
                    Tab(text: '${s.reviews} (${_reviews.length})'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              listings.isEmpty
                  ? Center(child: Text(s.noAds))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: listings.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemBuilder: (_, idx) => ListingCard(listing: listings[idx], locale: lang),
                    ),
              branches.isEmpty
                  ? const Center(child: Text('No branches listed.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: branches.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final br = branches[idx];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.location_on_outlined),
                            title: Text(br.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${br.address}${br.phone != null ? '\n${br.phone}' : ''}'),
                          ),
                        );
                      },
                    ),
              _reviews.isEmpty
                  ? const Center(child: Text('No reviews yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _reviews.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final r = _reviews[idx];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      i < r.rating ? Icons.star : Icons.star_border,
                                      size: 16,
                                      color: Colors.amber,
                                    ),
                                  ),
                                ),
                                if (r.comment != null && r.comment!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(r.comment!),
                                ],
                                if (r.ownerReply != null && r.ownerReply!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text('Reply: ${r.ownerReply!}', style: const TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabBar);
  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}
