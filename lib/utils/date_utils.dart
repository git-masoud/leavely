import 'package:shamsi_date/shamsi_date.dart';
import 'package:intl/intl.dart';

class DateUtils {
  // Convert Gregorian to Persian
  static Jalali gregorianToPersian(DateTime date) {
    return Jalali.fromDateTime(date);
  }

  // Convert Persian to Gregorian
  static DateTime persianToGregorian(Jalali jalali) {
    return jalali.toDateTime();
  }

  // Format date based on locale
  static String formatDate(DateTime date, String locale) {
    if (locale == 'fa') {
      final jalali = gregorianToPersian(date);
      return '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')}';
    } else {
      return DateFormat('yyyy/MM/dd').format(date);
    }
  }

  // Format date with month name
  static String formatDateWithMonth(DateTime date, String locale) {
    if (locale == 'fa') {
      final jalali = gregorianToPersian(date);
      return '${jalali.day} ${jalali.formatter.mN} ${jalali.year}';
    } else {
      return DateFormat('d MMMM yyyy').format(date);
    }
  }

  // Format date and time based on locale
  static String formatDateTime(DateTime date, String locale) {
    if (locale == 'fa') {
      final jalali = gregorianToPersian(date);
      final time = DateFormat('HH:mm').format(date);
      return '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')} $time';
    } else {
      return DateFormat('yyyy/MM/dd HH:mm').format(date);
    }
  }

  // Calculate business days between two dates (excluding weekends)
  static int calculateBusinessDays(DateTime start, DateTime end) {
    if (start.isAfter(end)) {
      return 0;
    }

    int businessDays = 0;
    DateTime current = start;

    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      // Skip Saturday (6) and Friday (5) for Persian calendar
      // or Saturday (6) and Sunday (7) for Gregorian
      if (current.weekday != DateTime.friday && 
          current.weekday != DateTime.saturday) {
        businessDays++;
      }
      current = current.add(const Duration(days: 1));
    }

    return businessDays;
  }

  // Calculate total days between two dates (inclusive)
  static int calculateTotalDays(DateTime start, DateTime end) {
    if (start.isAfter(end)) {
      return 0;
    }
    return end.difference(start).inDays + 1;
  }

  // Check if a date is in the past
  static bool isInPast(DateTime date) {
    final now = DateTime.now();
    return date.isBefore(DateTime(now.year, now.month, now.day));
  }

  // Check if a date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Check if a date is in the future
  static bool isInFuture(DateTime date) {
    final now = DateTime.now();
    return date.isAfter(DateTime(now.year, now.month, now.day));
  }

  // Get start of day
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Get end of day
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  // Check if two dates overlap
  static bool datesOverlap(
    DateTime start1,
    DateTime end1,
    DateTime start2,
    DateTime end2,
  ) {
    return start1.isBefore(end2) && end1.isAfter(start2) ||
        start1.isAtSameMomentAs(start2) ||
        end1.isAtSameMomentAs(end2);
  }

  // Get Persian month names
  static List<String> getPersianMonthNames() {
    return [
      'فروردین',
      'اردیبهشت',
      'خرداد',
      'تیر',
      'مرداد',
      'شهریور',
      'مهر',
      'آبان',
      'آذر',
      'دی',
      'بهمن',
      'اسفند',
    ];
  }

  // Get Persian day names
  static List<String> getPersianDayNames() {
    return [
      'شنبه',
      'یکشنبه',
      'دوشنبه',
      'سه‌شنبه',
      'چهارشنبه',
      'پنج‌شنبه',
      'جمعه',
    ];
  }

  // Format time ago (e.g., "2 hours ago")
  static String formatTimeAgo(DateTime date, String locale) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return formatDate(date, locale);
    } else if (difference.inDays > 0) {
      return locale == 'fa'
          ? '${difference.inDays} روز قبل'
          : '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return locale == 'fa'
          ? '${difference.inHours} ساعت قبل'
          : '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return locale == 'fa'
          ? '${difference.inMinutes} دقیقه قبل'
          : '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return locale == 'fa' ? 'لحظاتی قبل' : 'Just now';
    }
  }
}

// Extension methods on DateTime
extension DateTimeExtension on DateTime {
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  bool isBetween(DateTime start, DateTime end) {
    return isAfter(start) && isBefore(end) ||
        isAtSameMomentAs(start) ||
        isAtSameMomentAs(end);
  }

  DateTime addBusinessDays(int days) {
    DateTime result = this;
    int addedDays = 0;

    while (addedDays < days) {
      result = result.add(const Duration(days: 1));
      if (result.weekday != DateTime.friday &&
          result.weekday != DateTime.saturday) {
        addedDays++;
      }
    }

    return result;
  }
}
