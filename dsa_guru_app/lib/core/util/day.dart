/// Day-stamp helpers ("yyyy-mm-dd") used for streaks and spaced repetition.
/// Working at day granularity keeps streak/review math simple and timezone-local.
String dayStamp(DateTime d) {
  final local = DateTime(d.year, d.month, d.day);
  final m = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$m-$day';
}

DateTime parseDay(String stamp) {
  final parts = stamp.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// Whole-day difference b - a (negative if b is before a).
int daysBetween(String a, String b) {
  return parseDay(b).difference(parseDay(a)).inDays;
}

String addDays(String stamp, int days) =>
    dayStamp(parseDay(stamp).add(Duration(days: days)));
