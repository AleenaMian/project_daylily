import 'package:intl/intl.dart';

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime endOfDay(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59);

String fmtTime(DateTime d) => DateFormat('HH:mm').format(d); // 14:00
String fmtDay(DateTime d) => DateFormat('yyyy-MM-dd').format(d); // 2024-10-23
String fmtDate(DateTime d) => DateFormat('MM/dd/yyyy').format(d); // 10/23/2024
String fmtTime12(DateTime d) => DateFormat('hh:mm a').format(d); // 02:00 PM
String fmtClock(DateTime d) => DateFormat('H:mm').format(d); // 9:41
String fmtCalTitle(DateTime d) =>
    '${DateFormat('MMMM').format(d).toUpperCase()}_${d.year}.CAL';

String fmtAgo(DateTime d) {
  final now = DateTime.now();
  if (now.difference(d).inMinutes < 2) return 'Just now';
  if (sameDay(d, now)) return 'Today';
  if (sameDay(d, now.subtract(const Duration(days: 1)))) return 'Yesterday';
  return DateFormat('MMM d').format(d);
}
