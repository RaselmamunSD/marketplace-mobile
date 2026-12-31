import '../entities/listing_entity.dart';

class SearchResult {
  const SearchResult({required this.items, required this.total, this.mode});
  final List<ListingEntity> items;
  final int total;
  final String? mode;
}

abstract class ListingsRepository {
  Future<SearchResult> fetchLatest({int limit = 16});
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
  });
  Future<SearchResult> searchByImage(
    String filePath, {
    String? categoryId,
    int limit = 12,
  });
  Future<List<ListingEntity>> fetchSimilarListings(String listingId, {int limit = 6});
  Future<List<ListingEntity>> fetchTrendingRecommendations({int limit = 6});
  Future<List<ListingEntity>> fetchPersonalizedRecommendations({int limit = 6});
  Future<ListingEntity> fetchDetail(String slugOrId);
  Future<PublicSellerEntity> fetchSeller(String sellerId);
  Future<String> revealPhone(String listingId);
  Future<void> reportListing(String listingId, String reason, String? details);
  Future<String> uploadImage(String filePath);
  Future<ListingEntity> createListing(Map<String, dynamic> payload);
  Future<List<ListingEntity>> fetchMyListings();
  Future<void> runListingAction(String id, String action);
  Future<void> deleteListing(String id);
  Future<List<ListingEntity>> fetchFavorites();
  Future<void> addFavorite(String listingId);
  Future<void> removeFavorite(String listingId);
}
