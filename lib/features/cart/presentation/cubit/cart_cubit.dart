// TODO: Add cart state management.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import 'cart_state.dart';

/// Holds the shopping cart for the whole app.
///
/// This Cubit is created ONCE, above every screen (in main.dart's
/// MultiBlocProvider), because two different places need it:
/// Product Details *writes* to it (Add to Cart), and the Cart tab
/// plus the bottom-nav badge *read* it. State that more than one
/// screen needs must live above all of them — see EXPLAIN-day7.md.
///
/// Every method follows the same immutable pattern:
///   1. copy the current list,
///   2. change the copy (add / replace / remove one item),
///   3. emit a brand-new state holding the new list.
/// The old list is never edited in place — that is what makes
/// Equatable comparisons (and BlocBuilder rebuilds) work correctly.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  /// Adds [quantity] of [product] to the cart.
  ///
  /// If the product is already in the cart, its line's quantity
  /// grows — the cart never shows two lines for the same product.
  void add(Product product, {int quantity = 1}) {
    final items = [...state.items];
    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      // Already in the cart: replace that line with a copy whose
      // quantity is old + new.
      final existing = items[index];
      items[index] =
          existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      items.add(CartItem(product: product, quantity: quantity));
    }
    emit(state.copyWith(items: items));
  }

  /// Removes the line for [productId] completely, whatever its
  /// quantity was. This is the bin button on the Cart screen.
  void remove(int productId) {
    emit(state.copyWith(
      items:
          state.items.where((item) => item.product.id != productId).toList(),
    ));
  }

  /// +1 on a cart line. Stops at the product's stock — the shop
  /// cannot sell more than it has (same rule as the Details
  /// quantity selector).
  void increment(int productId) {
    emit(state.copyWith(
      items: state.items.map((item) {
        if (item.product.id != productId) return item;
        if (item.quantity >= item.product.stock) return item;
        return item.copyWith(quantity: item.quantity + 1);
      }).toList(),
    ));
  }

  /// −1 on a cart line.
  ///
  /// Design decision: decrementing a line whose quantity is 1
  /// REMOVES the line. Quantity 0 is not a real thing in a cart —
  /// a line with nothing in it should not exist. (The alternative,
  /// stopping at 1 and forcing the user to tap the bin, is also
  /// used by real apps; we chose the faster one.)
  void decrement(int productId) {
    final items = <CartItem>[];
    for (final item in state.items) {
      if (item.product.id != productId) {
        items.add(item);
      } else if (item.quantity > 1) {
        items.add(item.copyWith(quantity: item.quantity - 1));
      }
      // quantity == 1 and decrementing: the item is simply
      // not added to the new list — that is the removal.
    }
    emit(state.copyWith(items: items));
  }

  /// Empties the whole cart. Nothing calls this yet — Day 9's
  /// Checkout Summary will call it after "Place Order" succeeds.
  void clear() {
    emit(const CartState());
  }
}
