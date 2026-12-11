// TODO: Add the wishlist screen.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/screens/product_details_screen.dart';
import '../cubit/wishlist_cubit.dart';
import '../cubit/wishlist_state.dart';

/// The Wishlist tab (Day 8).
///
/// Same shape as the Cart tab (Day 7) on purpose: it owns nothing,
/// reads [WishlistCubit] with BlocBuilder, and sends taps back to
/// the same Cubit (`remove`). The only real difference is where the
/// data comes from — Hive, loaded once at startup — so this screen
/// also handles the brief loading state, which the cart never had.
///
/// Tapping a line opens that product's Details screen. The heart
/// there is live: un-favouriting from Details removes the line
/// from this tab the moment you come back, because both screens
/// read the same Cubit.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: BlocBuilder<WishlistCubit, WishlistState>(
        builder: (context, state) {
          // First launch only: Hive is being read back. Local, so
          // this is gone in a blink — but a spinner is still more
          // honest than flashing "empty" for one frame.
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.isEmpty) return _buildEmpty(context);
          return ListView.builder(
            padding: EdgeInsets.all(12.w),
            itemCount: state.items.length,
            itemBuilder: (context, index) =>
                _WishlistTile(product: state.items[index]),
          );
        },
      ),
    );
  }

  /// Empty state: a wishlist with nothing in it is a normal
  /// situation, not an error — friendly message, not a warning.
  /// (Same wording pattern as the cart's empty state, Day 7.)
  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 72.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Your wishlist is empty',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Tap the heart on any product\n'
              'to save it here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One saved product: thumbnail, title, price, and a bin button.
///
/// No quantity controls here — a wishlist holds one of each
/// product, by definition. (Quantity lives on the cart, Day 7.)
class _WishlistTile extends StatelessWidget {
  const _WishlistTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WishlistCubit>();
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(product: product),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(10.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: CachedNetworkImage(
                  imageUrl: product.thumbnail,
                  width: 72.w,
                  height: 72.w,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => SizedBox(
                    width: 72.w,
                    height: 72.w,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => SizedBox(
                    width: 72.w,
                    height: 72.w,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.star,
                            color: Colors.amber, size: 16.sp),
                        SizedBox(width: 4.w),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Bin: removes this product from the wishlist.
              // (The heart on Details does the same thing — both
              // call the same Cubit, so they can never disagree.)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Colors.grey.shade600,
                tooltip: 'Remove from wishlist',
                onPressed: () => cubit.remove(product.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
