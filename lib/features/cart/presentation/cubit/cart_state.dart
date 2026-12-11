// TODO: Add cart Cubit states.
import 'package:equatable/equatable.dart';

import '../../domain/entities/cart_item.dart';

/// State for [CartCubit] — one state object holding the whole cart.
///
/// There is no loading / error here: the cart lives in memory, so
/// every change is instant and cannot fail. The interesting part is
/// the getters — the totals are *derived* from [items] every time
/// they are read, never stored separately. Store the lines, compute
/// the totals, and the numbers can never disagree with each other.
class CartState extends Equatable {
  /// One [CartItem] per product — never two lines for the same
  /// product. Adding a product that is already in the cart raises
  /// its quantity instead (see `CartCubit.add`).
  final List<CartItem> items;

  const CartState({this.items = const []});

  /// Total number of products in the cart, counting quantities:
  /// 2 × mascara + 1 × phone = 3. This is the number the badge on
  /// the bottom-nav cart icon shows.
  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.quantity);

  /// What the customer pays for the products themselves:
  /// the sum of every line's total (discounted price × quantity).
  /// Delivery is NOT included — that arrives on Day 9, on the
  /// Checkout Summary page, which will reuse this getter.
  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.lineTotal);

  bool get isEmpty => items.isEmpty;

  CartState copyWith({List<CartItem>? items}) {
    return CartState(items: items ?? this.items);
  }

  @override
  List<Object?> get props => [items];
}
