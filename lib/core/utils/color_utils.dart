import 'package:flutter/material.dart';

/// Hex color parsing utilities shared across UI components.
abstract final class ColorUtils {
  /// Parses a `#RRGGBB` or `#AARRGGBB` hex string safely, returning [fallback]
  /// if parsing fails.
  static Color fromHex(String hex, {Color fallback = const Color(0xFF4F46E5)}) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (cleaned.length == 8) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }
}
