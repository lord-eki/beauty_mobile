import '../entities/business.dart';
import '../entities/category.dart';
import '../repositories/i_discovery_repository.dart';
import '../../../../core/errors/failures.dart';

// ── Get categories ────────────────────────────────────────────────────────────
// Used by: home screen category chips, search filter sheet

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repo);
  final IDiscoveryRepository _repo;

  Future<({List<Category>? categories, Failure? failure})> call() =>
      _repo.getCategories();
}

// ── Search businesses ─────────────────────────────────────────────────────────
// Used by: search screen, category detail screen

class SearchBusinessesUseCase {
  const SearchBusinessesUseCase(this._repo);
  final IDiscoveryRepository _repo;

  Future<({List<Business>? businesses, bool hasNextPage, Failure? failure})>
  call(SearchParams params) => _repo.searchBusinesses(params);
}

// ── Get featured businesses ───────────────────────────────────────────────────
// Used by: home screen "Nearby" and "Featured" sections

class GetFeaturedBusinessesUseCase {
  const GetFeaturedBusinessesUseCase(this._repo);
  final IDiscoveryRepository _repo;

  Future<({List<Business>? businesses, Failure? failure})> call({
    double? lat,
    double? lng,
  }) =>
      _repo.getFeaturedBusinesses(lat: lat, lng: lng);
}

// ── Get business detail ───────────────────────────────────────────────────────
// Used by: business detail screen

class GetBusinessDetailUseCase {
  const GetBusinessDetailUseCase(this._repo);
  final IDiscoveryRepository _repo;

  Future<({Business? business, Failure? failure})> call(String businessId) =>
      _repo.getBusinessDetail(businessId);
}