import 'package:adhan_dart/adhan_dart.dart';

enum CalcMethod {
  mwl('Muslim World League'),
  egyptian('Egyptian Authority'),
  karachi('University of Islamic Sciences, Karachi'),
  ummAlQura('Umm al-Qura, Makkah'),
  dubai('Dubai'),
  moonsighting('Moonsighting Committee'),
  northAmerica('ISNA / North America'),
  kuwait('Kuwait'),
  qatar('Qatar'),
  singapore('Singapore'),
  turkiye('Türkiye Diyanet'),
  tehran('Institute of Geophysics, Tehran');

  const CalcMethod(this.label);
  final String label;

  CalculationParameters get parameters => switch (this) {
    CalcMethod.mwl => CalculationMethodParameters.muslimWorldLeague(),
    CalcMethod.egyptian => CalculationMethodParameters.egyptian(),
    CalcMethod.karachi => CalculationMethodParameters.karachi(),
    CalcMethod.ummAlQura => CalculationMethodParameters.ummAlQura(),
    CalcMethod.dubai => CalculationMethodParameters.dubai(),
    CalcMethod.moonsighting =>
      CalculationMethodParameters.moonsightingCommittee(),
    CalcMethod.northAmerica => CalculationMethodParameters.northAmerica(),
    CalcMethod.kuwait => CalculationMethodParameters.kuwait(),
    CalcMethod.qatar => CalculationMethodParameters.qatar(),
    CalcMethod.singapore => CalculationMethodParameters.singapore(),
    CalcMethod.turkiye => CalculationMethodParameters.turkiye(),
    CalcMethod.tehran => CalculationMethodParameters.tehran(),
  };
}

enum MadhabChoice {
  shafi('Shafi, Maliki, Hanbali'),
  hanafi('Hanafi');

  const MadhabChoice(this.label);
  final String label;

  Madhab get value =>
      this == MadhabChoice.hanafi ? Madhab.hanafi : Madhab.shafi;
}

enum PrayerId {
  fajr('Fajr', 'الفجر'),
  sunrise('Sunrise', 'الشروق'),
  dhuhr('Dhuhr', 'الظهر'),
  asr('Asr', 'العصر'),
  maghrib('Maghrib', 'المغرب'),
  isha('Isha', 'العشاء');

  const PrayerId(this.english, this.arabic);
  final String english;
  final String arabic;

  bool get isSalah => this != PrayerId.sunrise;
}

class City {
  const City({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  String get label => '$name, $country';
}

class AppLocation {
  const AppLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    this.cityId,
    this.fromGps = false,
  });

  final double latitude;
  final double longitude;
  final String label;
  final String? cityId;
  final bool fromGps;
}

class PrayerSlot {
  const PrayerSlot({required this.id, required this.time});

  final PrayerId id;
  final DateTime time;

  bool get isSalah => id.isSalah;
}

class DailyPrayers {
  const DailyPrayers({
    required this.date,
    required this.slots,
    required this.qiblaDegrees,
  });

  final DateTime date;
  final List<PrayerSlot> slots;
  final double qiblaDegrees;

  List<PrayerSlot> get salahSlots =>
      slots.where((slot) => slot.isSalah).toList();

  PrayerSlot slot(PrayerId id) => slots.firstWhere((slot) => slot.id == id);
}

class Dua {
  const Dua({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.source,
  });

  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String source;
}

class AppSettings {
  const AppSettings({
    required this.method,
    required this.madhab,
    required this.notificationsEnabled,
    required this.isPremium,
    required this.useGps,
    this.savedLocation,
  });

  final CalcMethod method;
  final MadhabChoice madhab;
  final bool notificationsEnabled;
  final bool isPremium;
  final bool useGps;
  final AppLocation? savedLocation;

  static const defaults = AppSettings(
    method: CalcMethod.mwl,
    madhab: MadhabChoice.shafi,
    notificationsEnabled: true,
    isPremium: false,
    useGps: true,
  );

  AppSettings copyWith({
    CalcMethod? method,
    MadhabChoice? madhab,
    bool? notificationsEnabled,
    bool? isPremium,
    bool? useGps,
    AppLocation? savedLocation,
    bool clearLocation = false,
  }) {
    return AppSettings(
      method: method ?? this.method,
      madhab: madhab ?? this.madhab,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      isPremium: isPremium ?? this.isPremium,
      useGps: useGps ?? this.useGps,
      savedLocation: clearLocation ? null : savedLocation ?? this.savedLocation,
    );
  }
}
