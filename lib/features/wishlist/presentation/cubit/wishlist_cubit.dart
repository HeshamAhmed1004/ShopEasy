// TODO: Add wishlist state management.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/domain/entities/product.dart';
import '../../domain/repositories/wishlist_repository.dart';
import 'wishlist_state.dart';

/// Holds the wishlist for the whole app (Day 8).
///
/// Created ONCE, above every screen (in main.dart's
/// MultiBlocProvider), next to ProductsCubit and CartCubit — the
/// same rule as Day 7: Product Details *writes* to it (the heart),
/// the Wishlist tab *reads* it, and the bottom-nav badge *watches*
/// it, so it must live above all three.
///
/// Difference from CartCubit: this Cubit talks to a repository,
/// because the wishlist is PERSISTED in Hive. Every change does
/// two things, in this order:
///   1. write through to Hive (via the repository), then
///   2. emit the new state.
/// The screen only ever sees step 2 — but step 1 is what makes
/// the heart still be filled after the app is killed and reopened.
/// That order matters: emit first and a crash before the write
/// would show a heart the next launch cannot explain.
///
/// The Cubit loads itself: the constructor starts `_load()`, so
/// main.dart just creates it — `WishlistCubit(repository: ...)`
/// — with no cascade. The first state is "loading", then the
/// loaded list arrives.
class WishlistCubit extends Cubit<WishlistState> {
  WishlistCubit({required this.repository})
      : super(const WishlistState(isLoading: true)) {
    _load();
  }

  final WishlistRepository repository;

  Future<void> _load() async {
    final items = await repository.loadWishlist();
    emit(WishlistState(items: items, isLoading: false));
  }

  /// The heart button: adds the product if it is not saved,
  /// removes it if it is. One method, one tap, both directions —
  /// the screen never has to ask "which one?" first.
  Future<void> toggle(Product product) async {
    if (state.isFavorite(product.id)) {
      await repository.removeFromWishlist(product.id);
      emit(state.copyWith(
        items: state.items
            .where((item) => item.id != product.id)
            .toList(),
      ));
    } else {
      await repository.addToWishlist(product);
      emit(state.copyWith(items: [...state.items, product]));
    }
  }

  /// Removes a product by id. This is the bin button on the
  /// Wishlist screen. Removing a product that is not saved is a
  /// no-op in Hive, and the list filter below leaves the state
  /// unchanged in that case too.
  Future<void> remove(int productId) async {
    await repository.removeFromWishlist(productId);
    emit(state.copyWith(
      items:
          state.items.where((item) => item.id != productId).toList(),
    ));
  }
}
