import '../../../../core/network/api_client.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/repositories/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._api);
  final ApiClient _api;

  @override
  Future<List<CategoryEntity>> fetchCategories() async {
    final resp = await _api.get('/categories', skipAuth: true);
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => CategoryEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LocationEntity>> fetchDivisions() async {
    final resp = await _api.get('/locations/divisions', skipAuth: true);
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => LocationEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LocationEntity>> fetchDistricts(String divisionId) async {
    final resp = await _api.get(
      '/locations/divisions/$divisionId/districts',
      skipAuth: true,
    );
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => LocationEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LocationEntity>> fetchUpazilas(String districtId) async {
    final resp = await _api.get(
      '/locations/districts/$districtId/upazilas',
      skipAuth: true,
    );
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => LocationEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LocationEntity>> fetchAreas(String upazilaId) async {
    final resp = await _api.get(
      '/locations/upazilas/$upazilaId/areas',
      skipAuth: true,
    );
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => LocationEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
