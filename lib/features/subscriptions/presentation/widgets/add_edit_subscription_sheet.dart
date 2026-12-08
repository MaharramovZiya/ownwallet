import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/constants/category_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';
import 'package:ownwallet/core/utils/color_utils.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/data/subscription_templates.dart';

/// Modal bottom sheet to add or edit a subscription, featuring 1-tap preset
/// templates (Netflix, Spotify, iCloud, YouTube Premium, ChatGPT, Gym).
class AddEditSubscriptionSheet extends StatefulWidget {
  const AddEditSubscriptionSheet({
    required this.initialCurrency,
    required this.onSubmit,
    this.existingSubscription,
    super.key,
  });

  final AppCurrency initialCurrency;
  final SubscriptionModel? existingSubscription;
  final ValueChanged<SubscriptionModel> onSubmit;

  @override
  State<AddEditSubscriptionSheet> createState() =>
      _AddEditSubscriptionSheetState();
}

class _AddEditSubscriptionSheetState extends State<AddEditSubscriptionSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;

  late AppCurrency _currency;
  late BillingCycle _billingCycle;
  late DateTime _nextBillingDate;
  late TransactionCategory _category;
  late String _colorHex;
  late int _reminderDaysBefore;
  late bool _isActive;

  bool get _isEditing => widget.existingSubscription != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSubscription;
    _nameController = TextEditingController(text: existing?.serviceName ?? '');
    _amountController = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(2) : '',
    );
    _currency = existing?.currency ?? widget.initialCurrency;
    _billingCycle = existing?.billingCycle ?? BillingCycle.monthly;
    _nextBillingDate =
        existing?.nextBillingDate ??
        DateTime.now().add(const Duration(days: 30));
    _category = existing?.category ?? TransactionCategory.subscription;
    _colorHex = existing?.colorHex ?? SubscriptionTemplates.colorSwatches.first;
    _reminderDaysBefore = existing?.reminderDaysBefore ?? 3;
    _isActive = existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _applyTemplate(SubscriptionTemplate template) {
    setState(() {
      _nameController.text = template.serviceName;
      _amountController.text = template.defaultAmount.toStringAsFixed(2);
      _billingCycle = template.billingCycle;
      _category = template.category;
      _colorHex = template.colorHex;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextBillingDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _nextBillingDate = picked);
    }
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = double.parse(_amountController.text.replaceAll(',', '.'));
    final now = DateTime.now();

    final model = SubscriptionModel(
      id:
          widget.existingSubscription?.id ??
          'sub_${now.microsecondsSinceEpoch}',
      serviceName: _nameController.text.trim(),
      amount: amount,
      currency: _currency,
      billingCycle: _billingCycle,
      nextBillingDate: _nextBillingDate,
      category: _category,
      colorHex: _colorHex,
      isActive: _isActive,
      reminderDaysBefore: _reminderDaysBefore,
    );

    widget.onSubmit(model);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final brightness = theme.brightness;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _isEditing ? 'Edit Subscription' : 'New Subscription',
                style: theme.textTheme.headlineMedium,
              ),
              if (!_isEditing) ...<Widget>[
                const SizedBox(height: 12),
                Text('Quick Templates', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: SubscriptionTemplates.popular.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final tpl = SubscriptionTemplates.popular[index];
                      final color = ColorUtils.fromHex(tpl.colorHex);
                      final selected =
                          _nameController.text.trim().toLowerCase() ==
                          tpl.serviceName.toLowerCase();

                      return GestureDetector(
                        onTap: () => _applyTemplate(tpl),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? color
                                : color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                tpl.icon,
                                size: 15,
                                color: selected ? Colors.white : color,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                tpl.serviceName,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: selected ? Colors.white : color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Service Name',
                  hintText: 'e.g. Netflix, Spotify, iCloud',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a service name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      style: theme.textTheme.titleLarge,
                      decoration: InputDecoration(
                        labelText: 'Price',
                        prefixText: '${_currency.symbol} ',
                        hintText: '0.00',
                      ),
                      validator: (value) {
                        final parsed = double.tryParse(
                          (value ?? '').replaceAll(',', '.'),
                        );
                        if (parsed == null || parsed <= 0) {
                          return 'Enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButtonHideUnderline(
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          AppConstants.inputRadius,
                        ),
                        border: Border.all(color: ownTheme.surfaceBorderColor),
                      ),
                      child: DropdownButton<AppCurrency>(
                        value: _currency,
                        borderRadius: BorderRadius.circular(16),
                        items: AppCurrency.values
                            .map(
                              (c) => DropdownMenuItem<AppCurrency>(
                                value: c,
                                child: Text(
                                  c.code,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) setState(() => _currency = value);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Billing Cycle Segmented Toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: BillingCycle.values
                      .map((cycle) {
                        final selected = _billingCycle == cycle;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _billingCycle = cycle),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? theme.colorScheme.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                cycle.label,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: selected
                                      ? Colors.white
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
              ),
              const SizedBox(height: 14),
              // Next Billing Date + Reminder Days Row
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(
                        AppConstants.inputRadius,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(
                            AppConstants.inputRadius,
                          ),
                          border: Border.all(
                            color: ownTheme.surfaceBorderColor,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppDateUtils.formatShortDate(_nextBillingDate),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  DropdownButtonHideUnderline(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          AppConstants.inputRadius,
                        ),
                        border: Border.all(color: ownTheme.surfaceBorderColor),
                      ),
                      child: DropdownButton<int>(
                        value: _reminderDaysBefore,
                        borderRadius: BorderRadius.circular(14),
                        items: const <int>[1, 3, 5, 7]
                            .map(
                              (days) => DropdownMenuItem<int>(
                                value: days,
                                child: Text(
                                  '${days}d alert',
                                  style: theme.textTheme.labelMedium,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _reminderDaysBefore = value);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Accent Color', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: SubscriptionTemplates.colorSwatches
                    .map((hex) {
                      final swatch = ColorUtils.fromHex(hex);
                      final selected =
                          _colorHex.toUpperCase() == hex.toUpperCase();
                      return GestureDetector(
                        onTap: () => setState(() => _colorHex = hex),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(
                                    color: theme.colorScheme.onSurface,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                          child: selected
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
              const SizedBox(height: 14),
              Text('Category', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppCategories.all
                    .map((meta) {
                      final selected = _category == meta.category;
                      return GestureDetector(
                        onTap: () => setState(() => _category = meta.category),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? meta.accent.foreground(brightness)
                                : meta.accent.background(brightness),
                            borderRadius: BorderRadius.circular(
                              AppConstants.chipRadius,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                meta.icon,
                                size: 14,
                                color: selected
                                    ? Colors.white
                                    : meta.accent.foreground(brightness),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                meta.label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: selected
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
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _handleSave,
                child: Text(
                  _isEditing ? 'Update Subscription' : 'Add Subscription',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
