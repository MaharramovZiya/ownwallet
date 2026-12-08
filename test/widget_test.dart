import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ownwallet/app.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('OwnWalletApp renders shell and switches tabs', (tester) async {
    await tester.pumpWidget(const OwnWalletApp());
    await tester.pumpAndSettle();

    expect(find.text('OwnWallet'), findsOneWidget);
    expect(find.text('Total Balance'), findsOneWidget);

    final navBar = find.byType(NavigationBar);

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
