// TODO: Add the category chip widget.
import 'package:flutter/material.dart';

import '../../../../core/constants.dart';

/// One category in the horizontal chips row on the Home screen.
///
/// It knows nothing about the Cubit or DummyJSON — it just draws a
/// label as selected or not, and reports the tap. The Home screen
/// decides what "selected" means (state.categorySlug) and what a tap
/// does (cubit.loadCategory / loadFirstPage for "All").
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        // Orange when selected, white with a grey outline otherwise.
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.card,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.text,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
