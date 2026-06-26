import 'package:dsa_guru_app/core/spaced_repetition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('scheduleNext (SM-2-lite)', () {
    test('first correct review schedules 1 day out', () {
      final r = scheduleNext(
          correct: true, repetitions: 0, ease: 2.5, intervalDays: 1);
      expect(r.intervalDays, 1);
      expect(r.repetitions, 1);
      expect(r.ease, greaterThanOrEqualTo(2.5));
    });

    test('second correct review jumps to 3 days', () {
      final r = scheduleNext(
          correct: true, repetitions: 1, ease: 2.5, intervalDays: 1);
      expect(r.intervalDays, 3);
      expect(r.repetitions, 2);
    });

    test('third correct review multiplies interval by ease', () {
      final r = scheduleNext(
          correct: true, repetitions: 2, ease: 2.5, intervalDays: 3);
      expect(r.intervalDays, (3 * 2.5).round()); // 8
      expect(r.repetitions, 3);
    });

    test('a miss resets to 1 day and lowers ease', () {
      final r = scheduleNext(
          correct: false, repetitions: 5, ease: 2.5, intervalDays: 30);
      expect(r.intervalDays, 1);
      expect(r.repetitions, 0);
      expect(r.ease, lessThan(2.5));
    });

    test('ease never drops below the 1.3 floor', () {
      var ease = 2.5;
      for (var i = 0; i < 20; i++) {
        ease = scheduleNext(
                correct: false, repetitions: 0, ease: ease, intervalDays: 1)
            .ease;
      }
      expect(ease, greaterThanOrEqualTo(1.3));
    });
  });
}
