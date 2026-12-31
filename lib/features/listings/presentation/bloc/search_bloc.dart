import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';

class SearchRequested extends Equatable {
  const SearchRequested({
    this.query,
    this.lang = 'bn',
    this.categoryId,
    this.condition,
    this.maxPrice,
    this.deliveryOnly = false,
    this.sort = 'relevance',
  });

  final String? query;
  final String lang;
  final String? categoryId;
  final String? condition;
  final double? maxPrice;
  final bool deliveryOnly;
  final String sort;

  @override
  List<Object?> get props => [query, lang, categoryId, condition, maxPrice, deliveryOnly, sort];
}

class SearchState extends Equatable {
  const SearchState({
    this.items = const [],
    this.total = 0,
    this.loading = false,
    this.error,
    this.lastQuery = const SearchRequested(),
  });

  final List<ListingEntity> items;
  final int total;
  final bool loading;
  final String? error;
  final SearchRequested lastQuery;

  @override
  List<Object?> get props => [items, total, loading, error, lastQuery];
}

class SearchBloc extends Bloc<SearchRequested, SearchState> {
  SearchBloc(this._repo) : super(const SearchState()) {
    on<SearchRequested>(_onSearch);
  }

  final ListingsRepository _repo;

  Future<void> _onSearch(SearchRequested event, Emitter<SearchState> emit) async {
    emit(SearchState(loading: true, lastQuery: event));
    try {
      final result = await _repo.search(
        query: event.query,
        lang: event.lang,
        categoryId: event.categoryId,
        condition: event.condition,
        maxPrice: event.maxPrice,
        deliveryOnly: event.deliveryOnly,
        sort: event.sort,
      );
      emit(SearchState(items: result.items, total: result.total, lastQuery: event));
    } catch (e) {
      emit(SearchState(error: e.toString(), lastQuery: event));
    }
  }
}
