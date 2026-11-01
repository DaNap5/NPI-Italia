import 'package:npi/domain/models/commitment.dart';

class CalendarUtils {
  /// List of months and days for the English implementation of the app
  static const monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const weekDaysEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const monthNames = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];
  static const weekDays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  /// Formats a DateTime object into a string in the format 'dd/MM/yyyy'
  static String formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  /// Formats a DateTime object into a string in the format 'HH:mm'
  static String formatTime(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  static bool isSameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  static DateTime getWeekStart(DateTime date) => DateTime(
    date.year,
    date.month,
    date.day - (date.weekday - DateTime.monday),
  );

  /// Utility function for monthly calendar view
  static int getDaysInMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0).day;
  }

  static int getLeadingDays(DateTime date) {
    final firstOfMonth = DateTime(date.year, date.month, 1);
    return firstOfMonth.weekday - DateTime.monday;
  }

  /// Commitment filtering utility per day
  static List<Commitment> commitmentsForDay({
    required List<Commitment> commitments,
    required DateTime day,
  }) {
    return commitments
        .where((commitment) => isSameDay(commitment.dateTime, day))
        .toList();
  }
}
