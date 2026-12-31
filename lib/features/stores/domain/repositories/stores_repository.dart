import '../entities/store_entity.dart';

abstract class StoresRepository {
  Future<List<StoreEntity>> fetchStores({
    String? query,
    String? businessType,
    bool verifiedOnly = false,
  });
  Future<StoreDetailEntity> fetchStoreDetail(String slugOrId);
  Future<int> setFollow(String storeId, {required bool follow});
  Future<List<StoreReviewEntity>> fetchReviews(String storeId);
  Future<void> submitReview(String storeId, {required int rating, String? comment});
  Future<void> sendLead(
    String storeId, {
    required String name,
    required String phone,
    required String message,
  });
}
