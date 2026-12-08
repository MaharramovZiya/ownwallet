import 'package:flutter/material.dart';

/// OwnWallet color palette inspired by Revolut & Wise.
///
/// Features crisp fintech neutrals, luminous interactive accents,
/// semantic finance colors, and subtle pastel category accents.
abstract final class AppColors {
  // Brand & Interactive Accents
  static const Color primaryLight = Color(0xFF0066FF);
  static const Color primaryDark = Color(0xFF4D94FF);
  static const Color primarySoftLight = Color(0xFFE8F1FF);
  static const Color primarySoftDark = Color(0xFF172846);

  // Wise-inspired fresh accent
  static const Color limeAccent = Color(0xFF9FE870);
  static const Color forestAccent = Color(0xFF163300);

  // Semantic Finance Colors
  static const Color incomeLight = Color(0xFF00B87C);
  static const Color incomeDark = Color(0xFF34D399);
  static const Color incomeSoftLight = Color(0xFFE6F9F2);
  static const Color incomeSoftDark = Color(0xFF102D25);

  static const Color expenseLight = Color(0xFFF04452);
  static const Color expenseDark = Color(0xFFFB7185);
  static const Color expenseSoftLight = Color(0xFFFFECEE);
  static const Color expenseSoftDark = Color(0xFF331820);

  static const Color warningLight = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningSoftLight = Color(0xFFFEF6E4);
  static const Color warningSoftDark = Color(0xFF332711);

  // Light Mode Surfaces & Text
  static const Color backgroundLight = Color(0xFFF6F7F9);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFEFF2F6);
  static const Color borderLight = Color(0xFFE6EAF0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textTertiaryLight = Color(0xFF94A3B8);

  // Dark Mode Surfaces & Text
  static const Color backgroundDark = Color(0xFF0B0D12);
  static const Color surfaceDark = Color(0xFF151922);
  static const Color surfaceVariantDark = Color(0xFF1E2433);
  static const Color borderDark = Color(0xFF242B3D);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);

  // Soft Shadows
  static const Color shadowLight = Color(0x0D0F172A); // ~5% slate
  static const Color shadowMediumLight = Color(0x140F172A); // ~8% slate
  static const Color shadowDark = Color(0x40000000); // ~25% black

  // Subtle Pastel Accents for Categories (background / foreground pairs)
  static const PastelAccent pastelPeach = PastelAccent(
    lightBackground: Color(0xFFFFEDE0),
    darkBackground: Color(0xFF332118),
    foregroundLight: Color(0xFFD95B16),
    foregroundDark: Color(0xFFFB923C),
  );

  static const PastelAccent pastelSky = PastelAccent(
    lightBackground: Color(0xFFE0F2FE),
    darkBackground: Color(0xFF13293D),
    foregroundLight: Color(0xFF0284C7),
    foregroundDark: Color(0xFF38BDF8),
  );

  static const PastelAccent pastelLavender = PastelAccent(
    lightBackground: Color(0xFFF3E8FF),
    darkBackground: Color(0xFF291B3A),
    foregroundLight: Color(0xFF9333EA),
    foregroundDark: Color(0xFFC084FC),
  );

  static const PastelAccent pastelRose = PastelAccent(
    lightBackground: Color(0xFFFFE4E8),
    darkBackground: Color(0xFF361923),
    foregroundLight: Color(0xFFE11D48),
    foregroundDark: Color(0xFFFB7185),
  );

  static const PastelAccent pastelAmber = PastelAccent(
    lightBackground: Color(0xFFFEF3C7),
    darkBackground: Color(0xFF342812),
    foregroundLight: Color(0xFFD97706),
    foregroundDark: Color(0xFFFBBF24),
  );

  static const PastelAccent pastelMint = PastelAccent(
    lightBackground: Color(0xFFD1FAE5),
    darkBackground: Color(0xFF122E24),
    foregroundLight: Color(0xFF059669),
    foregroundDark: Color(0xFF34D399),
  );

  static const PastelAccent pastelIndigo = PastelAccent(
    lightBackground: Color(0xFFE0E7FF),
    darkBackground: Color(0xFF1C2140),
    foregroundLight: Color(0xFF4F46E5),
    foregroundDark: Color(0xFF818CF8),
  );

  static const PastelAccent pastelSage = PastelAccent(
    lightBackground: Color(0xFFDCFCE7),
    darkBackground: Color(0xFF142E1E),
    foregroundLight: Color(0xFF16A34A),
    foregroundDark: Color(0xFF4ADE80),
  );

  static const PastelAccent pastelTeal = PastelAccent(
    lightBackground: Color(0xFFCCFBF1),
    darkBackground: Color(0xFF112D2B),
    foregroundLight: Color(0xFF0D9488),
    foregroundDark: Color(0xFF2DD4BF),
  );

  static const PastelAccent pastelSlate = PastelAccent(
    lightBackground: Color(0xFFF1F5F9),
    darkBackground: Color(0xFF222938),
    foregroundLight: Color(0xFF475569),
    foregroundDark: Color(0xFF94A3B8),
  );
}

/// Holds harmonious pastel background and foreground colors for light & dark mode.
@immutable
class PastelAccent {
  const PastelAccent({
    required this.lightBackground,
    required this.darkBackground,
    required this.foregroundLight,
    required this.foregroundDark,
  });

  final Color lightBackground;
  final Color darkBackground;
  final Color foregroundLight;
  final Color foregroundDark;

  Color background(Brightness brightness) =>
      brightness == Brightness.dark ? darkBackground : lightBackground;

  Color foreground(Brightness brightness) =>
      brightness == Brightness.dark ? foregroundDark : foregroundLight;
}
