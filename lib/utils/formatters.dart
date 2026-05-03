// lib/utils/formatters.dart
// Pure functions for formatting data for display.

import 'package:intl/intl.dart';

/// Format a [DateTime] like the screenshot: "6/5/2025, 8:00:12 PM"
String formatFlightTimestamp(DateTime dt) {
  return DateFormat('M/d/yyyy, h:mm:ss a').format(dt);
}

/// Degrees-minutes-seconds string from decimal degrees.
/// e.g. 47.2064 → "47° 12' -4.6458''"
String decimalToDms(double decimal, {bool isLatitude = true}) {
  final abs = decimal.abs();
  final deg = abs.truncate();
  final min = ((abs - deg) * 60).truncate();
  final sec = ((abs - deg - min / 60) * 3600);
  final sign = decimal < 0 ? '-' : '';
  return '$sign$deg° $min\' ${sec.toStringAsFixed(4)}\'\'';
}

/// Format coordinate pair as the screenshot shows:
/// "9° -16' -11.3426'', 47° 12' -4.6458''"
String formatCoordinatePair(double lat, double lon) {
  return '${decimalToDms(lat, isLatitude: true)}, '
      '${decimalToDms(lon, isLatitude: false)}';
}

/// Format altitude/height with unit: "7 m"
String formatMeters(double value) => '${value.toStringAsFixed(0)} m';

/// Format speed vector "0 0" (x y, dropping z when zero)
String formatSpeedXy(double x, double y) =>
    '${x.toStringAsFixed(0)} ${y.toStringAsFixed(0)}';
