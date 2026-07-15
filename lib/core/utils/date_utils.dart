import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static DateTime todayKey() => stripTime(DateTime.now());

  static DateTime stripTime(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String formatHumanDate(DateTime date) {
    return DateFormat('d MMMM yyyy', 'ru').format(date);
  }

  static String formatWeekday(DateTime date) {
    return DateFormat('EEEE', 'ru').format(date);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Returns [count] consecutive day keys ending today (inclusive), oldest first.
  static List<DateTime> lastNDays(int count) {
    final today = todayKey();
    return List.generate(count, (i) => today.subtract(Duration(days: count - 1 - i)));
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('d MMM', 'ru').format(date);
  }
}
