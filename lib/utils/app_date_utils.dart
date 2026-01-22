import 'package:intl/intl.dart';

class AppDateUtils {
  static List<DateTime> getDaysInWindow(DateTime endDate, int daysCount) {
    return List.generate(daysCount, (index) {
      final date = endDate.subtract(Duration(days: daysCount - 1 - index));
      return DateTime(date.year, date.month, date.day); // Normalize to midnight
    });
  }

  static String formatDayOfWeek(DateTime date) {
    return DateFormat('E').format(date); // Mon, Tue...
  }

  static String formatDayNumber(DateTime date) {
    return DateFormat('d').format(date); // 1, 2...
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  static DateTime normalizeDate(DateTime date) {
      return DateTime(date.year, date.month, date.day);
  }
}
