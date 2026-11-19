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

/// Short relative label such as "in 2h 05m" or "in 12m".
String formatRelative(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final h = safe.inHours;
  final m = safe.inMinutes % 60;
  if (h == 0) return m == 0 ? 'now' : 'in ${m}m';
  return 'in ${h}h ${m.toString().padLeft(2, '0')}m';
}

/// Time-of-day greeting shown on the home hero.
String greetingFor(DateTime now) {
  final h = now.hour;
  if (h < 5) return 'Peaceful night';
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}
