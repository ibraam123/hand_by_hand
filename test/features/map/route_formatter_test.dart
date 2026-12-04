import 'package:flutter_test/flutter_test.dart';
import 'package:hand_by_hand/features/map/presentation/utils/route_formatter.dart';

void main() {
  group('RouteFormatter.formatDistance', () {
    test('formats meters below 1 km with no decimals', () {
      expect(RouteFormatter.formatDistance(850), '850 m');
      expect(RouteFormatter.formatDistance(9), '9 m');
      expect(RouteFormatter.formatDistance(0), '0 m');
    });

    test('formats kilometers with one decimal', () {
      expect(RouteFormatter.formatDistance(950), '0.9 km');
      expect(RouteFormatter.formatDistance(1234), '1.2 km');
      expect(RouteFormatter.formatDistance(42_500), '42.5 km');
    });

    test('clamps negative input to zero', () {
      expect(RouteFormatter.formatDistance(-5), '0 m');
    });

    test('uses localized digits and separators', () {
      // German: comma decimal separator.
      expect(
        RouteFormatter.formatDistance(1234, locale: 'de'),
        '1,2 km',
      );
      // Arabic: Arabic-Indic digits.
      final ar = RouteFormatter.formatDistance(850, locale: 'ar');
      expect(ar, contains('m'));
      expect(
        ar,
        isNot(contains('850')),
        reason: 'Arabic locale should use Arabic-Indic digits',
      );
    });

    test('uses custom unit labels', () {
      expect(
        RouteFormatter.formatDistance(1500, kmUnit: 'كم', mUnit: 'م'),
        '1.5 كم',
      );
    });
  });

  group('RouteFormatter.formatDuration', () {
    test('formats minutes below one hour', () {
      expect(RouteFormatter.formatDuration(0), '0 min');
      expect(RouteFormatter.formatDuration(30 * 60), '30 min');
      // 59:59 rounds up to a full hour.
      expect(RouteFormatter.formatDuration(59 * 60 + 59), '1 h');
    });

    test('rounds to the nearest minute', () {
      expect(RouteFormatter.formatDuration(45), '1 min');
      expect(RouteFormatter.formatDuration(104), '2 min');
    });

    test('formats exact hours without minutes', () {
      expect(RouteFormatter.formatDuration(3600), '1 h');
      expect(RouteFormatter.formatDuration(7200), '2 h');
    });

    test('formats hours and minutes', () {
      expect(RouteFormatter.formatDuration(5400), '1 h 30 min');
      expect(RouteFormatter.formatDuration(7260), '2 h 1 min');
    });

    test('clamps negative input to zero', () {
      expect(RouteFormatter.formatDuration(-60), '0 min');
    });

    test('uses localized digits and custom labels', () {
      expect(
        RouteFormatter.formatDuration(5400, minUnit: 'دقيقة', hourUnit: 'س'),
        '1 س 30 دقيقة',
      );
    });
  });
}
