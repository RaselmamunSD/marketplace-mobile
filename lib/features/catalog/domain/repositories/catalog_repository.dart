import '../entities/catalog_entities.dart';

abstract class CatalogRepository {
  Future<List<CategoryEntity>> fetchCategories();
  Future<List<LocationEntity>> fetchDivisions();
  Future<List<LocationEntity>> fetchDistricts(String divisionId);
  Future<List<LocationEntity>> fetchUpazilas(String districtId);
  Future<List<LocationEntity>> fetchAreas(String upazilaId);
}
