// TODO: Implement the wishlist domain repository.
import '../../../products/domain/entities/product.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/wishlist_local_data_source.dart';

/// The wishlist repository implementation (Day 8).
///
/// Thin on purpose: every method is one line delegating to the
/// Hive data source. There is no mapping to do — the data source
/// already returns `Product` entities — and no error translation
/// yet (Hive reads/writes here are local and fast; if one ever
/// throws, the Cubit will see it — see EXPLAIN-day8.md §5).
///
/// Wiring: created in `main.dart` as
/// `WishlistRepositoryImpl(localDataSource: WishlistLocalDataSource())`
/// and handed to `WishlistCubit`. Swap this class for another
/// implementation and no screen or Cubit changes.
class WishlistRepositoryImpl implements WishlistRepository {
  WishlistRepositoryImpl({required this.localDataSource});

  final WishlistLocalDataSource localDataSource;

  @override
  Future<List<Product>> loadWishlist() async {
    // loadAll is synchronous (the box is already open), but the
    // interface is async so the Cubit treats Hive exactly like it
    // treats the API: await, then emit. Consistency beats speed.
    return localDataSource.loadAll();
  }

  @override
  Future<void> addToWishlist(Product product) {
    return localDataSource.save(product);
  }

  @override
  Future<void> removeFromWishlist(int productId) {
    return localDataSource.delete(productId);
  }

  @override
  Future<bool> isInWishlist(int productId) async {
    return localDataSource.contains(productId);
  }
}
