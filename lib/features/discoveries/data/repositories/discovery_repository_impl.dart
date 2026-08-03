import 'package:hive_flutter/hive_flutter.dart';
import '../datasources/discovery_remote_datasource.dart';
import '../models/business_model.dart';
import '../models/category_model.dart';
import '../../domain/entities/business.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/i_discovery_repository.dart';
import '../../../../core/errors/failures.dart';

/// Cache TTL — results older than this are refetched from the API.
const _cacheTtlMinutes = 15;

class DiscoveryRepositoryImpl implements IDiscoveryRepository {
  const DiscoveryRepositoryImpl({
    required DiscoveryRemoteDataSource remoteDataSource,
    required Box<dynamic> businessesBox,
    required Box<dynamic> categoriesBox,
  })  : _remote        = remoteDataSource,
        _businessesBox = businessesBox,
        _categoriesBox = categoriesBox;

  final DiscoveryRemoteDataSource _remote;
  final Box<dynamic> _businessesBox;
  final Box<dynamic> _categoriesBox;

  // ── Categories ─────────────────────────────────────────────────────────────
  // Cache-first: categories almost never change so we cache for a long time.

  @override
  Future<({List<Category>? categories, Failure? failure})>
  getCategories() async {
    // Try cache first
    final cached = _getCachedCategories();
    if (cached != null) return (categories: cached, failure: null);

    final result = await _remote.getCategories();
    if (result.failure != null) return (categories: null, failure: result.failure);

    // Save to cache with timestamp
    _categoriesBox.put('categories', {
      'data':      result.categories!.map((c) => c.toJson()).toList(),
      'cached_at': DateTime.now().toIso8601String(),
    });

    return (
    categories: result.categories!.map((m) => m.toEntity()).toList(),
    failure: null,
    );
  }

  List<Category>? _getCachedCategories() {
    final raw = _categoriesBox.get('categories');
    if (raw == null) return null;
    final map   = Map<String, dynamic>.from(raw as Map);
    final cachedAt = DateTime.tryParse(map['cached_at'] as String? ?? '');
    if (cachedAt == null) return null;
    // Categories are valid for 24 hours
    if (DateTime.now().difference(cachedAt).inHours > 24) return null;
    final list = map['data'] as List;
    return list
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e as Map)).toEntity())
        .toList();
  }

  // ── Search ────────────────────────────────────────────────────────────────
  // Cache-first for identical queries, falls back to network on miss/expiry.

  @override
  Future<({List<Business>? businesses, bool hasNextPage, Failure? failure})>
  searchBusinesses(SearchParams params) async {
    // Only cache page 1 (subsequent pages aren't worth caching)
    if (params.page == 1) {
      final cached = _getCachedSearch(params.cacheKey);
      if (cached != null) {
        return (businesses: cached, hasNextPage: false, failure: null);
      }
    }

    final result = await _remote.searchBusinesses(params);
    if (result.failure != null) {
      return (businesses: null, hasNextPage: false, failure: result.failure);
    }

    if (params.page == 1) {
      _businessesBox.put('search_${params.cacheKey}', {
        'data':      result.businesses!.map((b) => b.toHive()).toList(),
        'cached_at': DateTime.now().toIso8601String(),
      });
    }

    return (
    businesses: result.businesses!.map((m) => m.toEntity()).toList(),
    hasNextPage: result.hasNextPage,
    failure: null,
    );
  }

  List<Business>? _getCachedSearch(String key) {
    final raw = _businessesBox.get('search_$key');
    if (raw == null) return null;
    final map      = Map<String, dynamic>.from(raw as Map);
    final cachedAt = DateTime.tryParse(map['cached_at'] as String? ?? '');
    if (cachedAt == null) return null;
    if (DateTime.now().difference(cachedAt).inMinutes > _cacheTtlMinutes) return null;
    final list = map['data'] as List;
    return list
        .map((e) => BusinessModel.fromHive(e as Map).toEntity())
        .toList();
  }

  // ── Featured ──────────────────────────────────────────────────────────────

  @override
  Future<({List<Business>? businesses, Failure? failure})>
  getFeaturedBusinesses({double? lat, double? lng}) async {
    final cached = _getCachedSearch('featured');
    if (cached != null) return (businesses: cached, failure: null);

    final result = await _remote.getFeaturedBusinesses(lat: lat, lng: lng);
    if (result.failure != null) return (businesses: null, failure: result.failure);

    _businessesBox.put('search_featured', {
      'data':      result.businesses!.map((b) => b.toHive()).toList(),
      'cached_at': DateTime.now().toIso8601String(),
    });

    return (
    businesses: result.businesses!.map((m) => m.toEntity()).toList(),
    failure: null,
    );
  }

  // ── Business detail ───────────────────────────────────────────────────────
  // Always fetches fresh — detail page needs complete data including services.

  @override
  Future<({Business? business, Failure? failure})>
  getBusinessDetail(String businessId) async {
    final result = await _remote.getBusinessDetail(businessId);
    if (result.failure != null) return (business: null, failure: result.failure);
    return (business: result.business!.toEntity(), failure: null);
  }
}