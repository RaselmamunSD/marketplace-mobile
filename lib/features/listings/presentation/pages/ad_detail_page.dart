import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';
import '../widgets/listing_card.dart';

class AdDetailPage extends StatefulWidget {
  const AdDetailPage({super.key, required this.slug});
  final String slug;

  @override
  State<AdDetailPage> createState() => _AdDetailPageState();
}

class _AdDetailPageState extends State<AdDetailPage> {
  ListingEntity? _listing;
  PublicSellerEntity? _seller;
  List<ListingEntity> _similar = const [];
  bool _loading = true;
  String? _error;
  String? _phone;
  bool _favorited = false;
  int _imgIndex = 0;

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
      final repo = sl<ListingsRepository>();
      final ad = await repo.fetchDetail(widget.slug);
      PublicSellerEntity? seller;
      List<ListingEntity> similar = const [];
      try {
        seller = await repo.fetchSeller(ad.sellerId);
      } catch (_) {}
      try {
        similar = await repo.fetchSimilarListings(ad.id, limit: 6);
      } catch (_) {}
      if (mounted) {
        setState(() {
          _listing = ad;
          _seller = seller;
          _similar = similar;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _revealAndCall() async {
    final ad = _listing;
    if (ad == null) return;
    try {
      final phone = await sl<ListingsRepository>().revealPhone(ad.id);
      if (mounted) setState(() => _phone = phone);
      final uri = Uri(scheme: 'tel', path: phone);
      if (await canLaunchUrl(uri)) await launchUrl(uri);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _toggleFav() async {
    final ad = _listing;
    if (ad == null) return;
    if (!context.read<AuthBloc>().state.isAuthenticated) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please log in to save ads.')));
      return;
    }
    final repo = sl<ListingsRepository>();
    if (_favorited) {
      await repo.removeFavorite(ad.id);
    } else {
      await repo.addFavorite(ad.id);
    }
    if (mounted) setState(() => _favorited = !_favorited);
  }

  Future<void> _reportDialog() async {
    final reasonCtrl = TextEditingController(text: 'Suspicious / scam');
    final detailsCtrl = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Ad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason')),
            const SizedBox(height: 10),
            TextField(
              controller: detailsCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Details (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (submitted == true && _listing != null) {
      await sl<ListingsRepository>().reportListing(
        _listing!.id,
        reasonCtrl.text.trim(),
        detailsCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Report submitted.')));
      }
    }
    reasonCtrl.dispose();
    detailsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);

    if (_loading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _listing == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error ?? s.noAds),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: Text(s.retry)),
            ],
          ),
        ),
      );
    }

    final ad = _listing!;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: _toggleFav,
            icon: Icon(
              _favorited ? Icons.favorite : Icons.favorite_outline,
              color: _favorited ? Colors.red : null,
            ),
          ),
          IconButton(
            onPressed: () => Share.share('${ad.title} — ${AppConfig.apiOrigin}/item/${ad.slug}'),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 260,
            child: ad.images.isNotEmpty
                ? Stack(
                    children: [
                      PageView.builder(
                        itemCount: ad.images.length,
                        onPageChanged: (i) => setState(() => _imgIndex = i),
                        itemBuilder: (_, idx) => Image.network(
                          resolveMediaUrl(ad.images[idx].url),
                          fit: BoxFit.contain,
                          width: double.infinity,
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_imgIndex + 1}/${ad.images.length}',
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ),
                    ],
                  )
                : const ColoredBox(
                    color: Color(0xFFE2E8F0),
                    child: Center(child: Icon(Icons.image_outlined, size: 54, color: Colors.grey)),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ad.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      formatBdt(ad.priceBdt, locale: lang, contactLabel: s.contactForPrice),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (ad.priceType == 'negotiable' && ad.priceBdt != null)
                      Chip(label: Text(s.negotiable, style: const TextStyle(fontSize: 11))),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  children: [
                    if (ad.areaLabel != null)
                      Text('📍 ${ad.areaLabel}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    Text('👁 ${ad.viewsCount}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(
                      formatTimeAgo(ad.publishedAt ?? ad.createdAt, locale: lang),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const Divider(height: 28),
                Text(s.specs, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text('Condition: ${ad.condition}')),
                    if (ad.brand != null) Chip(label: Text('Brand: ${ad.brand}')),
                    if (ad.model != null) Chip(label: Text('Model: ${ad.model}')),
                    ...ad.attributes.entries
                        .map((e) => Chip(label: Text('${e.key}: ${e.value}'))),
                  ],
                ),
                const Divider(height: 28),
                Text(s.description, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(ad.description, style: const TextStyle(fontSize: 14, height: 1.5)),
                const SizedBox(height: 20),
                if (_seller != null)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          _seller!.fullName.isNotEmpty ? _seller!.fullName[0].toUpperCase() : 'S',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Row(
                        children: [
                          Text(_seller!.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (_seller!.isVerifiedSeller) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.verified, size: 16, color: Theme.of(context).colorScheme.primary),
                          ],
                        ],
                      ),
                      subtitle: Text(_seller!.phoneVerified ? 'Verified Phone' : 'Seller'),
                    ),
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Text(s.safetyTip, style: TextStyle(fontSize: 12, color: Colors.amber.shade900)),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _reportDialog,
                    icon: const Icon(Icons.flag_outlined, size: 16),
                    label: Text(s.reportAd),
                  ),
                ),
                if (_similar.isNotEmpty) ...[
                  const Divider(height: 28),
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 18, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(s.similarAds, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 235,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _similar.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, idx) => SizedBox(
                        width: 165,
                        child: ListingCard(listing: _similar[idx], locale: lang),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            onPressed: ad.showPhone ? _revealAndCall : null,
            icon: const Icon(Icons.phone),
            label: Text(_phone ?? (ad.showPhone ? s.callSeller : s.phoneHidden)),
          ),
        ),
      ),
    );
  }
}
