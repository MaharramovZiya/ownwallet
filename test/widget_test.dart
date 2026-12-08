import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ownwallet/app.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/widgets/own_bottom_nav_bar.dart';
import 'package:ownwallet/features/subscriptions/presentation/widgets/add_edit_subscription_sheet.dart';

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
    expect(find.text('Total Monthly Recurring Spend'), findsOneWidget);
    expect(find.text('Yearly Projection'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Analytics')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Spending by Category'), findsOneWidget);
    expect(find.text('Weekly Spending'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Export Report'), 200);
    expect(find.text('Export Report'), findsOneWidget);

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

  testWidgets('No RenderFlex overflow on narrow 320px screen across all tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const OwnWalletApp());
    await tester.pumpAndSettle();

    // Open Add Transaction sheet on 320px screen and add a large expense.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '12450.99',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Very Long Transaction Description For Overflow Verification',
    );
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Add Expense'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add Expense'));
    await tester.pumpAndSettle();

    // Verify Subscriptions tab with a template subscription on 320px width.
    final navBar = find.byType(OwnBottomNavBar);
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Subscriptions')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    final submitBtn = find.descendant(
      of: find.byType(AddEditSubscriptionSheet),
      matching: find.widgetWithText(FilledButton, 'Add Subscription'),
    );
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('\$15.49'), findsWidgets);
    expect(find.text('\$185.88'), findsOneWidget);

    // Pause subscription via toggle switch.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);

    // Verify Settings tab renders cleanly on 320px width and loads sample data.
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Exchange Rates (1 USD)'), findsOneWidget);

    final loadDemoBtn = find.text('Load Sample Data');
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(loadDemoBtn);
    await tester.pumpAndSettle();

    // Verify Analytics tab renders Donut & Bar charts cleanly on 320px width.
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Analytics')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Spending by Category'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Dark mode and 1-tap Pay Now sync work end-to-end', (
    tester,
  ) async {
    await tester.pumpWidget(const OwnWalletApp());
    await tester.pumpAndSettle();

    final navBar = find.byType(OwnBottomNavBar);

    // Go to Settings, switch to Dark theme, and load sample data.
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load Sample Data'));
    await tester.pumpAndSettle();

    // Return to Home and tap 'Pay Now' on the first upcoming renewal.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();

    final payNowFinder = find.text('Pay Now');
    expect(payNowFinder, findsWidgets);

    await tester.ensureVisible(payNowFinder.first);
    await tester.pumpAndSettle();
    await tester.tap(payNowFinder.first);
    await tester.pumpAndSettle();

    expect(find.textContaining('added expense to Wallet'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
