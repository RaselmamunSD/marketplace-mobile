import '../../domain/entities/listing_entity.dart';

class ListingModel extends ListingEntity {
  const ListingModel({
    required super.id,
    required super.sellerId,
    required super.categoryId,
    required super.slug,
    required super.title,
    required super.description,
    super.priceBdt,
    required super.priceType,
    required super.condition,
    required super.status,
    super.brand,
    super.model,
    super.deliveryAvailable,
    super.showPhone,
    super.isSponsored,
    super.viewsCount,
    super.favoritesCount,
    super.phoneRevealsCount,
    super.areaLabel,
    super.images,
    super.attributes,
    super.publishedAt,
    required super.createdAt,
  });

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] as Map<String, dynamic>?;
    final rawImages = json['images'] as List<dynamic>? ?? const [];
    return ListingModel(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      categoryId: json['category_id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priceBdt: (json['price_bdt'] as num?)?.toDouble(),
      priceType: (json['price_type'] as String?) ?? 'negotiable',
      condition: (json['condition'] as String?) ?? 'used',
      status: (json['status'] as String?) ?? 'active',
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      deliveryAvailable: (json['delivery_available'] as bool?) ?? false,
      showPhone: (json['show_phone'] as bool?) ?? true,
      isSponsored: (json['is_sponsored'] as bool?) ?? false,
      viewsCount: (json['views_count'] as int?) ?? 0,
      favoritesCount: (json['favorites_count'] as int?) ?? 0,
      phoneRevealsCount: (json['phone_reveals_count'] as int?) ?? 0,
      areaLabel: loc?['public_area_label'] as String?,
      images: rawImages.map((raw) {
        final m = raw as Map<String, dynamic>;
        return ListingImageEntity(
          id: m['id'] as String,
          mediaId: m['media_id'] as String,
          url: m['url'] as String,
          thumbUrl: m['thumb_url'] as String,
          isCover: (m['is_cover'] as bool?) ?? false,
        );
      }).toList(),
      attributes: (json['attributes'] as Map<String, dynamic>?) ?? const {},
      publishedAt: json['published_at'] as String?,
      createdAt: json['created_at'] as String,
    );
  }
}

class PublicSellerModel extends PublicSellerEntity {
  const PublicSellerModel({
    required super.id,
    required super.fullName,
    super.phoneVerified,
    super.isVerifiedSeller,
    super.memberSince,
    super.followersCount,
  });

  factory PublicSellerModel.fromJson(Map<String, dynamic> json) {
    return PublicSellerModel(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?) ?? '',
      phoneVerified: (json['phone_verified'] as bool?) ?? false,
      isVerifiedSeller: (json['is_verified_seller'] as bool?) ?? false,
      memberSince: json['member_since'] as String?,
      followersCount: (json['followers_count'] as int?) ?? 0,
    );
  }
}
