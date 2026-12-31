import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

class SearchRequested extends SearchEvent {
  const SearchRequested({
    this.query,
    this.lang = 'bn',
    this.categoryId,
    this.condition,
    this.maxPrice,
    this.deliveryOnly = false,
    this.sort = 'relevance',
    this.mode = 'hybrid',
  });

  final String? query;
  final String lang;
  final String? categoryId;
  final String? condition;
  final double? maxPrice;
  final bool deliveryOnly;
  final String sort;
  final String mode;

  @override
  List<Object?> get props => [query, lang, categoryId, condition, maxPrice, deliveryOnly, sort, mode];
}

class ImageSearchRequested extends SearchEvent {
  const ImageSearchRequested({
    required this.filePath,
    this.categoryId,
    this.limit = 12,
  });

  final String filePath;
  final String? categoryId;
  final int limit;

  @override
  List<Object?> get props => [filePath, categoryId, limit];
}

class SearchState extends Equatable {
  const SearchState({
    this.items = const [],
    this.total = 0,
    this.loading = false,
    this.error,
    this.activeMode = 'hybrid',
    this.isImageSearch = false,
    this.lastQuery = const SearchRequested(),
  });

  final List<ListingEntity> items;
  final int total;
  final bool loading;
  final String? error;
  final String activeMode;
  final bool isImageSearch;
  final SearchRequested lastQuery;

  @override
  List<Object?> get props => [items, total, loading, error, activeMode, isImageSearch, lastQuery];
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repo) : super(const SearchState()) {
    on<SearchRequested>(_onSearch);
    on<ImageSearchRequested>(_onImageSearch);
  }

  final ListingsRepository _repo;

  Future<void> _onSearch(SearchRequested event, Emitter<SearchState> emit) async {
    emit(SearchState(loading: true, activeMode: event.mode, lastQuery: event));
    try {
      final result = await _repo.search(
        query: event.query,
        lang: event.lang,
        categoryId: event.categoryId,
        condition: event.condition,
        maxPrice: event.maxPrice,
        deliveryOnly: event.deliveryOnly,
        sort: event.sort,
        mode: event.mode,
      );
      emit(
        SearchState(
          items: result.items,
          total: result.total,
          activeMode: result.mode ?? event.mode,
          lastQuery: event,
        ),
      );
    } catch (e) {
      emit(SearchState(error: e.toString(), activeMode: event.mode, lastQuery: event));
    }
  }

  Future<void> _onImageSearch(ImageSearchRequested event, Emitter<SearchState> emit) async {
    emit(
      SearchState(
        loading: true,
        activeMode: 'image_similarity',
        isImageSearch: true,
        lastQuery: state.lastQuery,
      ),
    );
    try {
      final result = await _repo.searchByImage(
        event.filePath,
        categoryId: event.categoryId,
        limit: event.limit,
      );
      emit(
        SearchState(
          items: result.items,
          total: result.total,
          activeMode: result.mode ?? 'image_similarity',
          isImageSearch: true,
          lastQuery: state.lastQuery,
        ),
      );
    } catch (e) {
      emit(
        SearchState(
          error: e.toString(),
          activeMode: 'image_similarity',
          isImageSearch: true,
          lastQuery: state.lastQuery,
        ),
      );
    }
  }
}
