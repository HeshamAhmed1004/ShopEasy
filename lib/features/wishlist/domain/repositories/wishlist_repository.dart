// TODO: Define the abstract wishlist repository.
import '../../../products/domain/entities/product.dart';

/// The wishlist repository contract (Day 8).
///
/// The domain layer: it says WHAT the wishlist can do, in plain
/// Dart, with no mention of Hive, boxes, or JSON. The Cubit talks
/// only to this interface; `WishlistRepositoryImpl` (data layer)
/// is the one that talks to Hive. That split is the point of the
/// repository pattern — see EXPLAIN-day8.md §2.
///
/// Compare with the products repository (Day 1): same shape, but
/// its data source was Dio + DummyJSON. Here the "remote" is a
/// Hive box on the phone. The Cubit cannot tell the difference.
abstract class WishlistRepository {
  /// All saved products, or `[]` if the wishlist is empty.
  Future<List<Product>> loadWishlist();

  /// Saves [product] (overwrites it if already saved).
  Future<void> addToWishlist(Product product);

  /// Removes the product with [productId]. Does nothing if it
  /// was not saved.
  Future<void> removeFromWishlist(int productId);

  /// True if the product is currently saved.
  Future<bool> isInWishlist(int productId);
}
