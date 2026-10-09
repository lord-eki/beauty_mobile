import 'package:beauty_app/core/core.dart';
import 'package:dio/dio.dart';

import '../../../dashboard/domain/entities/product.dart';
import '../../domain/repositories/i_discovery_repository.dart';
import '../models/business_model.dart';
import '../models/category_model.dart';

class DiscoveryRemoteDataSource {

  const DiscoveryRemoteDataSource(this._dio);
  final Dio _dio;

  //GET /api/categories
Future<({List<CategoryModel>? categories , Failure? failure})> getCategories() async {
  try {
    final res = await _dio.get('/categories');
    final list = res.data['data'] as List;

    return (
    categories: list
        .map((e) =>
        CategoryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(), failure:null
    );
  } on DioException catch (e) {
    return (categories: null, failure: AppException
        .fromDioError(e)
        .failure);
  }
  catch (e) {
    return (categories: null, failure: UnknownFailure(e.toString()));
  }


}

//GET /api/search/services
Future<({List<BusinessModel>? businesses , bool hasNextPage , Failure? failure})> searchBusinesses(SearchParams params) async {

  try{
    final res = await _dio.get('/search/services' , queryParameters: {
      if(params.query != null) 'query':params.query,
      if(params.categoryId != null) 'category': params.categoryId,
      if(params.lat != null) 'lat': params.lat,
      if(params.lng != null) 'lng': params.lng,
      if(params.radiusKm != null) 'radius':params.radiusKm,
      'page':params.page
    });

    final data = res.data['data'] as List;
    final meta = res.data['meta'];
    final pagination = meta?['pagination'];
    final currentPage = pagination?['current_page'] as int? ?? 1;
    final totalPages = pagination?['total_pages'] as int? ?? 1;

    return (
    businesses: data.map((e) => BusinessModel.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    hasNextPage: currentPage < totalPages,
    failure: null
    );
  }on DioException catch(e){
    return (businesses: null , hasNextPage: false , failure: AppException.fromDioError(e).failure);
  }
  catch(e){
    return (businesses: null , hasNextPage: false , failure: UnknownFailure(e.toString()));
  }

}

// GET /api/search/services?featured=true&lat=&lng=
  Future<({List<BusinessModel>? businesses, Failure? failure})>
  getFeaturedBusinesses({double? lat, double? lng}) async {
    try {
      final res = await _dio.get('/search/services', queryParameters: {
        'featured': true,
        'lat': ?lat,
        'lng': ?lng,
        'per_page': 10,
      });
      final data = res.data['data'] as List;
      return (
      businesses: data
          .map((e) => BusinessModel.fromJson(Map<String, dynamic>.from(e as Map)))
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
      final res = await _dio.get('/search/products', queryParameters: {
        'per_page': perPage,
      });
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

  // GET /api/products/{id}  (public product detail)
  Future<({Product? product, Failure? failure})> getProduct(String id) async {
    try {
      final res = await _dio.get('/products/$id');
      final data = Map<String, dynamic>.from(res.data['data'] as Map);
      return (product: Product.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (product: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (product: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/public/business/{id}
  Future<({BusinessModel? business, Failure? failure})>
  getBusinessDetail(String businessId) async {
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