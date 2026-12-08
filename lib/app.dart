import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';
import 'package:ownwallet/core/theme/app_theme.dart';
import 'package:ownwallet/core/theme/theme_cubit.dart';
import 'package:ownwallet/features/analytics/presentation/pages/analytics_page.dart';
import 'package:ownwallet/features/subscriptions/presentation/pages/subscriptions_page.dart';
import 'package:ownwallet/features/transactions/presentation/pages/transactions_page.dart';

/// Root widget of the OwnWallet application.
class OwnWalletApp extends StatelessWidget {
  const OwnWalletApp({super.key, this.storageService});

  final LocalStorageService? storageService;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>(
      create: (_) => ThemeCubit(settingsBox: storageService?.settingsBox),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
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
  ];

  static const List<Widget> _pages = <Widget>[
    TransactionsPage(),
    SubscriptionsPage(),
    AnalyticsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: <Widget>[
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: () =>
                context.read<ThemeCubit>().toggleBrightness(brightness),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Icon(Icons.autorenew_outlined),
            selectedIcon: Icon(Icons.autorenew_rounded),
            label: 'Subscriptions',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }
}
