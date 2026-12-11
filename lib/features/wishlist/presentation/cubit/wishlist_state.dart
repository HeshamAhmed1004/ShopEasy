// TODO: Add wishlist Cubit states.
import 'package:equatable/equatable.dart';

import '../../../products/domain/entities/product.dart';

/// State for [WishlistCubit] — the saved products, plus whether
/// they are still being loaded from Hive.
///
/// There is a loading state here, unlike the Cart (Day 7): the
/// cart lived in memory, so it was instant; the wishlist must be
/// read back from the Hive box when the app starts, and that read
/// is async. The loading state is brief — Hive is local — but it
/// is real, so the screen shows a spinner instead of flashing an
/// empty wishlist for a frame. See EXPLAIN-day8.md §4.
class WishlistState extends Equatable {
  /// Saved products, in the order they were added.
  final List<Product> items;

  /// True only while the first load from Hive is running.
  final bool isLoading;

  const WishlistState({
    this.items = const [],
    this.isLoading = false,
  });

  bool get isEmpty => items.isEmpty;

  /// How many products are saved — the number the bottom-nav
  /// Wishlist badge shows (same idea as the cart badge, Day 7).
  int get count => items.length;

  /// Is this product currently saved? The Details screen's heart
  /// reads this through a BlocBuilder, so it turns red the moment
  /// the state changes — no setState on the screen itself.
  bool isFavorite(int productId) =>
      items.any((product) => product.id == productId);

  WishlistState copyWith({List<Product>? items, bool? isLoading}) {
    return WishlistState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        // Compare by ids, not by Product objects: Product is not
        // Equatable, so two equal products loaded at different
        // times would compare as different objects. Ids are the
        // stable identity — the same trick CartItem uses with
        // product.id in its props (Day 7).
        items.map((product) => product.id).toList(),
        isLoading,
      ];
}
