import 'package:beauty_app/core/core.dart';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../dashboard/domain/entities/product.dart';
import '../../domain/entities/listing.dart';
import '../../domain/repositories/i_discovery_repository.dart';
import '../models/business_model.dart';
import '../models/category_model.dart';

class DiscoveryRemoteDataSource {
  DiscoveryRemoteDataSource(this._dio, {Box<dynamic>? cacheBox})
    : _cache = cacheBox;

  final Dio _dio;
  final Box<dynamic>? _cache;

  //GET /api/categories
  Future<({List<CategoryModel>? categories, Failure? failure})>
  getCategories() async {
    try {
      final res = await _dio.get('/categories');
      final list = res.data['data'] as List;

      return (
        categories: list
            .map(
              (e) =>
                  CategoryModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (categories: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (categories: null, failure: UnknownFailure(e.toString()));
    }
  }

  //GET /api/search/services
  Future<
    ({List<BusinessModel>? businesses, bool hasNextPage, Failure? failure})
  >
  searchBusinesses(SearchParams params) async {
    try {
      final res = await _dio.get(
        '/search/services',
        queryParameters: {
          if (params.query != null) 'query': params.query,
          if (params.categoryId != null) 'category': params.categoryId,
          if (params.lat != null) 'lat': params.lat,
          if (params.lng != null) 'lng': params.lng,
          if (params.radiusKm != null) 'radius': params.radiusKm,
          'page': params.page,
        },
      );

      final data = res.data['data'] as List;
      final meta = res.data['meta'];
      final pagination = meta?['pagination'];
      final currentPage = pagination?['current_page'] as int? ?? 1;
      final totalPages = pagination?['total_pages'] as int? ?? 1;

      return (
        businesses: data
            .map(
              (e) =>
                  BusinessModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        hasNextPage: currentPage < totalPages,
        failure: null,
      );
    } on DioException catch (e) {
      return (
        businesses: null,
        hasNextPage: false,
        failure: AppException.fromDioError(e).failure,
      );
    } catch (e) {
      return (
        businesses: null,
        hasNextPage: false,
        failure: UnknownFailure(e.toString()),
      );
    }
  }

  // GET /api/search/services?featured=true&lat=&lng=
  Future<({List<BusinessModel>? businesses, Failure? failure})>
  getFeaturedBusinesses({double? lat, double? lng}) async {
    try {
      final res = await _dio.get(
        '/search/services',
        queryParameters: {
          'featured': true,
          'lat': ?lat,
          'lng': ?lng,
          'per_page': 10,
        },
      );
      final data = res.data['data'] as List;
      return (
        businesses: data
            .map(
              (e) =>
                  BusinessModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (businesses: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (businesses: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/search/products  (newest active products, public)
  Future<({List<Product>? products, Failure? failure})> getLatestProducts({
    int perPage = 10,
  }) async {
    try {
      final res = await _dio.get(
        '/search/products',
        queryParameters: {'per_page': perPage},
      );
      final data = res.data['data'] as List;
      return (
        products: data
            .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (products: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (products: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/search/services + /api/search/products,

  Future<
    ({List<Listing>? items, bool hasNextPage, bool fromCache, Failure? failure})
  >
  getListings({
    String? query,
    String? categoryId,
    ListingType? type,
    int page = 1,
    int perPage = 10,
    int seed = 0,
  }) async {
    final cacheable =
        page == 1 &&
        (query == null || query.trim().isEmpty) &&
        categoryId == null;
    final cacheKey = 'home_feed_${type?.name ?? 'all'}';

    try {
      final params = <String, dynamic>{
        'page': page,
        'per_page': perPage,
        'seed': seed,
        if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
        'category': ?categoryId,
      };

      final svc = type == ListingType.product
          ? null
          : _dio.get('/search/services', queryParameters: params);
      final prd = type == ListingType.service
          ? null
          : _dio.get('/search/products', queryParameters: params);

      final responses = await Future.wait([?svc, ?prd]);

      final svcItems = <Listing>[];
      final prdItems = <Listing>[];
      final raw = <Map<String, dynamic>>[];
      var hasNext = false;
      var i = 0;

      void collect(dynamic res, ListingType t) {
        final data = res.data['data'] as List? ?? const [];

        for (final e in data) {
          final m = Map<String, dynamic>.from(e as Map);
          raw.add({'t': t.name, 'j': m});

          if (cacheable) _putDetail(t.name, m['id'], m);
          (t == ListingType.service ? svcItems : prdItems).add(
            t == ListingType.service
                ? Listing.fromService(m)
                : Listing.fromProduct(m),
          );
        }

        final pg = res.data['meta']?['pagination'];
        final cur = pg?['current_page'] as int? ?? 1;
        final last = pg?['total_pages'] as int? ?? 1;
        if (cur < last) hasNext = true;
      }

      if (svc != null) collect(responses[i++], ListingType.service);
      if (prd != null) collect(responses[i++], ListingType.product);

      final items = _rank(svcItems, prdItems);

      if (cacheable && _cache != null) {
        try {
          await _cache.put(cacheKey, jsonEncode(raw));
        } catch (_) {}
      }

      return (
        items: items,
        hasNextPage: hasNext,
        fromCache: false,
        failure: null,
      );
    } on DioException catch (e) {
      final failure = AppException.fromDioError(e).failure;
      final offline = failure is NetworkFailure || failure is TimeoutFailure;
      if (offline && cacheable) {
        final cached = _readCache(cacheKey);
        if (cached != null) {
          return (
            items: cached,
            hasNextPage: false,
            fromCache: true,
            failure: null,
          );
        }
      }
      return (
        items: null,
        hasNextPage: false,
        fromCache: false,
        failure: failure,
      );
    } catch (e) {
      return (
        items: null,
        hasNextPage: false,
        fromCache: false,
        failure: UnknownFailure(e.toString()),
      );
    }
  }

  List<Listing>? _readCache(String key) {
    try {
      final stored = _cache?.get(key);
      if (stored is! String) return null;
      final list = (jsonDecode(stored) as List).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        final j = Map<String, dynamic>.from(m['j'] as Map);
        return m['t'] == ListingType.service.name
            ? Listing.fromService(j)
            : Listing.fromProduct(j);
      }).toList()..sort(_boostThenNewest);
      return list.isEmpty ? null : list;
    } catch (_) {
      return null;
    }
  }

  //  Saved copies of individual listings (so detail pages work offline)

  void _putDetail(String type, dynamic id, Map<String, dynamic> json) {
    try {
      _cache?.put('detail_${type}_$id', jsonEncode(json));
    } catch (_) {}
  }

  Map<String, dynamic>? _readDetail(String type, dynamic id) {
    try {
      final stored = _cache?.get('detail_${type}_$id');
      if (stored is! String) return null;
      return Map<String, dynamic>.from(jsonDecode(stored) as Map);
    } catch (_) {
      return null;
    }
  }

  static int _newestFirst(Listing a, Listing b) {
    final x = a.createdAt, y = b.createdAt;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return y.compareTo(x);
  }

  static List<Listing> _rank(List<Listing> svc, List<Listing> prd) {
    final boosted = _interleave(
      svc.where((l) => l.isBoosted).toList(),
      prd.where((l) => l.isBoosted).toList(),
    );

    final rest = [
      ...svc.where((l) => !l.isBoosted),
      ...prd.where((l) => !l.isBoosted),
    ]..sort(_newestFirst);

    return [...boosted, ...rest];
  }

  // Boosted first . Services and Products interleaved

  static List<Listing> _interleave(List<Listing> a, List<Listing> b) {
    final out = <Listing>[];

    for (var i = 0; i < a.length || i < b.length; i++) {
      if (i < a.length) out.add(a[i]);
      if (i < b.length) out.add(b[i]);
    }

    return out;
  }

  static int _boostThenNewest(Listing a, Listing b) =>
      a.isBoosted != b.isBoosted ? (a.isBoosted ? -1 : 1) : _newestFirst(a, b);

  // GET /api/services/{id}  (public service detail)
  Future<({Listing? service, Failure? failure})> getService(String id) async {
    try {
      final res = await _dio.get('/services/$id');
      final data = Map<String, dynamic>.from(res.data['data'] as Map);
      _putDetail('service', id, data);
      return (service: Listing.fromService(data), failure: null);
    } on DioException catch (e) {
      final failure = AppException.fromDioError(e).failure;
      if (failure is NetworkFailure || failure is TimeoutFailure) {
        final saved = _readDetail('service', id);
        if (saved != null) {
          return (service: Listing.fromService(saved), failure: null);
        }
      }
      return (service: null, failure: failure);
    } catch (e) {
      return (service: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/products/{id}  (public product detail)
  Future<({Product? product, Failure? failure})> getProduct(String id) async {
    try {
      final res = await _dio.get('/products/$id');
      final data = Map<String, dynamic>.from(res.data['data'] as Map);
      _putDetail('product', id, data);
      return (product: Product.fromJson(data), failure: null);
    } on DioException catch (e) {
      final failure = AppException.fromDioError(e).failure;
      if (failure is NetworkFailure || failure is TimeoutFailure) {
        final saved = _readDetail('product', id);
        if (saved != null) {
          return (product: Product.fromJson(saved), failure: null);
        }
      }
      return (product: null, failure: failure);
    } catch (e) {
      return (product: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/public/business/{id}
  Future<({BusinessModel? business, Failure? failure})> getBusinessDetail(
    String businessId,
  ) async {
    try {
      final res = await _dio.get('/public/business/$businessId');
      final data = res.data['data'] as Map<String, dynamic>;
      return (business: BusinessModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (business: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (business: null, failure: UnknownFailure(e.toString()));
    }
  }
}
