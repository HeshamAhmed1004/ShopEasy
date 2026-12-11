
import '../../data/models/product_model.dart';
import '../entities/category.dart';
import '../entities/product.dart';

/// The domain layer's contract for getting products.
///
/// This is ONLY an interface — it says *what* the app can do, not *how*.
/// The data layer (`ProductRepositoryImpl`) implements it with Dio.
/// Cubits depend on this interface, so the API could be swapped later
/// (or faked in a test) without touching the presentation layer.
abstract class ProductRepository {
  Future<ProductsPage> getProducts({
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  });

  Future<Product> getProductById(int id);

  Future<List<ProductCategory>> getCategories();

  Future<ProductsPage> getProductsByCategory(
    String slug, {
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  });

  Future<ProductsPage> searchProducts(
    String query, {
    int limit = 20,
    int skip = 0,
    String? sortBy,
    String? order,
  });
}

