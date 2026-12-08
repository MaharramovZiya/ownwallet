import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';

/// Reusable bordered currency dropdown shared across finance forms.
class CurrencyDropdown extends StatelessWidget {
  const CurrencyDropdown({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final AppCurrency value;
  final ValueChanged<AppCurrency> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;

    return DropdownButtonHideUnderline(
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          border: Border.all(color: ownTheme.surfaceBorderColor),
        ),
        child: DropdownButton<AppCurrency>(
          value: value,
          borderRadius: BorderRadius.circular(16),
          items: AppCurrency.values
              .map(
                (c) => DropdownMenuItem<AppCurrency>(
                  value: c,
                  child: Text(c.code, style: theme.textTheme.titleMedium),
                ),
              )
              .toList(growable: false),
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}
