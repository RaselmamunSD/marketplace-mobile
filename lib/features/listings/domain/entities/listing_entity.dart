import 'package:equatable/equatable.dart';

class ListingImageEntity extends Equatable {
  const ListingImageEntity({
    required this.id,
    required this.mediaId,
    required this.url,
    required this.thumbUrl,
    this.isCover = false,
  });

  final String id;
  final String mediaId;
  final String url;
  final String thumbUrl;
  final bool isCover;

  @override
  List<Object?> get props => [id, url, isCover];
}

class ListingEntity extends Equatable {
  const ListingEntity({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.slug,
    required this.title,
    required this.description,
    this.priceBdt,
    required this.priceType,
    required this.condition,
    required this.status,
    this.brand,
    this.model,
    this.deliveryAvailable = false,
    this.showPhone = true,
    this.isSponsored = false,
    this.viewsCount = 0,
    this.favoritesCount = 0,
    this.phoneRevealsCount = 0,
    this.areaLabel,
    this.images = const [],
    this.attributes = const {},
    this.publishedAt,
    required this.createdAt,
  });

  final String id;
  final String sellerId;
  final String categoryId;
  final String slug;
  final String title;
  final String description;
  final double? priceBdt;
  final String priceType;
  final String condition;
  final String status;
  final String? brand;
  final String? model;
  final bool deliveryAvailable;
  final bool showPhone;
  final bool isSponsored;
  final int viewsCount;
  final int favoritesCount;
  final int phoneRevealsCount;
  final String? areaLabel;
  final List<ListingImageEntity> images;
  final Map<String, dynamic> attributes;
  final String? publishedAt;
  final String createdAt;

  String? get coverThumb => images.isNotEmpty ? images.first.thumbUrl : null;

  @override
  List<Object?> get props => [id, slug, title, priceBdt, status, viewsCount];
}

class PublicSellerEntity extends Equatable {
  const PublicSellerEntity({
    required this.id,
    required this.fullName,
    this.phoneVerified = false,
    this.isVerifiedSeller = false,
    this.memberSince,
    this.followersCount = 0,
  });

  final String id;
  final String fullName;
  final bool phoneVerified;
  final bool isVerifiedSeller;
  final String? memberSince;
  final int followersCount;

  @override
  List<Object?> get props => [id, fullName, phoneVerified, isVerifiedSeller];
}
