// TODO: Add Hive-backed wishlist data access.
import 'package:hive/hive.dart';

import '../../../products/data/models/product_model.dart';
import '../../../products/domain/entities/product.dart';

/// The Hive data source for the wishlist (Day 8).
///
/// This is the ONLY file in the app that knows Hive exists. It
/// opens no box itself — `main.dart` opens the box once at startup
/// (`Hive.openBox('wishlist')`) — it just reads and writes it.
///
/// How a product is stored: as a plain JSON-like `Map`, exactly
/// the map `ProductModel.toJson()` produces, under the product's
/// `id` as the key. No code generation, no `build_runner`, no
/// `@HiveType` adapters — the same trick the Day 1 README promised:
/// "Wishlist stores each product as a JSON map in a Hive box".
///
/// Why the `id` as key, not a list?
/// - `box.put(id, map)` overwrites the same product instead of
///   adding a duplicate — the wishlist can never hold two copies
///   of one product, by construction, not by a check in the Cubit.
/// - `box.containsKey(id)` answers "is this favourited?" in one
///   lookup, and `box.delete(id)` removes it.
/// - `box.values` gives every saved product back for loading.
class WishlistLocalDataSource {
  /// The box name. `main.dart` opens exactly this name, so the
  /// two must match — if you rename it here, rename it there too.
  static const String boxName = 'wishlist';

  Box get _box => Hive.box(boxName);

  /// All saved products, in the order they were added (Hive keeps
  /// insertion order for `values`). Returns `[]` when empty.
  List<Product> loadAll() {
    return _box.values.map((stored) {
      // Values come back as Map<dynamic, dynamic> from Hive, so
      // convert to the typed map ProductModel.fromJson expects.
      final map = Map<String, dynamic>.from(stored as Map);
      return ProductModel.fromJson(map);
    }).toList();
  }

  /// Saves [product] under its id. Adding a product that is
  /// already saved just overwrites it with the same data.
  Future<void> save(Product product) async {
    await _box.put(product.id, _toMap(product));
  }

  /// Deletes the product with this id. Deleting an id that is
  /// not saved does nothing — no error, which the Cubit relies on.
  Future<void> delete(int productId) async {
    await _box.delete(productId);
  }

  bool contains(int productId) => _box.containsKey(productId);

  /// Product -> plain map. This mirrors `ProductModel.toJson()`
  /// field for field, but is written here so the data source does
  /// not have to assume the Product it receives is a ProductModel
  /// (the entity has no `toJson` of its own — see EXPLAIN-day8.md).
  Map<String, dynamic> _toMap(Product product) {
    return {
      'id': product.id,
      'title': product.title,
      'description': product.description,
      'category': product.category,
      'price': product.price,
      'discountPercentage': product.discountPercentage,
      'rating': product.rating,
      'stock': product.stock,
      'brand': product.brand,
      'thumbnail': product.thumbnail,
      'images': product.images,
      'tags': product.tags,
    };
  }
}
