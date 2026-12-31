import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/di.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../catalog/presentation/bloc/catalog_cubit.dart';
import '../bloc/search_bloc.dart';
import '../widgets/listing_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initialCategoryId, this.initialQuery});
  final String? initialCategoryId;
  final String? initialQuery;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final SearchBloc _bloc;
  late final TextEditingController _queryCtrl;
  final _picker = ImagePicker();
  String? _categoryId;
  String? _condition;
  String _sort = 'relevance';
  String _mode = 'hybrid';
  bool _deliveryOnly = false;

  @override
  void initState() {
    super.initState();
    _bloc = sl<SearchBloc>();
    _queryCtrl = TextEditingController(text: widget.initialQuery ?? '');
    _categoryId = widget.initialCategoryId;
    _runSearch();
  }

  void _runSearch() {
    final lang = context.read<AppSettingsCubit>().state.locale.languageCode;
    _bloc.add(
      SearchRequested(
        query: _queryCtrl.text.trim(),
        lang: lang,
        categoryId: _categoryId,
        condition: _condition,
        deliveryOnly: _deliveryOnly,
        sort: _sort,
        mode: _mode,
      ),
    );
  }

  Future<void> _pickAndSearchImage(ImageSource source, AppStrings s) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (picked == null) return;
      _bloc.add(ImageSearchRequested(filePath: picked.path, categoryId: _categoryId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.imageSearchFailed)),
        );
      }
    }
  }

  void _showImageSourceSheet(AppStrings s) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(s.camera),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndSearchImage(ImageSource.camera, s);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(s.gallery),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndSearchImage(ImageSource.gallery, s);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final s = AppStrings(lang);
    final categories = context.watch<CatalogCubit>().state.categories;

    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(title: Text(s.search)),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _runSearch(),
                      decoration: InputDecoration(
                        hintText: s.searchHint,
                        prefixIcon: const Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.outlined(
                    tooltip: s.searchByImage,
                    onPressed: () => _showImageSourceSheet(s),
                    icon: const Icon(Icons.camera_alt_outlined),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    onPressed: _runSearch,
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
            ),
            BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Row(
                  children: [
                    for (final entry in <(String, String, bool)>[
                      ('hybrid', s.hybridAi, true),
                      ('semantic', s.semantic, true),
                      ('keyword', s.keyword, false),
                    ]) ...[
                      ChoiceChip(
                        avatar: entry.$3 ? const Icon(Icons.auto_awesome, size: 15) : null,
                        label: Text(entry.$2, style: const TextStyle(fontSize: 12)),
                        selected: !state.isImageSearch && _mode == entry.$1,
                        onSelected: (_) {
                          setState(() => _mode = entry.$1);
                          _runSearch();
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (state.isImageSearch) ...[
                      InputChip(
                        avatar: const Icon(Icons.camera_alt, size: 15),
                        label: Text(s.clearImageSearch, style: const TextStyle(fontSize: 12)),
                        onDeleted: _runSearch,
                        onPressed: _runSearch,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Chip(
                      label: Text(state.activeMode, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  DropdownButton<String?>(
                    value: _categoryId,
                    hint: Text(s.categories),
                    items: [
                      DropdownMenuItem(value: null, child: Text(s.allAds)),
                      ...categories.map(
                        (c) => DropdownMenuItem(value: c.id, child: Text(c.label(lang))),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() => _categoryId = v);
                      _runSearch();
                    },
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _sort,
                    items: const [
                      DropdownMenuItem(value: 'relevance', child: Text('Relevant')),
                      DropdownMenuItem(value: 'newest', child: Text('Newest')),
                      DropdownMenuItem(value: 'price_asc', child: Text('Price ↑')),
                      DropdownMenuItem(value: 'price_desc', child: Text('Price ↓')),
                    ],
                    onChanged: (v) {
                      setState(() => _sort = v ?? 'relevance');
                      _runSearch();
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Delivery'),
                    selected: _deliveryOnly,
                    onSelected: (v) {
                      setState(() => _deliveryOnly = v);
                      _runSearch();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.error != null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(state.error!, textAlign: TextAlign.center),
                      ),
                    );
                  }
                  if (state.items.isEmpty) {
                    return Center(child: Text(s.noAds));
                  }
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
          ],
        ),
      ),
    );
  }
}
