import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

final timeFormat = DateFormat.jm();
final dateFormat = DateFormat('EEEE, d MMMM');

String formatCountdown(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final hours = safe.inHours.toString().padLeft(2, '0');
  final minutes = (safe.inMinutes % 60).toString().padLeft(2, '0');
  final seconds = (safe.inSeconds % 60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

String formatHijri([DateTime? date]) {
  final hijri = HijriCalendar.fromDate(date ?? DateTime.now());
  return '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} AH';
}

double progressBetween(DateTime start, DateTime end, DateTime now) {
  final total = end.difference(start).inSeconds;
  if (total <= 0) return 1;
  final elapsed = now.difference(start).inSeconds;
  return (elapsed / total).clamp(0, 1);
}
