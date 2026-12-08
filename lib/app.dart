import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';
import 'package:ownwallet/core/theme/app_theme.dart';
import 'package:ownwallet/core/widgets/own_bottom_nav_bar.dart';
import 'package:ownwallet/features/analytics/presentation/pages/analytics_page.dart';
import 'package:ownwallet/features/settings/presentation/pages/settings_page.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/subscriptions/presentation/pages/subscriptions_page.dart';
import 'package:ownwallet/features/subscriptions/presentation/widgets/add_edit_subscription_sheet.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';
import 'package:ownwallet/features/transactions/presentation/pages/transactions_page.dart';
import 'package:ownwallet/features/transactions/presentation/widgets/add_transaction_sheet.dart';

/// Root widget of the OwnWallet application.
class OwnWalletApp extends StatelessWidget {
  const OwnWalletApp({super.key, this.storageService});

  final LocalStorageService? storageService;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SettingsCubit>(
          create: (_) => SettingsCubit(storageService: storageService),
        ),
        BlocProvider<FinanceCubit>(
          create: (context) => FinanceCubit(
            settingsCubit: context.read<SettingsCubit>(),
            storageService: storageService,
          ),
        ),
        BlocProvider<SubscriptionCubit>(
          create: (context) => SubscriptionCubit(
            financeCubit: context.read<FinanceCubit>(),
            settingsCubit: context.read<SettingsCubit>(),
            storageService: storageService,
          ),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (prev, curr) => prev.themeMode != curr.themeMode,
        builder: (context, settings) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            home: const _OwnWalletShell(),
          );
        },
      ),
    );
  }
}

class _OwnWalletShell extends StatefulWidget {
  const _OwnWalletShell();

  @override
  State<_OwnWalletShell> createState() => _OwnWalletShellState();
}

class _OwnWalletShellState extends State<_OwnWalletShell> {
  int _selectedIndex = 0;

  static const List<String> _titles = <String>[
    AppConstants.appName,
    'Subscriptions',
    'Analytics',
    'Settings',
  ];

  List<Widget> _buildPages(BuildContext context) => <Widget>[
    TransactionsPage(
      onQuickAddExpense: () =>
          _openAddTransactionSheet(context, initialIsExpense: true),
      onQuickAddIncome: () =>
          _openAddTransactionSheet(context, initialIsExpense: false),
      onOpenSubscriptions: () => setState(() => _selectedIndex = 1),
    ),
    const SubscriptionsPage(),
    const AnalyticsPage(),
    const SettingsPage(),
  ];

  void _openAddTransactionSheet(
    BuildContext context, {
    bool initialIsExpense = true,
  }) {
    final primaryCurrency = context.read<SettingsCubit>().state.primaryCurrency;
    final financeCubit = context.read<FinanceCubit>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddTransactionSheet(
        initialCurrency: primaryCurrency,
        initialIsExpense: initialIsExpense,
        onSubmit: (tx) => financeCubit.addTransaction(tx),
      ),
    );
  }

  void _openAddSubscriptionSheet(BuildContext context) {
    final primaryCurrency = context.read<SettingsCubit>().state.primaryCurrency;
    final subscriptionCubit = context.read<SubscriptionCubit>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddEditSubscriptionSheet(
        initialCurrency: primaryCurrency,
        onSubmit: (sub) => subscriptionCubit.addSubscription(sub),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      appBar: _selectedIndex == 0
          ? null
          : AppBar(
              title: Text(_titles[_selectedIndex]),
              actions: <Widget>[
                IconButton(
                  tooltip: isDark
                      ? 'Switch to light mode'
                      : 'Switch to dark mode',
                  onPressed: () => context
                      .read<SettingsCubit>()
                      .toggleBrightness(brightness),
                  icon: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final offsetAnimation = Tween<Offset>(
              begin: const Offset(0, 0.025),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: offsetAnimation, child: child),
            );
          },
          child: KeyedSubtree(
            key: ValueKey<int>(_selectedIndex),
            child: _buildPages(context)[_selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: OwnBottomNavBar(
        selectedIndex: _selectedIndex,
        centerActionTooltip: _selectedIndex == 1
            ? 'Add subscription'
            : 'Add transaction',
        onCenterActionTap: () {
          if (_selectedIndex == 1) {
            _openAddSubscriptionSheet(context);
          } else {
            _openAddTransactionSheet(context);
          }
        },
        onDestinationSelected: (index) {
          if (index == _selectedIndex) return;
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}
