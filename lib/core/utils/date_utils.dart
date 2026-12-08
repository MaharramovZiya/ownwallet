import 'package:intl/intl.dart';

/// Lightweight date and billing-cycle helpers for OwnWallet.
abstract final class AppDateUtils {
  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');
  static final DateFormat _dayMonth = DateFormat('MMM d');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');
  static final DateFormat _time24 = DateFormat('HH:mm');

  static String formatShortDate(DateTime date) => _shortDate.format(date);

  static String formatDayMonth(DateTime date) => _dayMonth.format(date);

  static String formatMonthYear(DateTime date) => _monthYear.format(date);

  static String formatTime(DateTime date) => _time24.format(date);

  /// Returns a friendly relative date label (`Today`, `Yesterday`, or `MMM d`).
  static String formatRelativeDay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    if (diffDays == -1) return 'Tomorrow';
    return date.year == now.year
        ? formatDayMonth(date)
        : formatShortDate(date);
  }

  /// Number of calendar days until [nextRenewalDate] from today.
  static int daysUntil(DateTime nextRenewalDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      nextRenewalDate.year,
      nextRenewalDate.month,
      nextRenewalDate.day,
    );
    return target.difference(today).inDays;
  }
}
