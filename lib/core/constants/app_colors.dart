import 'package:flutter/material.dart';

/// OwnWallet color palette inspired by modern emerald-teal fintech UI.
///
/// Features deep forest-emerald primary accents, luminous mint highlights,
/// crisp cool-neutral canvases, and harmonious pastel category badges.
abstract final class AppColors {
  // Brand & Interactive Accents (Deep Emerald Teal + Mint)
  static const Color primaryLight = Color(0xFF0E5A52);
  static const Color primaryDark = Color(0xFF2DD4BF);
  static const Color primarySoftLight = Color(0xFFE6F4F1);
  static const Color primarySoftDark = Color(0xFF102C29);

  // Signature Hero Card Gradients
  static const Color heroTealStart = Color(0xFF0A4740);
  static const Color heroTealMid = Color(0xFF0E5E55);
  static const Color heroTealEnd = Color(0xFF15766A);

  static const Color heroObsidianStart = Color(0xFF0F1B1D);
  static const Color heroObsidianEnd = Color(0xFF183635);

  // Fresh Mint Accent
  static const Color limeAccent = Color(0xFF34D399);
  static const Color forestAccent = Color(0xFF06372E);

  // Semantic Finance Colors
  static const Color incomeLight = Color(0xFF10B981);
  static const Color incomeDark = Color(0xFF34D399);
  static const Color incomeSoftLight = Color(0xFFE6F9F2);
  static const Color incomeSoftDark = Color(0xFF102D25);

  static const Color expenseLight = Color(0xFFEF4455);
  static const Color expenseDark = Color(0xFFFB7185);
  static const Color expenseSoftLight = Color(0xFFFFECEE);
  static const Color expenseSoftDark = Color(0xFF331820);

  static const Color warningLight = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningSoftLight = Color(0xFFFEF6E4);
  static const Color warningSoftDark = Color(0xFF332711);

  // Light Mode Surfaces & Text
  static const Color backgroundLight = Color(0xFFF5F8F8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFEDF2F2);
  static const Color borderLight = Color(0xFFE2ECEA);
  static const Color textPrimaryLight = Color(0xFF0D1F1D);
  static const Color textSecondaryLight = Color(0xFF5D7270);
  static const Color textTertiaryLight = Color(0xFF8FA3A1);

  // Dark Mode Surfaces & Text
  static const Color backgroundDark = Color(0xFF080E0E);
  static const Color surfaceDark = Color(0xFF111A1A);
  static const Color surfaceVariantDark = Color(0xFF182424);
  static const Color borderDark = Color(0xFF213130);
  static const Color textPrimaryDark = Color(0xFFF4FAF9);
  static const Color textSecondaryDark = Color(0xFF93ABA8);
  static const Color textTertiaryDark = Color(0xFF637A78);

  // Soft Shadows
  static const Color shadowLight = Color(0x0A0A3530); // ~4% deep teal
  static const Color shadowMediumLight = Color(0x140A3530); // ~8% deep teal
  static const Color shadowDark = Color(0x45000000); // ~27% black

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
