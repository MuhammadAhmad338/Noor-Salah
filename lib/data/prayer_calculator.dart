import 'package:adhan_dart/adhan_dart.dart';

import 'models.dart';

class PrayerCalculator {
  DailyPrayers forDate({
    required AppLocation location,
    required DateTime date,
    required CalcMethod method,
    required MadhabChoice madhab,
  }) {
    final coordinates = Coordinates(location.latitude, location.longitude);
    final params = method.parameters..madhab = madhab.value;
    final times = PrayerTimes(
      coordinates: coordinates,
      date: DateTime(date.year, date.month, date.day),
      calculationParameters: params,
    );

    DateTime local(DateTime value) => value.toLocal();

    return DailyPrayers(
      date: DateTime(date.year, date.month, date.day),
      qiblaDegrees: Qibla.qibla(coordinates),
      slots: [
        PrayerSlot(id: PrayerId.fajr, time: local(times.fajr)),
        PrayerSlot(id: PrayerId.sunrise, time: local(times.sunrise)),
        PrayerSlot(id: PrayerId.dhuhr, time: local(times.dhuhr)),
        PrayerSlot(id: PrayerId.asr, time: local(times.asr)),
        PrayerSlot(id: PrayerId.maghrib, time: local(times.maghrib)),
        PrayerSlot(id: PrayerId.isha, time: local(times.isha)),
      ],
    );
  }

  PrayerSlot nextSalah({
    required DateTime now,
    required DailyPrayers today,
    required DailyPrayers tomorrow,
  }) {
    for (final slot in today.salahSlots) {
      if (slot.time.isAfter(now)) return slot;
    }
    return tomorrow.salahSlots.first;
  }

  PrayerSlot previousSalah({
    required DateTime now,
    required DailyPrayers today,
    required DailyPrayers yesterday,
  }) {
    for (final slot in today.salahSlots.reversed) {
      if (!slot.time.isAfter(now)) return slot;
    }
    return yesterday.salahSlots.last;
  }
}
