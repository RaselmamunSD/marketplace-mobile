import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';

class ListingsListState extends Equatable {
  const ListingsListState({
    this.items = const [],
    this.loading = false,
    this.error,
  });

  final List<ListingEntity> items;
  final bool loading;
  final String? error;

  @override
  List<Object?> get props => [items, loading, error];
}

class MyAdsCubit extends Cubit<ListingsListState> {
  MyAdsCubit(this._repo) : super(const ListingsListState());
  final ListingsRepository _repo;

  Future<void> load() async {
    emit(const ListingsListState(loading: true));
    try {
      emit(ListingsListState(items: await _repo.fetchMyListings()));
    } catch (e) {
      emit(ListingsListState(error: e.toString()));
    }
  }

  Future<void> runAction(String id, String action) async {
    if (action == 'delete') {
      await _repo.deleteListing(id);
    } else {
      await _repo.runListingAction(id, action);
    }
    await load();
  }
}

class FavoritesCubit extends Cubit<ListingsListState> {
  FavoritesCubit(this._repo) : super(const ListingsListState());
  final ListingsRepository _repo;

  Future<void> load() async {
    emit(const ListingsListState(loading: true));
    try {
      emit(ListingsListState(items: await _repo.fetchFavorites()));
    } catch (e) {
      emit(ListingsListState(error: e.toString()));
    }
  }

  Future<void> toggle(String listingId, {required bool isFavorited}) async {
    if (isFavorited) {
      await _repo.removeFavorite(listingId);
    } else {
      await _repo.addFavorite(listingId);
    }
    await load();
  }
}
