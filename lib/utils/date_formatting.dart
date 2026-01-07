import 'package:intl/intl.dart';

class DateFormatting {
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  /// Formaterar datum som yyyy-MM-dd
  static String formatDate(DateTime date) => _dateFormat.format(date);

  /// Formaterar datum och tid som yyyy-MM-dd HH:mm
  static String formatDateTime(DateTime dateTime) => _dateTimeFormat.format(dateTime);

  /// Formaterar endast tid som HH:mm
  static String formatTime(DateTime time) => _timeFormat.format(time);

  /// Formaterar datum med anpassad formatsträng
  static String formatCustom(DateTime date, String pattern) {
    return DateFormat(pattern).format(date);
  }

  /// Formaterar datum för visning i UI (svenska)
  static String formatDateForDisplay(DateTime date) {
    return DateFormat('d MMMM yyyy', 'sv_SE').format(date);
  }

  /// Formaterar datum för visning i UI (kort svenska)
  static String formatDateShort(DateTime date) {
    return DateFormat('d MMM yyyy', 'sv_SE').format(date);
  }
}
