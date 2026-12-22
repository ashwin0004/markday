import 'package:flutter_test/flutter_test.dart';
import 'package:markday/core/utils/t_minus_calculator.dart';

void main() {
  group('TMinusCalculator', () {
    test('late night today to early morning tomorrow counts as 1 day', () {
      final now = DateTime(2026, 12, 22, 23, 30);
      final target = DateTime(2026, 12, 23, 8, 0);
      expect(TMinusCalculator.daysRemaining(target, now: now), 1);
    });

    test('same calendar day returns T-0', () {
      final now = DateTime(2026, 12, 22, 9, 0);
      final target = DateTime(2026, 12, 22, 21, 0);
      expect(TMinusCalculator.daysRemaining(target, now: now), 0);
      expect(TMinusCalculator.formatCountdown(0), 'T-0');
    });

    test('past target date formats as T+X', () {
      final now = DateTime(2026, 12, 25, 10, 0);
      final target = DateTime(2026, 12, 22, 18, 0);
      final days = TMinusCalculator.daysRemaining(target, now: now);
      expect(days, -3);
      expect(TMinusCalculator.formatCountdown(days), 'T+3');
      expect(TMinusCalculator.formatCountdown(days, displayFormat: 'days_upper'), '3 DAYS SINCE');
    });

    test('milestone date offset calculates exact calendar day', () {
      final target = DateTime(2027, 1, 15, 18, 0);
      final date = TMinusCalculator.milestoneDate(target, 10);
      expect(date, DateTime(2027, 1, 5));
    });

    test('autoSpaceOffsets distributes evenly down to 0', () {
      final offsets = TMinusCalculator.autoSpaceOffsets(count: 4, remainingDays: 21);
      expect(offsets.length, 4);
      expect(offsets.first, 21);
      expect(offsets.last, 0);
    });
  });
}
