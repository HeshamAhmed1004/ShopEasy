// TODO: Add the cart item entity.
import 'package:equatable/equatable.dart';

import '../../../products/domain/entities/product.dart';

/// One line in the cart: a product + how many of it.
///
/// This is a domain entity, like [Product] — it describes what a cart
/// line *is*, with no JSON, no Flutter, no storage code. The cart is
/// in-memory only (Day 7), so there is no model/data layer for it;
/// see EXPLAIN-day7.md for why that is honest for now.
///
/// It extends [Equatable] so two CartItems with the same product and
/// quantity compare as equal — that is what lets Cubit states be
/// compared and lets tests (and BlocBuilder) notice real changes.
class CartItem extends Equatable {
  final Product product;
  final int quantity;

  const CartItem({
    required this.product,
    required this.quantity,
  });

  /// What this line costs: the price the customer actually pays
  /// (after discount) times how many they are buying.
  double get lineTotal => product.discountedPrice * quantity;

  /// Returns a NEW CartItem with the given changes. CartItems are
  /// never edited in place — the Cubit swaps the old item for a new
  /// one in a new list (immutable updates, see cart_cubit.dart).
  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [product.id, quantity];
}
