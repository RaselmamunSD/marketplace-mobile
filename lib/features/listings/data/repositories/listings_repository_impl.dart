import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/listing_entity.dart';
import '../../domain/repositories/listings_repository.dart';
import '../models/listing_model.dart';

class ListingsRepositoryImpl implements ListingsRepository {
  ListingsRepositoryImpl(this._api);
  final ApiClient _api;

  List<ListingEntity> _parseList(Map<String, dynamic> resp) {
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => ListingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SearchResult> fetchLatest({int limit = 16}) async {
    final resp = await _api.get('/listings', query: {'limit': limit}, skipAuth: true);
    final meta = resp['meta'] as Map<String, dynamic>? ?? const {};
    return SearchResult(items: _parseList(resp), total: (meta['total'] as int?) ?? 0);
  }

  @override
  Future<SearchResult> search({
    String? query,
    String lang = 'bn',
    String? categoryId,
    String? condition,
    double? minPrice,
    double? maxPrice,
    bool? deliveryOnly,
    String sort = 'relevance',
    String mode = 'hybrid',
    int page = 1,
    int limit = 20,
  }) async {
    final q = <String, dynamic>{
      'lang': lang,
      'sort': sort,
      'mode': mode,
      'page': page,
      'limit': limit,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
      if (condition != null && condition.isNotEmpty) 'condition': condition,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (deliveryOnly == true) 'delivery': true,
    };
    final resp = await _api.get('/search', query: q, skipAuth: true);
    final meta = resp['meta'] as Map<String, dynamic>? ?? const {};
    return SearchResult(
      items: _parseList(resp),
      total: (meta['total'] as int?) ?? 0,
      mode: meta['mode'] as String?,
    );
  }

  @override
  Future<SearchResult> searchByImage(
    String filePath, {
    String? categoryId,
    int limit = 12,
  }) async {
    final map = <String, dynamic>{
      'file': await MultipartFile.fromFile(filePath),
      'limit': limit,
      if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
    };
    final resp = await _api.post('/search/image', data: FormData.fromMap(map), skipAuth: true);
    final items = _parseList(resp);
    final meta = resp['meta'] as Map<String, dynamic>? ?? const {};
    return SearchResult(
      items: items,
      total: (meta['total'] as int?) ?? items.length,
      mode: (meta['mode'] as String?) ?? 'image_similarity',
    );
  }

  @override
  Future<List<ListingEntity>> fetchSimilarListings(String listingId, {int limit = 6}) async {
    final resp = await _api.get('/listings/$listingId/similar', query: {'limit': limit}, skipAuth: true);
    return _parseList(resp);
  }

  @override
  Future<List<ListingEntity>> fetchTrendingRecommendations({int limit = 6}) async {
    final resp = await _api.get('/recommendations/trending', query: {'limit': limit}, skipAuth: true);
    return _parseList(resp);
  }

  @override
  Future<List<ListingEntity>> fetchPersonalizedRecommendations({int limit = 6}) async {
    final resp = await _api.get('/recommendations/personalized', query: {'limit': limit});
    return _parseList(resp);
  }

  @override
  Future<ListingEntity> fetchDetail(String slugOrId) async {
    final resp = await _api.get('/listings/$slugOrId');
    return ListingModel.fromJson(resp['data'] as Map<String, dynamic>);
  }

  @override
  Future<PublicSellerEntity> fetchSeller(String sellerId) async {
    final resp = await _api.get('/users/$sellerId/public', skipAuth: true);
    return PublicSellerModel.fromJson(resp['data'] as Map<String, dynamic>);
  }

  @override
  Future<String> revealPhone(String listingId) async {
    final resp = await _api.get('/listings/$listingId/phone', skipAuth: true);
    return (resp['data'] as Map<String, dynamic>)['phone'] as String;
  }

  @override
  Future<void> reportListing(String listingId, String reason, String? details) async {
    await _api.post('/listings/$listingId/report', data: {
      'reason': reason,
      if (details != null && details.isNotEmpty) 'details': details,
    });
  }

  @override
  Future<String> uploadImage(String filePath) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    final resp = await _api.post('/media/upload', data: formData);
    return (resp['data'] as Map<String, dynamic>)['id'] as String;
  }

  @override
  Future<ListingEntity> createListing(Map<String, dynamic> payload) async {
    final resp = await _api.post('/listings', data: payload);
    return ListingModel.fromJson(resp['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<ListingEntity>> fetchMyListings() async {
    final resp = await _api.get('/listings/me');
    return _parseList(resp);
  }

  @override
  Future<void> runListingAction(String id, String action) async {
    await _api.post('/listings/$id/$action');
  }

  @override
  Future<void> deleteListing(String id) async {
    await _api.delete('/listings/$id');
  }

  @override
  Future<List<ListingEntity>> fetchFavorites() async {
    final resp = await _api.get('/favorites');
    return _parseList(resp);
  }

  @override
  Future<void> addFavorite(String listingId) async {
    await _api.post('/favorites/$listingId');
  }

  @override
  Future<void> removeFavorite(String listingId) async {
    await _api.delete('/favorites/$listingId');
  }
}
