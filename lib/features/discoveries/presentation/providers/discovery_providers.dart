import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../dashboard/domain/entities/product.dart';
import '../../data/datasources/discovery_remote_datasource.dart';
import '../../domain/entities/listing.dart';
import '../../data/repositories/discovery_repository_impl.dart';
import '../../domain/entities/business.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/i_discovery_repository.dart';
import '../../domain/usecases/discovery_usecases.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/providers/core_providers.dart';

//  Dependency wiring

final discoveryRemoteDsProvider = Provider<DiscoveryRemoteDataSource>((ref) {
  return DiscoveryRemoteDataSource(
    ref.watch(dioProvider),
    cacheBox: ref.watch(businessesBoxProvider),
  );
});

final discoveryRepositoryProvider = Provider<IDiscoveryRepository>((ref) {
  return DiscoveryRepositoryImpl(
    remoteDataSource: ref.watch(discoveryRemoteDsProvider),
    businessesBox: ref.watch(businessesBoxProvider),
    categoriesBox: ref.watch(categoriesBoxProvider),
  );
});

final getCategoriesUseCaseProvider = Provider<GetCategoriesUseCase>(
  (ref) => GetCategoriesUseCase(ref.watch(discoveryRepositoryProvider)),
);
final searchBusinessesUseCaseProvider = Provider<SearchBusinessesUseCase>(
  (ref) => SearchBusinessesUseCase(ref.watch(discoveryRepositoryProvider)),
);
final getFeaturedUseCaseProvider = Provider<GetFeaturedBusinessesUseCase>(
  (ref) => GetFeaturedBusinessesUseCase(ref.watch(discoveryRepositoryProvider)),
);
final getBusinessDetailUseCaseProvider = Provider<GetBusinessDetailUseCase>(
  (ref) => GetBusinessDetailUseCase(ref.watch(discoveryRepositoryProvider)),
);

//  Categories

final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<Category>>(
      CategoriesNotifier.new,
    );

class CategoriesNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
    final result = await ref.read(getCategoriesUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.categories!;
  }
}

//  Latest products

final latestProductsProvider = FutureProvider<List<Product>>((ref) async {
  final result = await ref.watch(discoveryRemoteDsProvider).getLatestProducts();
  if (result.failure != null) throw result.failure!;
  return result.products!;
});

final productDetailProvider = FutureProvider.autoDispose
    .family<Product, String>((ref, id) async {
      final result = await ref.watch(discoveryRemoteDsProvider).getProduct(id);
      if (result.failure != null) throw result.failure!;
      return result.product!;
    });

//  Home feed

final homeFeedProvider = AsyncNotifierProvider<HomeFeedNotifier, List<Listing>>(
  HomeFeedNotifier.new,
);

class HomeFeedNotifier extends AsyncNotifier<List<Listing>> {
  ListingType? _type;
  ListingType? get type => _type;

  bool _offline = false;

  bool get isOffline => _offline;

  int _page = 1;
  bool _hasNext = false;
  bool _loadingMore =  false;
  int _seed = Random().nextInt(10);
  bool get hasNext => _hasNext && !_offline;

  @override
  Future<List<Listing>> build() => _load();

  Future<List<Listing>> _load() async {
    _page = 1;

    final r = await ref
        .read(discoveryRemoteDsProvider)
        .getListings(type: _type, perPage: 10, page: 1, seed: _seed);
    if (r.failure != null) throw r.failure!;
    _offline = r.fromCache;
    _hasNext = r.hasNextPage;

    return r.items!;
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !_hasNext || _offline) return;
    if(_loadingMore) return;
    _loadingMore =  true;

    try {
      final r = await ref
          .read(discoveryRemoteDsProvider)
          .getListings(type: _type, perPage: 10, page: _page + 1, seed: _seed);
      if (r.failure != null) return;
      if (!identical(state.value, current)) return;
      _page++;
      _hasNext = r.hasNextPage;
      final seen = current.map((l) => '${l.type.name}-${l.id}').toSet();
      state = AsyncData([
        ...current,
        ...r.items!.where((l) => seen.add('${l.type.name}-${l.id}')),
      ]);
    } finally {
      _loadingMore =  false;
    }
  }

  Future<void> setType(ListingType? t) async {
    _type = t;
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> refresh() async {
    _seed = Random().nextInt(10);
    state = await AsyncValue.guard(_load);
  }
}

final serviceDetailProvider = FutureProvider.autoDispose
    .family<Listing, String>((ref, id) async {
      final result = await ref.watch(discoveryRemoteDsProvider).getService(id);
      if (result.failure != null) throw result.failure!;
      return result.service!;
    });

//  Featured businesses

final featuredBusinessesProvider =
    AsyncNotifierProvider<FeaturedNotifier, List<Business>>(
      FeaturedNotifier.new,
    );

class FeaturedNotifier extends AsyncNotifier<List<Business>> {
  @override
  Future<List<Business>> build() async {
    final result = await ref.read(getFeaturedUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.businesses!;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(getFeaturedUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.businesses!;
    });
  }
}

//  Search state

class SearchState {
  final List<Listing> results;
  final int currentPage;
  final bool hasNextPage;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isRefreshing;
  final Failure? failure;
  final String? query;
  final String? categoryId;

  const SearchState({
    this.results = const [],
    this.currentPage = 0,
    this.hasNextPage = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.failure,
    this.query,
    this.categoryId,
  });

  bool get isEmpty => results.isEmpty && !isLoading;

  SearchState copyWith({
    List<Listing>? results,
    int? currentPage,
    bool? hasNextPage,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isRefreshing,
    Failure? failure,
    String? query,
    String? categoryId,
    bool clearFailure = false,
  }) {
    return SearchState(
      results: results ?? this.results,
      currentPage: currentPage ?? this.currentPage,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failure: clearFailure ? null : (failure ?? this.failure),
      query: query ?? this.query,
      categoryId: categoryId ?? this.categoryId,
    );
  }
}

final searchNotifierProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

class SearchNotifier extends Notifier<SearchState> {
  int _seed = Random().nextInt(10);
  @override
  SearchState build() => const SearchState();

  Future<({List<Listing>? businesses, bool hasNextPage, Failure? failure})>
  _fetch({String? query, String? categoryId, required int page}) async {
    final r = await ref
        .read(discoveryRemoteDsProvider)
        .getListings(query: query, categoryId: categoryId, page: page,seed: _seed);
    return (
      businesses: r.items,
      hasNextPage: r.hasNextPage,
      failure: r.failure,
    );
  }

  Future<void> search({String? query, String? categoryId}) async {
    if (query == state.query &&
        categoryId == state.categoryId &&
        state.results.isNotEmpty) {
      return;
    }

    _seed =  Random().nextInt(10);

    state = state.copyWith(
      isLoading: true,
      results: [],
      currentPage: 0,
      query: query,
      categoryId: categoryId,
      clearFailure: true,
    );

    final result = await _fetch(query: query, categoryId: categoryId, page: 1);

    if (result.failure != null) {
      state = state.copyWith(isLoading: false, failure: result.failure);
      return;
    }

    state = state.copyWith(
      isLoading: false,
      results: result.businesses ?? [],
      currentPage: 1,
      hasNextPage: result.hasNextPage,
    );
  }

  Future<void> loadMore() async {
    if (!state.hasNextPage || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true);

    final result = await _fetch(
      query: state.query,
      categoryId: state.categoryId,
      page: state.currentPage + 1,
    );

    if (result.failure != null) {
      state = state.copyWith(isLoadingMore: false, failure: result.failure);
      return;
    }

    state = state.copyWith(
      isLoadingMore: false,
      results: [...state.results, ...result.businesses ?? []],
      currentPage: state.currentPage + 1,
      hasNextPage: result.hasNextPage,
    );
  }

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    _seed =  Random().nextInt(10);
    state = state.copyWith(isRefreshing: true, clearFailure: true);

    final result = await _fetch(
      query: state.query,
      categoryId: state.categoryId,
      page: 1,
    );

    if (result.failure != null) {
      state = state.copyWith(isRefreshing: false, failure: result.failure);
      return;
    }

    state = state.copyWith(
      isRefreshing: false,
      results: result.businesses ?? [],
      currentPage: 1,
      hasNextPage: result.hasNextPage,
    );
  }

  void clearFailure() => state = state.copyWith(clearFailure: true);
}

final businessDetailProvider =
    AsyncNotifierProvider.family<BusinessDetailNotifier, Business, String>(
      (arg) => BusinessDetailNotifier(arg),
    );

class BusinessDetailNotifier extends AsyncNotifier<Business> {
  BusinessDetailNotifier(this.businessId);

  final String businessId;

  @override
  Future<Business> build() async {
    final result = await ref
        .read(getBusinessDetailUseCaseProvider)
        .call(businessId);
    if (result.failure != null) throw result.failure!;
    return result.business!;
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }
}

// Listing layout

enum ListingViewMode { cards, grid, tiles }

final listingViewModeProvider =
    NotifierProvider<ListingViewModeNotifier, ListingViewMode>(
      ListingViewModeNotifier.new,
    );

class ListingViewModeNotifier extends Notifier<ListingViewMode> {
  static const _key = 'listing_view_mode';

  @override
  ListingViewMode build() {
    final saved = ref.read(sharedPrefsProvider).getString(_key);
    return ListingViewMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ListingViewMode.cards,
    );
  }

  void set(ListingViewMode mode) {
    state = mode;
    ref.read(sharedPrefsProvider).setString(_key, mode.name);
  }
}
