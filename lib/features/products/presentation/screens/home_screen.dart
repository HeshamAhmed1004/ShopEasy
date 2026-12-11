import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shop_easy/features/products/presentation/screens/product_details_screen.dart';

import '../cubit/products_cubit.dart';
import '../cubit/products_state.dart';
import '../widgets/category_chip.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/product_card.dart';

/// Full Home screen for Day 3–4.
///
/// Day 2 proved the Cubit + grid + pagination. Today the same grid
/// gains the things that make it a shop home screen:
/// - a search bar (server search, Enter to submit)
/// - a horizontal categories row (tap a chip → that category)
/// - sort (server-side: price low/high, rating) from the AppBar
/// - a price-range bottom sheet (client-side filter — see
///   PriceFilterSheet for why)
/// - a responsive grid: 2 columns on a phone, 3 on a wide phone /
///   small tablet, 4 on a large tablet.
///
/// The Cubit still owns everything. This screen only *reads* state
/// with BlocBuilder and *calls* Cubit methods on taps — same loop
/// as Day 2, just more verbs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Within 200 pixels of the bottom → ask for more products.
  /// The guard (already loading / no more pages) lives in the Cubit.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<ProductsCubit>().loadMore();
    }
  }

  void _openFilterSheet(ProductsState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => PriceFilterSheet(
            minPrice: state.minPrice,
            maxPrice: state.maxPrice,
          ),
    );
  }

  /// "Show all": clear the search box AND the Cubit filters.
  void _showAll() {
    _searchController.clear();
    context.read<ProductsCubit>().loadFirstPage();
  }

  String _sortLabel(ProductsState state) {
    if (state.sortBy == 'price' && state.sortOrder == 'asc') {
      return 'Price: low to high';
    }
    if (state.sortBy == 'price' && state.sortOrder == 'desc') {
      return 'Price: high to low';
    }
    if (state.sortBy == 'rating') return 'Top rated';
    return 'Featured';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopEasy'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            onSelected: (value) {
              final cubit = context.read<ProductsCubit>();
              switch (value) {
                case 'price-asc':
                  cubit.applySort('price', order: 'asc');
                case 'price-desc':
                  cubit.applySort('price', order: 'desc');
                case 'rating-desc':
                  cubit.applySort('rating', order: 'desc');
                default:
                  cubit.applySort(null);
              }
            },
            itemBuilder:
                (context) => const [
                  PopupMenuItem(value: 'featured', child: Text('Featured')),
                  PopupMenuItem(
                    value: 'price-asc',
                    child: Text('Price: low to high'),
                  ),
                  PopupMenuItem(
                    value: 'price-desc',
                    child: Text('Price: high to low'),
                  ),
                  PopupMenuItem(value: 'rating-desc', child: Text('Top rated')),
                ],
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          // 1) First page still loading -> full-screen spinner.
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Loading failed and we have nothing to show -> error + Retry.
          //    reload() re-runs the CURRENT view (search / category /
          //    all), unlike loadFirstPage() which resets to "All".
          if (state.error != null && state.products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 48),
                    const SizedBox(height: 12),
                    Text(state.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<ProductsCubit>().reload(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3) Loaded successfully, but nothing matches (search or
          //    category with no results).
          if (state.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No products found'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _showAll,
                    child: const Text('Show all products'),
                  ),
                ],
              ),
            );
          }

          // 4) We have products -> search + categories + toolbar + grid.
          final products = state.visibleProducts;
          return Column(
            children: [
              // Search bar. Enter (onSubmitted) runs the server search;
              // the X clears it and shows everything again.
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 4.h),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted:
                      (value) => context.read<ProductsCubit>().search(value),
                  // Rebuild so the X appears/disappears as you type.
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search products…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon:
                        _searchController.text.isNotEmpty
                            ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: _showAll,
                            )
                            : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              // Categories row. Empty until loadCategories() finishes —
              // the grid works without it, so a missing row is not an
              // error state, just an empty row.
              if (state.categories.isNotEmpty)
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    itemCount: state.categories.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return CategoryChip(
                          label: 'All',
                          selected: state.categorySlug == null,
                          onTap: _showAll,
                        );
                      }
                      final category = state.categories[index - 1];
                      return CategoryChip(
                        label: category.name,
                        selected: state.categorySlug == category.slug,
                        onTap: () {
                          _searchController.clear();
                          context.read<ProductsCubit>().loadCategory(
                            category.slug,
                          );
                        },
                      );
                    },
                  ),
                ),
              // Toolbar: how many products, and the price filter.
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 4.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.query != null || state.categorySlug != null
                            ? '${products.length} results'
                            : '${products.length} of ${state.total} products',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    Text(
                      _sortLabel(state),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: () => _openFilterSheet(state),
                      icon: Icon(
                        state.hasPriceFilter
                            ? Icons.filter_alt
                            : Icons.filter_alt_outlined,
                      ),
                      label: const Text('Filter'),
                    ),
                  ],
                ),
              ),
              // Price filter emptied the loaded list: the products
              // exist, they just cost outside the range.
              if (state.isFilterEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No products in this price range'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed:
                              () =>
                                  context
                                      .read<ProductsCubit>()
                                      .clearPriceRange(),
                          child: const Text('Clear price filter'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Responsive columns from the available width:
                      // phone 2, wide phone / small tablet 3, tablet 4.
                      final width = constraints.maxWidth;
                      final columns =
                          width > 900
                              ? 4
                              : width > 600
                              ? 3
                              : 2;
                      return GridView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.all(12.w),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 12.h,
                          crossAxisSpacing: 12.w,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          return ProductCard(
                            product: products[index],
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => ProductDetailsScreen(
                                        product: products[index],
                                      ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              // Footer: shown only while the NEXT page is loading,
              // or if loading it failed (tap to try that page again).
              if (state.isLoadingMore)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                )
              else if (state.error != null)
                TextButton(
                  onPressed: () => context.read<ProductsCubit>().loadMore(),
                  child: const Text('Could not load more — tap to retry'),
                ),
            ],
          );
        },
      ),
    );
  }
}
