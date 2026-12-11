import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../wishlist/presentation/cubit/wishlist_cubit.dart';
import '../../../wishlist/presentation/cubit/wishlist_state.dart';
import '../../domain/entities/product.dart';

/// Product Details for Day 5–6.
///
/// The screen receives the whole [Product] from the grid — the object
/// the user just tapped. DummyJSON list items already contain every
/// field this screen shows (description, images, stock, rating…),
/// so there is NO fetch here, and therefore no loading / error state:
/// the data arrived with the navigation. (The repository does have
/// `getProductById` if a future version ever wants fresher data —
/// see EXPLAIN-day5.md for the trade-off.)
///
/// What is new today:
/// - a [Hero] on the first gallery image, tag `product-<id>` — the
///   same tag the grid card uses, so the image "flies" from the
///   card into this screen (and flies back on pop).
/// - a swipeable gallery ([PageView]) over `product.images`.
/// - a quantity selector kept in plain local state (`setState`) —
///   it belongs to this screen only, so it does not need a Cubit.
///
/// Day 8 update: the wishlist heart is REAL now — it calls
/// `WishlistCubit.toggle(product)` and its icon follows the Cubit
/// state (filled red when saved, outline when not). Because the
/// Cubit is persisted in Hive, the heart is still filled after
/// the app is killed and reopened. Add to Cart is real since
/// Day 7; the heart was the last placeholder on this screen.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final PageController _pageController = PageController();

  /// Which gallery image is showing (for the counter + dots).
  int _currentPage = 0;

  /// How many the user wants. Local state: only this screen cares,
  /// and it dies with the screen — exactly what setState is for.
  int _quantity = 1;

  Product get product => widget.product;

  /// Gallery images, with the thumbnail as a safety net: if a product
  /// ever arrives with an empty images list, the gallery still has
  /// one picture instead of crashing on `images[0]`.
  List<String> get _images =>
      product.images.isNotEmpty ? product.images : [product.thumbnail];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Add to Cart: hand the product + the chosen quantity to the
  /// app-level CartCubit, then confirm with a SnackBar. This screen
  /// does not keep a copy of the cart — the Cubit is the single
  /// source of truth, and the Cart tab reads from it.
  void _addToCart() {
    context.read<CartCubit>().add(product, quantity: _quantity);
    _showSnackBar('Added to cart');
  }

  // --- Stock -------------------------------------------------------
  // The entity has no "availability" text — only the raw `stock`
  // count (and the `isInStock` getter). The label is derived here:
  // 0 -> out, 1-9 -> low ("only X left"), 10+ -> in stock.

  String get _stockLabel {
    if (product.stock <= 0) return 'Out of stock';
    if (product.stock < 10) return 'Only ${product.stock} left in stock';
    return 'In stock';
  }

  Color get _stockColor {
    if (product.stock <= 0) return Colors.red;
    if (product.stock < 10) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          // Day 8: the heart is real. It rebuilds itself from
          // WishlistCubit state (BlocBuilder), so it is filled
          // red exactly when this product is saved — whether the
          // save happened here, or the product was already saved
          // before this screen opened. One tap toggles it, and
          // Hive persists the change (see wishlist_cubit.dart).
          BlocBuilder<WishlistCubit, WishlistState>(
            builder: (context, state) {
              final isFavorite = state.isFavorite(product.id);
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null,
                ),
                tooltip: isFavorite
                    ? 'Remove from wishlist'
                    : 'Add to wishlist',
                onPressed: () {
                  context.read<WishlistCubit>().toggle(product);
                  _showSnackBar(isFavorite
                      ? 'Removed from wishlist'
                      : 'Added to wishlist');
                },
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGallery(),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitleRow(),
                  SizedBox(height: 8.h),
                  _buildRatingRow(),
                  SizedBox(height: 12.h),
                  _buildPriceRow(),
                  SizedBox(height: 8.h),
                  _buildStockRow(),
                  SizedBox(height: 16.h),
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    product.description,
                    style: TextStyle(fontSize: 14.sp, height: 1.4),
                  ),
                  SizedBox(height: 20.h),
                  _buildQuantityRow(),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  /// Swipeable gallery. The FIRST page carries the Hero — its tag
  /// must match the card's tag exactly (`product-<id>`), or Flutter
  /// simply shows no flight (no crash, just no animation).
  Widget _buildGallery() {
    return Column(
      children: [
        SizedBox(
          height: 300.h,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: _images.length,
                onPageChanged: (index) =>
                    setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final image = CachedNetworkImage(
                    imageUrl: _images[index],
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    errorWidget: (context, url, error) => const Center(
                      child: Icon(Icons.broken_image_outlined, size: 48),
                    ),
                  );
                  // Only page 0 gets the Hero. Two Heroes with the
                  // same tag on one screen are an error, and page 0
                  // is the one showing when the screen opens.
                  if (index == 0) {
                    return Hero(
                      tag: 'product-${product.id}',
                      child: image,
                    );
                  }
                  return image;
                },
              ),
              // Page counter, e.g. "1 / 4" — so the user knows there
              // is more to swipe without having to guess.
              if (_images.length > 1)
                Positioned(
                  right: 12.w,
                  bottom: 12.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      '${_currentPage + 1} / ${_images.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Dots under the gallery: one per image, orange = current.
        if (_images.length > 1)
          Padding(
            padding: EdgeInsets.only(top: 10.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_images.length, (index) {
                final isCurrent = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  width: isCurrent ? 18.w : 7.w,
                  height: 7.h,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.primary
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildTitleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            product.title,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // Category as a small chip. `product.category` is the slug
        // ("home-decoration"), so dashes become spaces for display.
        Chip(
          label: Text(product.category.replaceAll('-', ' ')),
          labelStyle: TextStyle(fontSize: 12.sp),
          backgroundColor: AppColors.card,
          side: BorderSide(color: Colors.grey.shade300),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildRatingRow() {
    return Row(
      children: [
        Icon(Icons.star, color: Colors.amber, size: 18.sp),
        SizedBox(width: 4.w),
        Text(
          product.rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        // Brand is nullable in DummyJSON — when it is missing the
        // row simply shows the rating alone, no "null" text, no crash.
        if (product.brand != null) ...[
          SizedBox(width: 12.w),
          Text(
            product.brand!,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPriceRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '\$${product.discountedPrice.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        if (product.discountPercentage > 0) ...[
          SizedBox(width: 8.w),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 15.sp,
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          SizedBox(width: 8.w),
          // Discount badge, e.g. "-10%".
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '-${product.discountPercentage.toStringAsFixed(0)}%',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStockRow() {
    return Row(
      children: [
        Icon(
          product.isInStock
              ? Icons.check_circle_outline
              : Icons.cancel_outlined,
          color: _stockColor,
          size: 18.sp,
        ),
        SizedBox(width: 6.w),
        Text(
          _stockLabel,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: _stockColor,
          ),
        ),
      ],
    );
  }

  /// Quantity selector: [-] 1 [+]
  /// Minus stops at 1, plus stops at the available stock — the
  /// user can never pick a quantity the shop cannot sell.
  Widget _buildQuantityRow() {
    return Row(
      children: [
        Text(
          'Quantity',
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                // onPressed: null disables the button (greyed out).
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
              ),
              Text(
                '$_quantity',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: product.stock > 0 && _quantity < product.stock
                    ? () => setState(() => _quantity++)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Sticky bottom bar: total for the chosen quantity + Add to Cart.
  Widget _buildBottomBar() {
    final total = product.discountedPrice * _quantity;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade700,
                  ),
                ),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: ElevatedButton.icon(
                // Day 7: really adds (product, _quantity) to the
                // CartCubit. Out-of-stock products get a disabled
                // button instead.
                onPressed: product.isInStock ? _addToCart : null,
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(
                  product.isInStock ? 'Add to Cart' : 'Out of stock',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
