import 'package:equatable/equatable.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';

/// State for [ProductsCubit] — one state object, not a Future in the widget.
///
/// The UI (later, with BlocBuilder) switches on this:
/// loading -> spinner, error -> message + Retry, loaded with empty list -> "No products found".
class ProductsState extends Equatable {
  /// Every product loaded so far (all pages), before the price filter.
  final List<Product> products;
  final int total;
  final int skip;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final String? query;
  final String? categorySlug;

  /// Client-side price filter. DummyJSON has no price endpoint, so the
  /// Cubit filters the already-loaded products by these bounds.
  final double? minPrice;
  final double? maxPrice;

  /// All categories for the chips row (loaded once by the Cubit).
  final List<ProductCategory> categories;

  /// Server-side sort, sent to DummyJSON as `sortBy` / `order`:
  /// sortBy is 'price', 'rating', or null (Featured = no sorting).
  /// sortOrder is 'asc' or 'desc'.
  final String? sortBy;
  final String? sortOrder;

  const ProductsState({
    this.products = const [],
    this.total = 0,
    this.skip = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.query,
    this.categorySlug,
    this.minPrice,
    this.maxPrice,
    this.categories = const [],
    this.sortBy,
    this.sortOrder,
  });

  // Loaded count is products.length. `skip` is only the last page's
  // offset, so skip + products.length double-counts and would stop
  // infinite scroll early (after 80 of 194 products).
  bool get hasMore => products.length < total;
  bool get isEmpty => !isLoading && error == null && products.isEmpty;
  bool get hasPriceFilter => minPrice != null || maxPrice != null;
  bool get hasSort => sortBy != null;

  /// Products the grid should actually show: [products] after the
  /// price-range filter is applied.
  List<Product> get visibleProducts {
    if (!hasPriceFilter) return products;
    return products.where((p) {
      if (minPrice != null && p.price < minPrice!) return false;
      if (maxPrice != null && p.price > maxPrice!) return false;
      return true;
    }).toList();
  }

  bool get isFilterEmpty =>
      !isLoading && error == null && products.isNotEmpty && visibleProducts.isEmpty;

  ProductsState copyWith({
    List<Product>? products,
    int? total,
    int? skip,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    String? query,
    String? categorySlug,
    double? minPrice,
    double? maxPrice,
    List<ProductCategory>? categories,
    String? sortBy,
    String? sortOrder,
    bool clearFilter = false,
    bool clearPriceFilter = false,
    bool clearSort = false,
  }) {
    return ProductsState(
      products: products ?? this.products,
      total: total ?? this.total,
      skip: skip ?? this.skip,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      // Searching clears the category filter and picking a category
      // clears the search — the caller sets one and passes clearFilter,
      // which nulls the other.
      query: query ?? (clearFilter ? null : this.query),
      categorySlug: categorySlug ?? (clearFilter ? null : this.categorySlug),
      minPrice: minPrice ?? (clearPriceFilter ? null : this.minPrice),
      maxPrice: maxPrice ?? (clearPriceFilter ? null : this.maxPrice),
      categories: categories ?? this.categories,
      // Sort survives search/category changes (it is a view preference,
      // not a filter) unless the caller passes clearSort.
      sortBy: sortBy ?? (clearSort ? null : this.sortBy),
      sortOrder: sortOrder ?? (clearSort ? null : this.sortOrder),
    );
  }

  @override
  List<Object?> get props => [
        products,
        total,
        skip,
        isLoading,
        isLoadingMore,
        error,
        query,
        categorySlug,
        minPrice,
        maxPrice,
        categories,
        sortBy,
        sortOrder,
      ];
}
