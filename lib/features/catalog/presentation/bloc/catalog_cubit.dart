import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/catalog_entities.dart';
import '../../domain/repositories/catalog_repository.dart';

class CatalogState extends Equatable {
  const CatalogState({
    this.categories = const [],
    this.divisions = const [],
    this.loading = false,
    this.error,
  });

  final List<CategoryEntity> categories;
  final List<LocationEntity> divisions;
  final bool loading;
  final String? error;

  @override
  List<Object?> get props => [categories, divisions, loading, error];
}

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repo) : super(const CatalogState());
  final CatalogRepository _repo;

  Future<void> loadInitial() async {
    emit(const CatalogState(loading: true));
    try {
      final results = await Future.wait([
        _repo.fetchCategories(),
        _repo.fetchDivisions(),
      ]);
      emit(
        CatalogState(
          categories: results[0] as List<CategoryEntity>,
          divisions: results[1] as List<LocationEntity>,
        ),
      );
    } catch (e) {
      emit(CatalogState(error: e.toString()));
    }
  }
}
