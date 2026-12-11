import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants.dart';
import '../cubit/products_cubit.dart';

/// Price-range filter as a bottom sheet.
///
/// The filter is CLIENT-SIDE: DummyJSON has no price-filter endpoint,
/// so the sheet never fetches anything — it just tells the Cubit the
/// range, and the grid re-reads `state.visibleProducts` (see
/// ProductsState). That is why the slider's max is a fixed number
/// instead of coming from the server.
///
/// [kMaxPrice] covers the catalogue's priciest items (laptops around
/// \$2,000). Check it yourself: sort Price high → low and look at the
/// first card — if any product costs more than this, raise it here.
class PriceFilterSheet extends StatefulWidget {
  const PriceFilterSheet({
    super.key,
    required this.minPrice,
    required this.maxPrice,
  });

  /// The filter currently active in the Cubit, if any.
  final double? minPrice;
  final double? maxPrice;

  static const double kMaxPrice = 2500;

  @override
  State<PriceFilterSheet> createState() => _PriceFilterSheetState();
}

class _PriceFilterSheetState extends State<PriceFilterSheet> {
  late RangeValues _range;

  @override
  void initState() {
    super.initState();
    // Start from the active filter, or the full range when there is none.
    _range = RangeValues(
      widget.minPrice ?? 0,
      widget.maxPrice ?? PriceFilterSheet.kMaxPrice,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Price range',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${_range.start.toInt()} — \$${_range.end.toInt()}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          RangeSlider(
            values: _range,
            min: 0,
            max: PriceFilterSheet.kMaxPrice,
            divisions: 50,
            activeColor: AppColors.primary,
            labels: RangeLabels(
              '\$${_range.start.toInt()}',
              '\$${_range.end.toInt()}',
            ),
            onChanged: (values) => setState(() => _range = values),
          ),
          const Text(
            'Applies to the products already loaded — scroll to load more '
            'and they get filtered too.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  context.read<ProductsCubit>().clearPriceRange();
                  Navigator.pop(context);
                },
                child: const Text('Clear'),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  final cubit = context.read<ProductsCubit>();
                  // Full range = no filter at all, so clear it instead of
                  // storing 0–2500 (which would hide anything pricier).
                  if (_range.start == 0 &&
                      _range.end == PriceFilterSheet.kMaxPrice) {
                    cubit.clearPriceRange();
                  } else {
                    cubit.applyPriceRange(
                      min: _range.start,
                      max: _range.end,
                    );
                  }
                  Navigator.pop(context);
                },
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
