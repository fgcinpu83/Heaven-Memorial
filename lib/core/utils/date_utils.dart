import 'package:intl/intl.dart';

/// Date/time utility functions used across the app.
class AppDateUtils {
  AppDateUtils._();

  static final _displayFormatter = DateFormat('d MMM yyyy');
  static final _timeFormatter = DateFormat('HH:mm');
  static final _fullFormatter = DateFormat('EEEE, d MMMM yyyy');
  static final _relativeShort = DateFormat('d MMM');
  static final _monthYear = DateFormat('MMMM yyyy');
  static final _chartLabel = DateFormat('dd/MM');

  /// "15 Jun 2024"
  static String formatDisplay(DateTime date) =>
      _displayFormatter.format(date.toLocal());

  /// "08:30"
  static String formatTime(DateTime date) =>
      _timeFormatter.format(date.toLocal());

  /// "Monday, 15 June 2024"
  static String formatFull(DateTime date) =>
      _fullFormatter.format(date.toLocal());

  /// "15 Jun"
  static String formatShort(DateTime date) =>
      _relativeShort.format(date.toLocal());

  /// "June 2024"
  static String formatMonthYear(DateTime date) =>
      _monthYear.format(date.toLocal());

  /// "15/06"
  static String formatChartLabel(DateTime date) =>
      _chartLabel.format(date.toLocal());

  /// Human-friendly relative time: "Just now", "2 hours ago", "Yesterday", etc.
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date.toLocal());

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return '$m minute${m == 1 ? '' : 's'} ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      return '$h hour${h == 1 ? '' : 's'} ago';
    }
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) {
      final d = diff.inDays;
      return '$d day${d == 1 ? '' : 's'} ago';
    }
    if (diff.inDays < 30) {
      final w = (diff.inDays / 7).floor();
      return '$w week${w == 1 ? '' : 's'} ago';
    }
    return formatDisplay(date);
  }

  /// Returns days elapsed since [date] (floored to whole days).
  static int daysSince(DateTime date) =>
      DateTime.now().difference(date).inDays;

  /// Returns true if [date] is today.
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Returns true if [date] is this week (Mon–Sun).
  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    final d = date.toLocal();
    return d.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
        d.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  /// Start of the current day (midnight).
  static DateTime startOfToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Returns the last [n] days as a list of [DateTime].
  static List<DateTime> lastNDays(int n) {
    return List.generate(
      n,
      (i) => startOfToday().subtract(Duration(days: n - 1 - i)),
    );
  }
}
