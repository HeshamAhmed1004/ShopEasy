import 'package:dio/dio.dart';

import '../../../../core/constants.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// The ONLY class that talks to DummyJSON (with Dio — your preference).
///
/// It returns data-layer models and throws on error. The repository impl
/// sits on top of this; Cubits and screens never see Dio at all.
///
/// Day 10 change: this class no longer wraps DioException into a
/// generic Exception. That wrapping (from Day 1) hid the error type,
/// so the repository's friendly-message translation never ran and
/// users saw raw "Failed host lookup" text (Hesham's screenshot,
/// 2026-12-10). Now DioException travels up untouched and
/// ProductRepositoryImpl._guard turns it into a Failure.
/// Free API, no signup, no API key.
class ProductRemoteDataSource {
  ProductRemoteDataSource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConstants.baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  /// Paginated products. `limit`/`skip` drive infinite scroll:
  /// first page is limit=20, skip=0; next page is skip=20, then 40...
  /// `sortBy`/`order` are server-side sorting, e.g. sortBy='price',
  /// order='asc'. They are only sent when non-null, so "Featured"
  /// (no sort) sends a plain request exactly like Day 1.
  Future<ProductsPage> getProducts({
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  }) async {
    final json = await _get(
      'products',
      queryParameters: _pageParams(
        limit: limit,
        skip: skip,
        sortBy: sortBy,
        order: order,
      ),
    );
    return ProductsPage.fromJson(json);
  }

  Future<ProductModel> getProductById(int id) async {
    final json = await _get('products/$id');
    return ProductModel.fromJson(json);
  }

  /// Categories come back as a bare list of slug/name/url objects.
  Future<List<ProductCategoryModel>> getCategories() async {
    final response = await _dio.get('products/categories');
    final list = response.data as List<dynamic>? ?? [];
    return list
        .map((e) => ProductCategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProductsPage> getProductsByCategory(
    String slug, {
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  }) async {
    final json = await _get(
      'products/category/$slug',
      queryParameters: _pageParams(
        limit: limit,
        skip: skip,
        sortBy: sortBy,
        order: order,
      ),
    );
    return ProductsPage.fromJson(json);
  }

  Future<ProductsPage> searchProducts(
    String query, {
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  }) async {
    final json = await _get(
      'products/search',
      queryParameters: {
        'q': query,
        ..._pageParams(limit: limit, skip: skip, sortBy: sortBy, order: order),
      },
    );
    return ProductsPage.fromJson(json);
  }

  /// Shared query params for every paginated list endpoint.
  /// Sort params are only added when the Cubit actually set a sort.
  Map<String, dynamic> _pageParams({
    required int limit,
    required int skip,
    String? sortBy,
    String? order,
  }) {
    final params = <String, dynamic>{'limit': limit, 'skip': skip};
    if (sortBy != null) params['sortBy'] = sortBy;
    if (order != null) params['order'] = order;
    return params;
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _dio.get(path, queryParameters: queryParameters);
    // Dio already decodes JSON into a Map — no jsonDecode needed.
    return response.data as Map<String, dynamic>;
  }
}
