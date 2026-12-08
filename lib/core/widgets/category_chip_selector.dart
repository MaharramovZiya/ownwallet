import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/constants/category_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';

/// Reusable pastel category chip picker shared across transaction and
/// subscription forms.
class CategoryChipSelector extends StatelessWidget {
  const CategoryChipSelector({
    required this.selectedCategory,
    required this.onSelected,
    super.key,
  });

  final TransactionCategory selectedCategory;
  final ValueChanged<TransactionCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppCategories.all
          .map((meta) {
            final isSelected = selectedCategory == meta.category;
            return GestureDetector(
              onTap: () => onSelected(meta.category),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? meta.accent.foreground(brightness)
                      : meta.accent.background(brightness),
                  borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      meta.icon,
                      size: 15,
                      color: isSelected
                          ? Colors.white
                          : meta.accent.foreground(brightness),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      meta.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? Colors.white
                            : meta.accent.foreground(brightness),
                      ),
                    ),
                  ],
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}
