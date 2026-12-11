import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants.dart';
import '../../../products/presentation/screens/product_details_screen.dart';
import '../../domain/entities/cart_item.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import 'checkout_summary_screen.dart';

/// The Cart tab (Day 7).
///
/// This screen owns nothing: it reads the cart from [CartCubit]
/// with BlocBuilder and sends taps back to the same Cubit
/// (increment / decrement / remove). Because the Cubit lives above
/// the whole app (main.dart), the cart the user built on the
/// Product Details screen is simply *here* — no passing data
/// through navigation, no globals.
///
/// "Proceed to Checkout" now navigates to the Checkout Summary
/// page (Day 9), which reads the same subtotal this screen shows.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.onContinueShopping});
final VoidCallback onContinueShopping;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.isEmpty) return _buildEmpty(context);
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(12.w),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) =>
                      _CartItemTile(item: state.items[index]),
                ),
              ),
              _buildSummary(context, state),
            ],
          );
        },
      ),
    );
  }

  /// Empty state: a cart with nothing in it is a normal situation,
  /// not an error — so it gets a friendly message, not a warning.
  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 72.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Browse the Home tab and tap Add to Cart\n'
              'on anything you like.',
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

  /// Bottom summary: subtotal + the checkout button.
  ///
  /// Only the subtotal lives here. Delivery and the grand total
  /// belong to Day 9's Checkout Summary — this screen answers
  /// "what have I picked and what do the products cost?", the
  /// checkout page answers "what do I pay in the end?".
  /// (Day 9 edit: the button now really navigates to the
  /// Checkout Summary page, which reads the same CartCubit.)
  Widget _buildSummary(BuildContext context, CartState state) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Subtotal (${state.totalItems} '
                  '${state.totalItems == 1 ? 'item' : 'items'})',
                  style: TextStyle(fontSize: 14.sp),
                ),
                const Spacer(),
                Text(
                  '\$${state.subtotal.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                // Day 9: navigate to the Checkout Summary page,
                // which reads the same CartCubit totals shown above.
                // No data is passed — the page reads the Cubit itself.
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutSummaryScreen(
  onContinueShopping: onContinueShopping,
),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: Text(
                  'Proceed to Checkout',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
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

/// One cart line: thumbnail, title, price, quantity controls,
/// line total, and a bin button.
///
/// Tapping the line (anywhere except the buttons) opens the
/// product's details screen — the same screen Home navigates to,
/// because the line already holds the whole [Product] object.
class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final cubit = context.read<CartCubit>();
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
                      '\$${product.discountedPrice.toStringAsFixed(2)} each',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        // Quantity controls: the same [-] n [+]
                        // control the Details screen uses — but
                        // here they call the Cubit, because this
                        // quantity is shared app state, not local.
                        Container(
                          decoration: BoxDecoration(
                            border:
                                Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 18),
                                visualDensity: VisualDensity.compact,
                                // At quantity 1 this REMOVES the line
                                // (see CartCubit.decrement).
                                onPressed: () =>
                                    cubit.decrement(product.id),
                              ),
                              Text(
                                '${item.quantity}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 18),
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    cubit.increment(product.id),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '\$${item.lineTotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Bin: removes the whole line at once, whatever the
              // quantity. (Decrementing to zero does the same thing
              // slowly; this is the fast way.)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Colors.grey.shade600,
                tooltip: 'Remove from cart',
                onPressed: () => cubit.remove(product.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
