import 'package:dio/dio.dart';

import '../../../../core/failure.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_model.dart';

/// Data-layer implementation of the domain [ProductRepository] interface.
///
/// Day 10 change — friendly errors: every call now goes through
/// [_guard], which catches Dio's technical exceptions and rethrows
/// them as a [Failure] with a sentence a user can understand.
/// The Cubit and the screens do not change at all: they already
/// display `e.toString()`, and Failure.toString() is the message.
///
/// Why here and not in the Cubit? Clean Architecture: the Cubit
/// (presentation) must not know Dio exists. Translating Dio errors
/// is the data layer's job — this file is the border where
/// technical errors become user language.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({ProductRemoteDataSource? remoteDataSource})
    : _remote = remoteDataSource ?? ProductRemoteDataSource();

  final ProductRemoteDataSource _remote;

  /// Runs [call]; converts any DioException into a [Failure].
  /// Non-Dio errors are rethrown untouched — hiding a real bug
  /// behind "Something went wrong" would make it undebuggable.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw Failure(_friendlyMessage(e));
    }
  }

  String _friendlyMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        // This is the airplane-mode case Hesham hit on Day 2
        // ("Failed host lookup"). Now the user reads this instead.
        return 'No internet connection. Check your connection and tap Retry.';
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The connection is too slow. Please try again.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code != null && code >= 500) {
          return 'The server is having a problem. Please try again later.';
        }
        return 'Something went wrong (error $code). Please try again.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.badCertificate:
        return 'A secure connection could not be made.';
      case DioExceptionType.transformTimeout: // <-- add this line
        return 'The connection is too slow. Please try again.';
    }
  }

  @override
  Future<ProductsPage> getProducts({
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  }) => _guard(
    () => _remote.getProducts(
      limit: limit,
      skip: skip,
      sortBy: sortBy,
      order: order,
    ),
  );

  @override
  Future<Product> getProductById(int id) =>
      _guard(() => _remote.getProductById(id));

  @override
  Future<List<ProductCategory>> getCategories() =>
      _guard(() => _remote.getCategories());

  @override
  Future<ProductsPage> getProductsByCategory(
    String slug, {
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  }) => _guard(
    () => _remote.getProductsByCategory(
      slug,
      limit: limit,
      skip: skip,
      sortBy: sortBy,
      order: order,
    ),
  );

  @override
  Future<ProductsPage> searchProducts(
    String query, {
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  }) => _guard(
    () => _remote.searchProducts(
      query,
      limit: limit,
      skip: skip,
      sortBy: sortBy,
      order: order,
    ),
  );
}
