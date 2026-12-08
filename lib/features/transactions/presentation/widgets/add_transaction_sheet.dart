import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/constants/category_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';

/// Smooth modal bottom sheet for quickly adding an expense or income.
class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({
    required this.initialCurrency,
    required this.onSubmit,
    super.key,
  });

  final AppCurrency initialCurrency;
  final ValueChanged<TransactionModel> onSubmit;

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isExpense = true;
  late AppCurrency _currency;
  TransactionCategory _category = TransactionCategory.food;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _currency = widget.initialCurrency;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = double.parse(_amountController.text.replaceAll(',', '.'));
    final notes = _notesController.text.trim();
    final now = DateTime.now();

    final tx = TransactionModel(
      id: 'tx_${now.microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      amount: amount,
      currency: _currency,
      category: _category,
      date: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        now.hour,
        now.minute,
        now.second,
      ),
      isExpense: _isExpense,
      notes: notes.isEmpty ? null : notes,
    );

    widget.onSubmit(tx);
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
              Text('New Transaction', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 16),
              // Expense / Income Segmented Toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _TypeTab(
                        label: 'Expense',
                        selected: _isExpense,
                        activeColor: ownTheme.expenseColor,
                        onTap: () => setState(() => _isExpense = true),
                      ),
                    ),
                    Expanded(
                      child: _TypeTab(
                        label: 'Income',
                        selected: !_isExpense,
                        activeColor: ownTheme.incomeColor,
                        onTap: () => setState(() => _isExpense = false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Amount + Currency Row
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
                      style: theme.textTheme.headlineSmall,
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        prefixText: '${_currency.symbol} ',
                        hintText: '0.00',
                      ),
                      validator: (value) {
                        final parsed = double.tryParse(
                          (value ?? '').replaceAll(',', '.'),
                        );
                        if (parsed == null || parsed <= 0) {
                          return 'Enter a valid amount';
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Coffee, Grocery, Salary',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Category', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppCategories.all
                    .map((meta) {
                      final isSelected = _category == meta.category;
                      return GestureDetector(
                        onTap: () => setState(() => _category = meta.category),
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
                            borderRadius: BorderRadius.circular(
                              AppConstants.chipRadius,
                            ),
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
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _notesController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        hintText: 'Add a quick note',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(
                      AppConstants.inputRadius,
                    ),
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          AppConstants.inputRadius,
                        ),
                        border: Border.all(color: ownTheme.surfaceBorderColor),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppDateUtils.formatDayMonth(_selectedDate),
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _handleSave,
                child: Text(_isExpense ? 'Add Expense' : 'Add Income'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  const _TypeTab({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: selected ? Colors.white : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
