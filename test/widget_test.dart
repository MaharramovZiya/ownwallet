import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ownwallet/app.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/widgets/own_bottom_nav_bar.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('OwnWalletApp renders dashboard and switches all 4 tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const OwnWalletApp());
    await tester.pumpAndSettle();

    expect(find.text('OwnWallet'), findsOneWidget);
    expect(find.text('Upcoming Renewals'), findsOneWidget);
    expect(find.text('Recent Transactions'), findsOneWidget);

    final navBar = find.byType(OwnBottomNavBar);

    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Subscriptions')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Monthly Recurring'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Analytics')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Spending Insights & Reports'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Primary Currency'), findsOneWidget);
  });

  testWidgets('Currency switcher pill and FAB add-transaction sheet work', (
    tester,
  ) async {
    await tester.pumpWidget(const OwnWalletApp());
    await tester.pumpAndSettle();

    // Switch currency pill from USD to AZN.
    await tester.tap(find.text('AZN'));
    await tester.pumpAndSettle();
    expect(find.textContaining('₼'), findsWidgets);

    // Open Add Transaction bottom sheet via FAB and add an expense.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New Transaction'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '12.50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Morning Coffee',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Add Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Morning Coffee'), findsOneWidget);
    expect(find.text('-₼12.50'), findsWidgets);
  });

  test('CurrencyFormatter formats standard, signed, and compact values', () {
    expect(CurrencyFormatter.format(1250.5), '\$1,250.50');
    expect(
      CurrencyFormatter.formatSigned(42.5, isIncome: true, currencyCode: 'EUR'),
      '+€42.50',
    );
    expect(
      CurrencyFormatter.formatSigned(
        19.99,
        isIncome: false,
        currencyCode: 'AZN',
      ),
      '-₼19.99',
    );
    expect(CurrencyFormatter.formatCompact(14500), '\$14.5K');
  });
}
