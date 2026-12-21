import 'package:intl/intl.dart';

String fmtDate(String? ymd) {
  if (ymd == null || ymd.isEmpty) return '-';
  final d = DateTime.tryParse(ymd);
  if (d == null) return ymd;
  return DateFormat('dd MMM yyyy').format(d);
}

String fmtDateTime(String? s) {
  if (s == null || s.isEmpty) return '-';
  final d = DateTime.tryParse(s);
  if (d == null) return s;
  return DateFormat('dd MMM, hh:mm a').format(d);
}

String toYmd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// "in_progress" -> "In progress"
String pretty(String s) {
  if (s.isEmpty) return s;
  final t = s.replaceAll('_', ' ');
  return t[0].toUpperCase() + t.substring(1);
}

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
  if (parts.isEmpty) return '?';
  return parts.take(2).map((e) => e[0].toUpperCase()).join();
}
