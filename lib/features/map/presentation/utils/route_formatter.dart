import 'package:intl/intl.dart';

/// Formats route distance/duration for display. Pure and unit-testable:
/// number formatting follows [locale], unit labels are injected so the
/// caller can localize them (e.g. with easy_localization).
class RouteFormatter {
  static String formatDistance(
    double meters, {
    String locale = 'en_US',
    String kmUnit = 'km',
    String mUnit = 'm',
  }) {
    if (meters < 0) meters = 0;
    if (meters < 1000) {
      final m = NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: 0,
      ).format(meters.round());
      return '$m $mUnit';
    }
    final km = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    ).format(meters / 1000);
    return '$km $kmUnit';
  }

  static String formatDuration(
    double seconds, {
    String locale = 'en_US',
    String minUnit = 'min',
    String hourUnit = 'h',
  }) {
    if (seconds < 0) seconds = 0;
    final totalMinutes = (seconds / 60).round();
    if (totalMinutes < 60) {
      final n = NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: 0,
      ).format(totalMinutes);
      return '$n $minUnit';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final n = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 0,
    ).format(hours);
    if (minutes == 0) return '$n $hourUnit';
    final m = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 0,
    ).format(minutes);
    return '$n $hourUnit $m $minUnit';
  }
}
