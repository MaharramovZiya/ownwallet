import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_colors.dart';

/// Custom theme tokens for soft shadows, semantic finance colors,
/// and elevated fintech card styling.
@immutable
class OwnWalletThemeExtension extends ThemeExtension<OwnWalletThemeExtension> {
  const OwnWalletThemeExtension({
    required this.incomeColor,
    required this.incomeSoftColor,
    required this.expenseColor,
    required this.expenseSoftColor,
    required this.warningColor,
    required this.warningSoftColor,
    required this.surfaceBorderColor,
    required this.softCardShadow,
    required this.elevatedCardShadow,
  });

  final Color incomeColor;
  final Color incomeSoftColor;
  final Color expenseColor;
  final Color expenseSoftColor;
  final Color warningColor;
  final Color warningSoftColor;
  final Color surfaceBorderColor;
  final List<BoxShadow> softCardShadow;
  final List<BoxShadow> elevatedCardShadow;

  static const OwnWalletThemeExtension light = OwnWalletThemeExtension(
    incomeColor: AppColors.incomeLight,
    incomeSoftColor: AppColors.incomeSoftLight,
    expenseColor: AppColors.expenseLight,
    expenseSoftColor: AppColors.expenseSoftLight,
    warningColor: AppColors.warningLight,
    warningSoftColor: AppColors.warningSoftLight,
    surfaceBorderColor: AppColors.borderLight,
    softCardShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.shadowLight,
        blurRadius: 20,
        offset: Offset(0, 6),
        spreadRadius: -2,
      ),
    ],
    elevatedCardShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.shadowMediumLight,
        blurRadius: 28,
        offset: Offset(0, 12),
        spreadRadius: -4,
      ),
    ],
  );

  static const OwnWalletThemeExtension dark = OwnWalletThemeExtension(
    incomeColor: AppColors.incomeDark,
    incomeSoftColor: AppColors.incomeSoftDark,
    expenseColor: AppColors.expenseDark,
    expenseSoftColor: AppColors.expenseSoftDark,
    warningColor: AppColors.warningDark,
    warningSoftColor: AppColors.warningSoftDark,
    surfaceBorderColor: AppColors.borderDark,
    softCardShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.shadowDark,
        blurRadius: 24,
        offset: Offset(0, 8),
        spreadRadius: -4,
      ),
    ],
    elevatedCardShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.shadowDark,
        blurRadius: 32,
        offset: Offset(0, 14),
        spreadRadius: -4,
      ),
    ],
  );

  @override
  OwnWalletThemeExtension copyWith({
    Color? incomeColor,
    Color? incomeSoftColor,
    Color? expenseColor,
    Color? expenseSoftColor,
    Color? warningColor,
    Color? warningSoftColor,
    Color? surfaceBorderColor,
    List<BoxShadow>? softCardShadow,
    List<BoxShadow>? elevatedCardShadow,
  }) {
    return OwnWalletThemeExtension(
      incomeColor: incomeColor ?? this.incomeColor,
      incomeSoftColor: incomeSoftColor ?? this.incomeSoftColor,
      expenseColor: expenseColor ?? this.expenseColor,
      expenseSoftColor: expenseSoftColor ?? this.expenseSoftColor,
      warningColor: warningColor ?? this.warningColor,
      warningSoftColor: warningSoftColor ?? this.warningSoftColor,
      surfaceBorderColor: surfaceBorderColor ?? this.surfaceBorderColor,
      softCardShadow: softCardShadow ?? this.softCardShadow,
      elevatedCardShadow: elevatedCardShadow ?? this.elevatedCardShadow,
    );
  }

  @override
  OwnWalletThemeExtension lerp(
    covariant ThemeExtension<OwnWalletThemeExtension>? other,
    double t,
  ) {
    if (other is! OwnWalletThemeExtension) return this;
    return OwnWalletThemeExtension(
      incomeColor: Color.lerp(incomeColor, other.incomeColor, t)!,
      incomeSoftColor: Color.lerp(incomeSoftColor, other.incomeSoftColor, t)!,
      expenseColor: Color.lerp(expenseColor, other.expenseColor, t)!,
      expenseSoftColor: Color.lerp(
        expenseSoftColor,
        other.expenseSoftColor,
        t,
      )!,
      warningColor: Color.lerp(warningColor, other.warningColor, t)!,
      warningSoftColor: Color.lerp(
        warningSoftColor,
        other.warningSoftColor,
        t,
      )!,
      surfaceBorderColor: Color.lerp(
        surfaceBorderColor,
        other.surfaceBorderColor,
        t,
      )!,
      softCardShadow: BoxShadow.lerpList(
        softCardShadow,
        other.softCardShadow,
        t,
      )!,
      elevatedCardShadow: BoxShadow.lerpList(
        elevatedCardShadow,
        other.elevatedCardShadow,
        t,
      )!,
    );
  }
}

/// Convenience accessor for [OwnWalletThemeExtension] on [BuildContext].
extension OwnWalletThemeContext on BuildContext {
  OwnWalletThemeExtension get ownTheme =>
      Theme.of(this).extension<OwnWalletThemeExtension>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? OwnWalletThemeExtension.dark
          : OwnWalletThemeExtension.light);
}
