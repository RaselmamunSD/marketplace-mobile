import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  const CategoryEntity({
    required this.id,
    this.parentId,
    required this.slug,
    required this.nameEn,
    required this.nameBn,
    this.icon,
    this.children = const [],
  });

  final String id;
  final String? parentId;
  final String slug;
  final String nameEn;
  final String nameBn;
  final String? icon;
  final List<CategoryEntity> children;

  String label(String locale) => locale == 'bn' ? nameBn : nameEn;

  factory CategoryEntity.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] as List<dynamic>? ?? const [];
    return CategoryEntity(
      id: json['id'] as String,
      parentId: json['parent_id'] as String?,
      slug: json['slug'] as String,
      nameEn: json['name_en'] as String,
      nameBn: json['name_bn'] as String,
      icon: json['icon'] as String?,
      children: rawChildren
          .map((e) => CategoryEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, slug, nameEn, nameBn];
}

class LocationEntity extends Equatable {
  const LocationEntity({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameBn,
    this.lat,
    this.lon,
  });

  final String id;
  final String slug;
  final String nameEn;
  final String nameBn;
  final double? lat;
  final double? lon;

  String label(String locale) => locale == 'bn' ? nameBn : nameEn;

  factory LocationEntity.fromJson(Map<String, dynamic> json) {
    return LocationEntity(
      id: json['id'] as String,
      slug: json['slug'] as String,
      nameEn: json['name_en'] as String,
      nameBn: json['name_bn'] as String,
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [id, slug];
}
