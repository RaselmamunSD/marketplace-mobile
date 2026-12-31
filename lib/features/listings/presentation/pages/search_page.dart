import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  String? _categoryId;
  String? _condition;
  String _sort = 'relevance';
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _runSearch,
                    icon: const Icon(Icons.tune),
                  ),
                ],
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
                    return Center(child: Text(state.error!));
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
