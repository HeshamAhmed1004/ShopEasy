import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import 'products_state.dart';

/// Holds the product list state so widgets do not need FutureBuilder.
///
/// It works against the domain [ProductRepository] interface — it does
/// not know Dio or DummyJSON exist. That is the clean-architecture rule:
/// Presentation -> Domain -> Data. (The impl import below is only the
/// default wiring used when no repository is passed in.)
///
/// Day 3–4: the same verbs, plus `loadCategories`, `applySort` and
/// `reload`. The Home screen reads all of this with
/// `BlocBuilder<ProductsCubit, ProductsState>`.
class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({ProductRepository? repository})
      : _repository = repository ?? ProductRepositoryImpl(),
        super(const ProductsState());

  final ProductRepository _repository;
  static const int _pageSize = 20;

  Future<void> loadFirstPage() async {
    emit(state.copyWith(isLoading: true, clearFilter: true));
    try {
      final page = await _repository.getProducts(
        limit: _pageSize,
        sortBy: state.sortBy,
        order: state.sortOrder,
      );
      emit(state.copyWith(
        products: page.products,
        total: page.total,
        skip: page.skip,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// Re-runs whatever view is currently active (all / search / category)
  /// with the current sort, without clearing any filter. This is what the
  /// Retry button uses — unlike loadFirstPage(), it does NOT reset to "All".
  Future<void> reload() async {
    await _reloadFirstPage();
  }

  /// Categories for the chips row. Loaded once; a failure leaves the row
  /// empty instead of breaking the grid — categories are a nice-to-have,
  /// the products are the point.
  Future<void> loadCategories() async {
    if (state.categories.isNotEmpty) return;
    try {
      final categories = await _repository.getCategories();
      emit(state.copyWith(categories: categories));
    } catch (_) {
      // Deliberately silent: no error state, no Retry for the row.
    }
  }

  /// Server-side sort. Stores the sort, then re-fetches page 1 of
  /// whatever is currently active (all / search / category) — so the
  /// sort applies to the whole catalogue, not just the loaded page.
  /// Pass sortBy: null for "Featured" (no sorting).
  Future<void> applySort(String? sortBy, {String order = 'desc'}) async {
    if (sortBy == null) {
      emit(state.copyWith(clearSort: true));
    } else {
      emit(state.copyWith(sortBy: sortBy, sortOrder: order));
    }
    await _reloadFirstPage();
  }

  /// First page of the current view, keeping query / category / sort.
  /// Used by reload() and applySort().
  Future<void> _reloadFirstPage() async {
    emit(state.copyWith(isLoading: true));
    try {
      final page = await _fetchPage(skip: 0);
      emit(state.copyWith(
        products: page.products,
        total: page.total,
        skip: page.skip,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// Infinite scroll: only fetches when there is another page and
  /// one is not already loading.
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      // Next offset is how many products are already loaded. Pages start
      // at skip=0 and are contiguous, so state.skip (the last page's
      // offset) + products.length would double-count and skip a page.
      final nextSkip = state.products.length;
      final page = await _fetchPage(skip: nextSkip);
      emit(state.copyWith(
        products: [...state.products, ...page.products],
        total: page.total,
        skip: page.skip,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false, error: e.toString()));
    }
  }

  /// Searching clears any active category filter (and vice versa below).
  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return loadFirstPage();
    emit(state.copyWith(isLoading: true, query: trimmed, clearFilter: true));
    try {
      final page = await _repository.searchProducts(
        trimmed,
        limit: _pageSize,
        sortBy: state.sortBy,
        order: state.sortOrder,
      );
      emit(state.copyWith(
        products: page.products,
        total: page.total,
        skip: page.skip,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// Picking a category clears any active search query.
  Future<void> loadCategory(String slug) async {
    emit(state.copyWith(isLoading: true, categorySlug: slug, clearFilter: true));
    try {
      final page = await _repository.getProductsByCategory(
        slug,
        limit: _pageSize,
        sortBy: state.sortBy,
        order: state.sortOrder,
      );
      emit(state.copyWith(
        products: page.products,
        total: page.total,
        skip: page.skip,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// Price-range filter, applied client-side on the loaded products
  /// (DummyJSON has no price filter endpoint). No network call — the
  /// grid just re-reads `state.visibleProducts`. Either bound may be
  /// null, meaning "no limit on that side".
  void applyPriceRange({double? min, double? max}) {
    if (min == null && max == null) return clearPriceRange();
    emit(state.copyWith(
      minPrice: min,
      maxPrice: max,
      clearPriceFilter: min == null || max == null,
    ));
  }

  void clearPriceRange() {
    emit(state.copyWith(clearPriceFilter: true));
  }

  Future<ProductsPage> _fetchPage({required int skip}) {
    if (state.query != null) {
      return _repository.searchProducts(
        state.query!,
        limit: _pageSize,
        skip: skip,
        sortBy: state.sortBy,
        order: state.sortOrder,
      );
    }
    if (state.categorySlug != null) {
      return _repository.getProductsByCategory(
        state.categorySlug!,
        limit: _pageSize,
        skip: skip,
        sortBy: state.sortBy,
        order: state.sortOrder,
      );
    }
    return _repository.getProducts(
      limit: _pageSize,
      skip: skip,
      sortBy: state.sortBy,
      order: state.sortOrder,
    );
  }
}
