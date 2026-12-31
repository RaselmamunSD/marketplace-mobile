import 'package:equatable/equatable.dart';

import '../../../listings/domain/entities/listing_entity.dart';

class StoreEntity extends Equatable {
  const StoreEntity({
    required this.id,
    required this.slug,
    required this.name,
    required this.businessType,
    this.description,
    this.logoUrl,
    this.coverUrl,
    this.address,
    this.contactPhone,
    this.isVerified = false,
    this.followersCount = 0,
    this.ratingAvg = 0.0,
    this.reviewsCount = 0,
  });

  final String id;
  final String slug;
  final String name;
  final String businessType;
  final String? description;
  final String? logoUrl;
  final String? coverUrl;
  final String? address;
  final String? contactPhone;
  final bool isVerified;
  final int followersCount;
  final double ratingAvg;
  final int reviewsCount;

  factory StoreEntity.fromJson(Map<String, dynamic> j) => StoreEntity(
        id: j['id'] as String,
        slug: j['slug'] as String,
        name: j['name'] as String,
        businessType: (j['business_type'] as String?) ?? 'general',
        description: j['description'] as String?,
        logoUrl: j['logo_url'] as String?,
        coverUrl: j['cover_url'] as String?,
        address: j['address'] as String?,
        contactPhone: j['contact_phone'] as String?,
        isVerified: (j['is_verified'] as bool?) ?? false,
        followersCount: (j['followers_count'] as int?) ?? 0,
        ratingAvg: ((j['rating_avg'] as num?) ?? 0).toDouble(),
        reviewsCount: (j['reviews_count'] as int?) ?? 0,
      );

  @override
  List<Object?> get props => [id, slug, name, isVerified, followersCount, ratingAvg];
}

class StoreBranchEntity {
  const StoreBranchEntity({
    required this.id,
    required this.name,
    required this.address,
    this.phone,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String address;
  final String? phone;
  final bool isPrimary;

  factory StoreBranchEntity.fromJson(Map<String, dynamic> j) => StoreBranchEntity(
        id: j['id'] as String,
        name: j['name'] as String,
        address: j['address'] as String,
        phone: j['phone'] as String?,
        isPrimary: (j['is_primary'] as bool?) ?? false,
      );
}

class StoreReviewEntity {
  const StoreReviewEntity({
    required this.id,
    required this.rating,
    this.comment,
    this.ownerReply,
    required this.createdAt,
  });

  final String id;
  final int rating;
  final String? comment;
  final String? ownerReply;
  final String createdAt;

  factory StoreReviewEntity.fromJson(Map<String, dynamic> j) => StoreReviewEntity(
        id: j['id'] as String,
        rating: (j['rating'] as int?) ?? 5,
        comment: j['comment'] as String?,
        ownerReply: j['owner_reply'] as String?,
        createdAt: (j['created_at'] as String?) ?? '',
      );
}

class StoreDetailEntity {
  const StoreDetailEntity({
    required this.store,
    required this.branches,
    required this.listings,
  });

  final StoreEntity store;
  final List<StoreBranchEntity> branches;
  final List<ListingEntity> listings;
}
