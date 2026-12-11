// TODO: Add the checkout summary screen.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants.dart';
import '../../domain/entities/cart_item.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

/// The Checkout Summary page (Day 9).
///
/// This screen owns nothing and adds NO new Cubit: it reads the
/// same [CartCubit] the Cart tab reads, with BlocBuilder, and
/// derives every number on screen from that one state (see
/// EXPLAIN-day9.md §2). That is the whole point of Day 7's
/// decision to put the Cubit above every screen — a third screen
/// can now read the cart without any new wiring.
///
/// What it shows, in order:
///   1. The items, read-only (editing quantity belongs to the
///      Cart tab — one place to change a quantity, not two).
///   2. The totals breakdown: subtotal, total discount, delivery
///      fee, grand total.
///   3. A "Place Order" button for a FAKE checkout: a success
///      dialog, then [CartCubit.clear] — no payment, no server,
///      no order is really placed.
///
/// Delivery rule (one place, named constants below): delivery is
/// FREE when the subtotal reaches \$50, otherwise \$4.99.
class CheckoutSummaryScreen extends StatelessWidget {
  const CheckoutSummaryScreen({super.key, required this.onContinueShopping});
  final VoidCallback onContinueShopping;

  /// Subtotal at or above this: delivery is free.
  static const double freeDeliveryThreshold = 50.0;

  /// Delivery fee when the subtotal is below the threshold.
  static const double deliveryFeeAmount = 4.99;

  /// Round a money value to cents. Unit prices are already rounded
  /// (see Product.discountedPrice — Hesham's Day 7 catch), but sums
  /// of doubles can still land a hair under a round number:
  /// $39.73 + $7.31 + $2.13 + $0.45 + $0.01 + $0.35 + $0.02 is
  /// exactly $50.00 in cents, yet 49.99999999999999 as a double —
  /// which would wrongly charge delivery at the $50 threshold.
  /// Rounding before comparing/displaying keeps money honest.
  double _roundCents(double value) => double.parse(value.toStringAsFixed(2));

  /// How much the customer saved in total: for every line, the
  /// undiscounted price minus the discounted price, times the
  /// quantity. Example: a \$100 product at 20% off, × 2, saves
  /// (\$100 − \$80) × 2 = \$40.
  double _totalDiscount(CartState state) {
    return _roundCents(
      state.items.fold(
        0.0,
        (sum, item) =>
            sum +
            (item.product.price - item.product.discountedPrice) * item.quantity,
      ),
    );
  }

  /// Delivery for this cart: free at/above the threshold, flat fee
  /// below it. The empty cart never reaches this screen, so a
  /// \$0 subtotal paying delivery is not a case we have to handle.
  /// The subtotal is rounded to cents first (see _roundCents) so a
  /// cart worth exactly \$50.00 always gets free delivery.
  double _deliveryFee(CartState state) {
    return _roundCents(state.subtotal) >= freeDeliveryThreshold
        ? 0.0
        : deliveryFeeAmount;
  }

  /// What the customer actually pays: products (after discount)
  /// + delivery. The discount is already inside [CartState.subtotal]
  /// (it sums discounted prices), so it is NOT subtracted again
  /// here — it is shown as information only.
  double _grandTotal(CartState state) =>
      _roundCents(state.subtotal + _deliveryFee(state));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout Summary')),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.isEmpty) return _buildEmpty(context);
          final discount = _totalDiscount(state);
          final delivery = _deliveryFee(state);
          final total = _grandTotal(state);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(12.w),
                  children: [
                    ...state.items.map((item) => _CheckoutItemTile(item: item)),
                    SizedBox(height: 8.h),
                    _buildTotals(state, discount, delivery, total),
                    SizedBox(height: 12.h),
                    _buildDemoNote(),
                  ],
                ),
              ),
              _buildPlaceOrderBar(context, total),
            ],
          );
        },
      ),
    );
  }

  /// Shown only if the cart emptied while this page was open
  /// (e.g. the order was just placed and the user came back).
  /// An empty checkout is a normal state, not an error.
  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 72.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Nothing to check out',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Text(
              'Your cart is empty — add something first,\n'
              'then come back here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade700),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: const Text('Back to Cart'),
            ),
          ],
        ),
      ),
    );
  }

  /// The totals card: every number the customer pays, with the
  /// discount shown as information (it is already inside the
  /// subtotal — see [_grandTotal]).
  Widget _buildTotals(
    CartState state,
    double discount,
    double delivery,
    double total,
  ) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            _totalRow(
              'Subtotal (${state.totalItems} '
              '${state.totalItems == 1 ? 'item' : 'items'})',
              state.subtotal,
            ),
            SizedBox(height: 8.h),
            _totalRow(
              'Total discount',
              discount,
              valueColor: Colors.green.shade700,
              isNegative: true,
            ),
            SizedBox(height: 8.h),
            _totalRow(
              'Delivery fee',
              delivery,
              valueText: delivery == 0 ? 'FREE' : null,
              valueColor: delivery == 0 ? Colors.green.shade700 : null,
            ),
            if (delivery > 0) ...[
              SizedBox(height: 4.h),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Free delivery on orders of '
                  '\$${freeDeliveryThreshold.toStringAsFixed(0)} or more',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
            Divider(height: 24.h),
            Row(
              children: [
                Text(
                  'Grand total',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// One row of the totals card. [valueText] overrides the
  /// formatted amount (used for "FREE"); [isNegative] prefixes
  /// the amount with "−" (the discount is money saved, shown as
  /// a negative number, but it is never subtracted twice).
  Widget _totalRow(
    String label,
    double value, {
    String? valueText,
    Color? valueColor,
    bool isNegative = false,
  }) {
    return Row(
      children: [
        Text(label, style: TextStyle(fontSize: 14.sp)),
        const Spacer(),
        Text(
          valueText ?? '${isNegative ? '−' : ''}\$${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  /// Honest label: this is a demo. No card is charged, no order
  /// leaves the phone. Real checkout (payment, address, order
  /// history) is a stretch feature, after v1.
  Widget _buildDemoNote() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 16.sp, color: Colors.grey.shade600),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            'Demo checkout — no payment is taken and no order is '
            'really placed.',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
          ),
        ),
      ],
    );
  }

  /// Bottom bar: grand total + the Place Order button.
  Widget _buildPlaceOrderBar(BuildContext context, double total) {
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
                Text('Total to pay', style: TextStyle(fontSize: 14.sp)),
                const Spacer(),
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
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _placeOrder(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: Text(
                  'Place Order',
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

  /// Fake checkout, in the right order:
  ///   1. Show the success dialog (with a fake order number).
  ///   2. ONLY if the user taps "Continue shopping" (the dialog
  ///      returns true) — clear the cart, then pop this page.
  ///      Clearing before the dialog would empty the cart while
  ///      the success screen is still showing the order; clearing
  ///      after a dismiss (back button / tap outside) would throw
  ///      away a cart the user never confirmed. The dialog's
  ///      return value is what decides.
  Future<void> _placeOrder(BuildContext context) async {
    final orderNumber = 'SE-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => PopScope(
            canPop: false, // block back button / tap outside
            child: AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 64.sp,
                    color: Colors.green.shade600,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Order placed!',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Order #$orderNumber\nThank you for shopping with us.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Continue shopping'),
                ),
              ],
            ),
          ),
    );
    // The dialog may have been dismissed without confirming, and
    // this screen may have been popped meanwhile — check both.
    if (confirmed == true && context.mounted) {
      context.read<CartCubit>().clear();
      onContinueShopping(); // switch to Home tab
      Navigator.pop(context);
    }
  }
}

/// One checkout line: thumbnail, title, quantity × unit price,
/// line total. Read-only on purpose — to change a quantity, go
/// back to the Cart tab. Two screens editing the same quantity
/// would be two places to keep in sync.
class _CheckoutItemTile extends StatelessWidget {
  const _CheckoutItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Padding(
        padding: EdgeInsets.all(10.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: product.thumbnail,
                width: 64.w,
                height: 64.w,
                fit: BoxFit.cover,
                placeholder:
                    (context, url) => SizedBox(
                      width: 64.w,
                      height: 64.w,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                errorWidget:
                    (context, url, error) => SizedBox(
                      width: 64.w,
                      height: 64.w,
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
                    '${item.quantity} × '
                    '\$${product.discountedPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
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
      ),
    );
  }
}
