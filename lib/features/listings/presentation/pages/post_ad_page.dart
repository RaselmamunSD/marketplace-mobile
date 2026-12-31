import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/di.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../catalog/domain/entities/catalog_entities.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';
import '../../../catalog/presentation/bloc/catalog_cubit.dart';
import '../../domain/repositories/listings_repository.dart';

class PostAdPage extends StatefulWidget {
  const PostAdPage({super.key});

  @override
  State<PostAdPage> createState() => _PostAdPageState();
}

class _PostAdPageState extends State<PostAdPage> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();

  String? _categoryId;
  String _condition = 'used';
  String _priceType = 'negotiable';
  bool _delivery = false;
  bool _showPhone = true;

  String? _divisionId;
  String? _districtId;
  String? _upazilaId;
  String? _areaId;
  List<LocationEntity> _districts = const [];
  List<LocationEntity> _upazilas = const [];
  List<LocationEntity> _areas = const [];

  final List<String> _uploadedMediaIds = [];
  bool _uploading = false;
  bool _submitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85, maxWidth: 1600);
    if (picked == null) return;
    setState(() => _uploading = true);
    try {
      final mediaId = await sl<ListingsRepository>().uploadImage(picked.path);
      if (mounted) setState(() => _uploadedMediaIds.add(mediaId));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _submit(bool publish) async {
    if (_categoryId == null || _areaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select category and area.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final ad = await sl<ListingsRepository>().createListing({
        'category_id': _categoryId,
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price_type': _priceType,
        'price_bdt': _priceType == 'contact' ? null : double.tryParse(_priceCtrl.text.trim()),
        'condition': _condition,
        if (_brandCtrl.text.trim().isNotEmpty) 'brand': _brandCtrl.text.trim(),
        if (_modelCtrl.text.trim().isNotEmpty) 'model': _modelCtrl.text.trim(),
        'delivery_available': _delivery,
        'show_phone': _showPhone,
        'area_id': _areaId,
        'media_ids': _uploadedMediaIds,
        'submit_for_review': publish,
      });
      if (!mounted) return;
      if (publish && ad.status == 'active') {
        context.push('/item/${ad.slug}');
      } else {
        context.push('/my-ads');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);
    final auth = context.watch<AuthBloc>().state;
    final catalog = context.watch<CatalogCubit>().state;

    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: Text(s.postAd)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.loginRequired),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => context.push('/login'), child: Text(s.login)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.postAd)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: InputDecoration(labelText: s.categories),
            items: catalog.categories
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.label(lang))))
                .toList(),
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _uploading ? null : () => _pickAndUpload(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(_uploading ? s.loading : s.addPhoto),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _uploading ? null : () => _pickAndUpload(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Camera'),
              ),
            ],
          ),
          if (_uploadedMediaIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('${_uploadedMediaIds.length} image(s) uploaded & optimized to WebP.'),
            ),
          const SizedBox(height: 12),
          TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            maxLines: 4,
            decoration: InputDecoration(labelText: s.description),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _priceType,
                  decoration: const InputDecoration(labelText: 'Price type'),
                  items: const [
                    DropdownMenuItem(value: 'negotiable', child: Text('Negotiable')),
                    DropdownMenuItem(value: 'fixed', child: Text('Fixed')),
                    DropdownMenuItem(value: 'contact', child: Text('Contact')),
                  ],
                  onChanged: (v) => setState(() => _priceType = v ?? 'negotiable'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  enabled: _priceType != 'contact',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (BDT)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _condition,
            decoration: const InputDecoration(labelText: 'Condition'),
            items: const [
              DropdownMenuItem(value: 'used', child: Text('Used')),
              DropdownMenuItem(value: 'new', child: Text('New')),
              DropdownMenuItem(value: 'refurbished', child: Text('Refurbished')),
            ],
            onChanged: (v) => setState(() => _condition = v ?? 'used'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(controller: _brandCtrl, decoration: const InputDecoration(labelText: 'Brand')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(controller: _modelCtrl, decoration: const InputDecoration(labelText: 'Model')),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _divisionId,
            decoration: const InputDecoration(labelText: 'Division'),
            items: catalog.divisions
                .map((d) => DropdownMenuItem(value: d.id, child: Text(d.label(lang))))
                .toList(),
            onChanged: (v) async {
              setState(() {
                _divisionId = v;
                _districtId = null;
                _upazilaId = null;
                _areaId = null;
                _districts = const [];
              });
              if (v != null) {
                final list = await sl<CatalogRepository>().fetchDistricts(v);
                if (mounted) setState(() => _districts = list);
              }
            },
          ),
          if (_districts.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('dist-$_divisionId'),
              initialValue: _districtId,
              decoration: const InputDecoration(labelText: 'District'),
              items: _districts
                  .map((d) => DropdownMenuItem(value: d.id, child: Text(d.label(lang))))
                  .toList(),
              onChanged: (v) async {
                setState(() {
                  _districtId = v;
                  _upazilaId = null;
                  _areaId = null;
                  _upazilas = const [];
                });
                if (v != null) {
                  final list = await sl<CatalogRepository>().fetchUpazilas(v);
                  if (mounted) setState(() => _upazilas = list);
                }
              },
            ),
          ],
          if (_upazilas.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('upz-$_districtId'),
              initialValue: _upazilaId,
              decoration: const InputDecoration(labelText: 'Upazila / Thana'),
              items: _upazilas
                  .map((u) => DropdownMenuItem(value: u.id, child: Text(u.label(lang))))
                  .toList(),
              onChanged: (v) async {
                setState(() {
                  _upazilaId = v;
                  _areaId = null;
                  _areas = const [];
                });
                if (v != null) {
                  final list = await sl<CatalogRepository>().fetchAreas(v);
                  if (mounted) setState(() => _areas = list);
                }
              },
            ),
          ],
          if (_areas.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('area-$_upazilaId'),
              initialValue: _areaId,
              decoration: const InputDecoration(labelText: 'Area'),
              items: _areas
                  .map((a) => DropdownMenuItem(value: a.id, child: Text(a.label(lang))))
                  .toList(),
              onChanged: (v) => setState(() => _areaId = v),
            ),
          ],
          SwitchListTile(
            title: const Text('Delivery available'),
            value: _delivery,
            onChanged: (v) => setState(() => _delivery = v),
          ),
          SwitchListTile(
            title: const Text('Show my phone number'),
            value: _showPhone,
            onChanged: (v) => setState(() => _showPhone = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _submitting ? null : () => _submit(false),
                  child: Text(s.saveDraft),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _submitting ? null : () => _submit(true),
                  child: Text(s.publishNow),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
