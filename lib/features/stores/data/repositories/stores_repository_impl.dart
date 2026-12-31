import '../../../../core/network/api_client.dart';
import '../../../listings/data/models/listing_model.dart';
import '../../domain/entities/store_entity.dart';
import '../../domain/repositories/stores_repository.dart';

class StoresRepositoryImpl implements StoresRepository {
  StoresRepositoryImpl(this._api);
  final ApiClient _api;

  @override
  Future<List<StoreEntity>> fetchStores({
    String? query,
    String? businessType,
    bool verifiedOnly = false,
  }) async {
    final q = <String, dynamic>{
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (businessType != null && businessType.isNotEmpty) 'business_type': businessType,
      if (verifiedOnly) 'verified_only': true,
    };
    final resp = await _api.get('/stores', query: q, skipAuth: true);
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list.map((e) => StoreEntity.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<StoreDetailEntity> fetchStoreDetail(String slugOrId) async {
    final resp = await _api.get('/stores/$slugOrId', skipAuth: true);
    final data = resp['data'] as Map<String, dynamic>;
    final store = StoreEntity.fromJson(data);
    final branches = (data['branches'] as List<dynamic>? ?? const [])
        .map((e) => StoreBranchEntity.fromJson(e as Map<String, dynamic>))
        .toList();
    final listings = (data['listings'] as List<dynamic>? ?? const [])
        .map((e) => ListingModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return StoreDetailEntity(store: store, branches: branches, listings: listings);
  }

  @override
  Future<int> setFollow(String storeId, {required bool follow}) async {
    final resp = follow
        ? await _api.post('/stores/$storeId/follow')
        : await _api.delete('/stores/$storeId/follow');
    return ((resp['data'] as Map<String, dynamic>)['followers_count'] as int?) ?? 0;
  }

  @override
  Future<List<StoreReviewEntity>> fetchReviews(String storeId) async {
    final resp = await _api.get('/stores/$storeId/reviews', skipAuth: true);
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list.map((e) => StoreReviewEntity.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> submitReview(String storeId, {required int rating, String? comment}) async {
    await _api.post('/stores/$storeId/reviews', data: {
      'rating': rating,
      if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
    });
  }

  @override
  Future<void> sendLead(
    String storeId, {
    required String name,
    required String phone,
    required String message,
  }) async {
    await _api.post(
      '/stores/$storeId/leads',
      data: {
        'name': name,
        'phone': phone,
        'message': message,
        'source': 'storefront',
      },
      skipAuth: true,
    );
  }
}
