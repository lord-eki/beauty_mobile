import '../../domain/entities/category.dart';

class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? icon;
  final String? parentId;
  final int sortOrder;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.parentId,
    required this.sortOrder,
    required this.isActive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id:        json['id'].toString(),
    name:      json['name'] as String,
    slug:      json['slug'] as String,
    icon:      json['icon'] as String?,
    parentId:  json['parent_id']?.toString(),
    sortOrder: json['sort_order'] as int? ?? 0,
    isActive:  json['is_active'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'slug': slug, 'icon': icon,
    'parent_id': parentId, 'sort_order': sortOrder, 'is_active': isActive,
  };

  Category toEntity() => Category(
    id: id, name: name, slug: slug, icon: icon,
    parentId: parentId, sortOrder: sortOrder, isActive: isActive,
  );
}