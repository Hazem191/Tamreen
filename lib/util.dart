import 'dart:math' as math;

import 'i18n.dart';

const List<String> arMonths = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const List<String> enMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> arWeek = <String>[
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
];

const List<String> enWeek = <String>[
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

const List<String> arWeekShort = <String>[
  'أحد',
  'اثن',
  'ثلا',
  'أرب',
  'خمي',
  'جمع',
  'سبت',
];

const List<String> enWeekShort = <String>[
  'Sun',
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
];

DateTime dOf(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

/// Local midnight of the day that holds [ms].
int dayStart(int ms) {
  final DateTime d = dOf(ms);
  return DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
}

int today() => dayStart(DateTime.now().millisecondsSinceEpoch);

int daysBetween(int a, int b) {
  final int x = dayStart(a);
  final int y = dayStart(b);
  return ((y - x) / 86400000).round();
}

String weekday(int ms) {
  final int i = dOf(ms).weekday % 7;
  return I18n.isAr ? arWeek[i] : enWeek[i];
}

String weekdayShort(int ms) {
  final int i = dOf(ms).weekday % 7;
  return I18n.isAr ? arWeekShort[i] : enWeekShort[i];
}

String monthName(int month) =>
    I18n.isAr ? arMonths[month - 1] : enMonths[month - 1];

String fmtDate(int ms) {
  final DateTime d = dOf(ms);
  return I18n.isAr
      ? '${d.day} ${monthName(d.month)} ${d.year}'
      : '${d.day} ${monthName(d.month)} ${d.year}';
}

String fmtDateShort(int ms) {
  final DateTime d = dOf(ms);
  return '${d.day} ${monthName(d.month)}';
}

String fmtMonthYear(int ms) {
  final DateTime d = dOf(ms);
  return '${monthName(d.month)} ${d.year}';
}

String relativeDay(int ms) {
  final int diff = daysBetween(ms, DateTime.now().millisecondsSinceEpoch);
  if (diff == 0) return I18n.t('اليوم', 'Today');
  if (diff == 1) return I18n.t('أمس', 'Yesterday');
  if (diff < 7 && diff > 0) return weekday(ms);
  return fmtDateShort(ms);
}

String two(int v) => v < 10 ? '0$v' : '$v';

/// 01:24:07 — used by the live workout timer.
String fmtTimer(int seconds) {
  final int s = seconds < 0 ? 0 : seconds;
  final int h = s ~/ 3600;
  final int m = (s % 3600) ~/ 60;
  final int sec = s % 60;
  return '${two(h)}:${two(m)}:${two(sec)}';
}

/// 00:45 — the rest countdown.
String fmtCountdown(int seconds) {
  final int s = seconds < 0 ? 0 : seconds;
  return '${two(s ~/ 60)}:${two(s % 60)}';
}

/// 1س 24د / 1h 24m
String fmtDuration(int seconds) {
  if (seconds <= 0) return I18n.t('٠ د', '0m');
  final int h = seconds ~/ 3600;
  final int m = (seconds % 3600) ~/ 60;
  if (h == 0) return I18n.isAr ? '$m د' : '${m}m';
  if (m == 0) return I18n.isAr ? '$h س' : '${h}h';
  return I18n.isAr ? '$h س $m د' : '${h}h ${m}m';
}

/// Trims pointless decimals: 60.0 → 60, 62.5 → 62.5
String num1(double v, {int dec = 1}) {
  if (v.isNaN || v.isInfinite) return '0';
  final double r = double.parse(v.toStringAsFixed(dec));
  if (r == r.roundToDouble()) return r.toInt().toString();
  return r.toStringAsFixed(dec);
}

/// 12,450 → 12.4k style grouping used on stat tiles.
String group(int v) {
  final String s = v.abs().toString();
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return (v < 0 ? '-' : '') + b.toString();
}

String weight(double kg, String unit, {bool withUnit = true}) {
  final double v = unit == 'lb' ? kg * 2.2046226 : kg;
  final String n = num1(v, dec: 1);
  return withUnit ? '$n ${I18n.unit(unit)}' : n;
}

String volumeText(double kg, String unit) {
  final double v = unit == 'lb' ? kg * 2.2046226 : kg;
  if (v >= 10000) {
    return '${num1(v / 1000, dec: 1)} ${I18n.t('طن', 't')}';
  }
  return '${group(v.round())} ${I18n.unit(unit)}';
}

double toKg(double value, String unit) => unit == 'lb' ? value / 2.2046226 : value;

double fromKg(double kg, String unit) => unit == 'lb' ? kg * 2.2046226 : kg;

double oneRm(double w, int reps) =>
    reps <= 1 ? w : w * (1 + reps / 30.0);

String repsText(String reps) => reps;

/// Week start (Saturday in Egypt) at midnight.
int weekStart(int ms) {
  final DateTime d = dOf(ms);
  final int back = (d.weekday + 1) % 7; // Saturday = 6 → 0
  final DateTime s = DateTime(d.year, d.month, d.day).subtract(Duration(days: back));
  return s.millisecondsSinceEpoch;
}

int monthStart(int ms) {
  final DateTime d = dOf(ms);
  return DateTime(d.year, d.month, 1).millisecondsSinceEpoch;
}

String percent(int done, int total) {
  if (total <= 0) return '0%';
  return '${((done / total) * 100).round()}%';
}

double clamp01(double v) => math.min(1, math.max(0, v));

String id() {
  final int t = DateTime.now().microsecondsSinceEpoch;
  return '$t${math.Random().nextInt(999)}';
}
