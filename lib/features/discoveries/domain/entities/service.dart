import 'category.dart';

class Service {
  final String id;
  final String businessProfileId;
  final Category category;
  final String name;
  final String? description;
  final double? priceMin;
  final double? priceMax;
  final int? durationMinutes;
  final List<String> images;
  final bool isHomeService;
  final bool isActive;

  const Service({
    required this.id,
    required this.businessProfileId,
    required this.category,
    required this.name,
    this.description,
    this.priceMin,
    this.priceMax,
    this.durationMinutes,
    required this.images,
    required this.isHomeService,
    required this.isActive,
  });

  bool get hasPriceRange =>
      priceMin != null && priceMax != null && priceMin != priceMax;

  String? get thumbnailUrl => images.isNotEmpty ? images.first : null;
}