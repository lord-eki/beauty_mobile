import '../entities/business.dart';
import '../entities/category.dart';
import '../../../../core/errors/failures.dart';

/// Search parameters passed through use case → repository → data source.
/// Keeping them in one object makes adding new filters easy later
/// without changing every method signature.
class SearchParams {
  final String? query;
  final String? categoryId;
  final double? lat;
  final double? lng;
  final double? radiusKm;
  final int page;

  const SearchParams({
    this.query,
    this.categoryId,
    this.lat,
    this.lng,
    this.radiusKm,
    this.page = 1,
  });

  // Used as the Hive cache key and Riverpod family parameter
  String get cacheKey =>
      '${query ?? ''}_${categoryId ?? ''}_${lat ?? ''}_${lng ?? ''}_$page';

  // Riverpod families need == and hashCode to avoid duplicate providers
  @override
  bool operator ==(Object other) =>
      other is SearchParams && other.cacheKey == cacheKey;

  @override
  int get hashCode => cacheKey.hashCode;
}

abstract class IDiscoveryRepository {
  /// Fetch all active top-level categories.
  Future<({List<Category>? categories, Failure? failure})> getCategories();

  /// Search services by query, location, and optional category filter.
  Future<({List<Business>? businesses, bool hasNextPage, Failure? failure})>
  searchBusinesses(SearchParams params);

  /// Fetch featured/recommended businesses for the home feed.
  Future<({List<Business>? businesses, Failure? failure})>
  getFeaturedBusinesses({double? lat, double? lng});

  /// Fetch full details for a single business including all services.
  Future<({Business? business, Failure? failure})>
  getBusinessDetail(String businessId);
}