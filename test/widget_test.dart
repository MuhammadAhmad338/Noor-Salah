import 'package:flutter_test/flutter_test.dart';
import 'package:noorsalah/core/formatters.dart';
import 'package:noorsalah/data/duas.dart';
import 'package:noorsalah/data/prayer_calculator.dart';
import 'package:noorsalah/data/models.dart';

void main() {
  test('countdown pads hours, minutes, and seconds', () {
    expect(
      formatCountdown(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '01:02:03',
    );
    expect(formatCountdown(const Duration(seconds: -12)), '00:00:00');
  });

  test('daily dua rotates through the catalog', () {
    final first = duaOfTheDay(DateTime(2026, 1, 1));
    final later = duaOfTheDay(DateTime(2026, 1, 2));
    expect(duas, isNotEmpty);
    expect(first.id, isNot(later.id));
  });

  test('calculator returns five salah times plus sunrise', () {
    const location = AppLocation(
      latitude: 21.3891,
      longitude: 39.8579,
      label: 'Makkah',
    );
    final prayers = PrayerCalculator().forDate(
      location: location,
      date: DateTime(2026, 3, 20),
      method: CalcMethod.ummAlQura,
      madhab: MadhabChoice.shafi,
    );

    expect(prayers.slots, hasLength(6));
    expect(prayers.salahSlots, hasLength(5));
    expect(
      prayers
          .slot(PrayerId.fajr)
          .time
          .isBefore(prayers.slot(PrayerId.dhuhr).time),
      isTrue,
    );
    expect(prayers.qiblaDegrees, inInclusiveRange(0, 360));
  });
}
