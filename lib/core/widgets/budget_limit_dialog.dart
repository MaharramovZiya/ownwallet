import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ownwallet/core/models/finance_enums.dart';

/// Reusable dialog for setting or editing the monthly budget limit.
abstract final class BudgetLimitDialog {
  static Future<double?> show(
    BuildContext context, {
    required double currentLimit,
    required AppCurrency currency,
  }) async {
    final controller = TextEditingController(
      text: currentLimit > 0 ? currentLimit.toStringAsFixed(0) : '',
    );

    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Monthly Budget Limit'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              prefixText: '${currency.symbol} ',
              hintText: 'e.g. 1500',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final parsed =
                    double.tryParse(controller.text.replaceAll(',', '.')) ??
                    0.0;
                Navigator.of(dialogContext).pop(parsed);
              },
              style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return result;
  }
}
