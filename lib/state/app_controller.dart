import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/duas.dart';
import '../data/location_service.dart';
import '../data/models.dart';
import '../data/notification_service.dart';
import '../data/prayer_calculator.dart';
import '../data/settings_store.dart';

class AppController extends ChangeNotifier {
  AppController({
    SettingsStore? store,
    LocationService? locationService,
    PrayerCalculator? calculator,
    NotificationService? notifications,
  }) : _store = store ?? SettingsStore(),
       _locationService = locationService ?? LocationService(),
       _calculator = calculator ?? PrayerCalculator(),
       _notifications = notifications ?? NotificationService.instance;

  final SettingsStore _store;
  final LocationService _locationService;
  final PrayerCalculator _calculator;
  final NotificationService _notifications;

  AppSettings settings = AppSettings.defaults;
  AppLocation location = LocationService.fallback;
  DailyPrayers? today;
  DailyPrayers? tomorrow;
  DailyPrayers? yesterday;
  DateTime now = DateTime.now();
  String? errorMessage;
  bool loading = true;
  bool locating = false;

  Timer? _ticker;

  PrayerSlot? get nextPrayer {
    if (today == null || tomorrow == null) return null;
    return _calculator.nextSalah(now: now, today: today!, tomorrow: tomorrow!);
  }

  PrayerSlot? get previousPrayer {
    if (today == null || yesterday == null) return null;
    return _calculator.previousSalah(
      now: now,
      today: today!,
      yesterday: yesterday!,
    );
  }

  Duration get countdown {
    final next = nextPrayer;
    if (next == null) return Duration.zero;
    return next.time.difference(now);
  }

  Dua get featuredDua => duaOfTheDay(now);

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      settings = await _store.load();
    } catch (_) {
      settings = AppSettings.defaults;
    }
    _startTicker();
    _recalculate();
    loading = false;
    notifyListeners();
    await refreshLocation(requestPermission: settings.useGps);
  }

  Future<void> loadWithoutLocation() async {
    settings = AppSettings.defaults;
    location = LocationService.fallback;
    _startTicker();
    _recalculate();
    loading = false;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      now = DateTime.now();
      final next = nextPrayer;
      if (next != null && !next.time.isAfter(now)) {
        _recalculate();
        _syncNotifications();
      }
      notifyListeners();
    });
  }

  Future<void> refreshLocation({bool requestPermission = true}) async {
    locating = true;
    errorMessage = null;
    notifyListeners();

    AppLocation? gps;
    if (requestPermission && settings.useGps) {
      try {
        gps = await _locationService.fromGps();
      } catch (error) {
        errorMessage = 'Location could not be read. Choose a city instead.';
        debugPrint('$error');
      }
    }

    location = _locationService.resolve(
      useGps: settings.useGps,
      saved: settings.savedLocation,
      gps: gps,
    );
    settings = settings.copyWith(savedLocation: location);
    await _store.save(settings);
    _recalculate();
    await _syncNotifications();
    locating = false;
    notifyListeners();
  }

  Future<void> useGps() async {
    settings = settings.copyWith(useGps: true);
    await _store.save(settings);
    await refreshLocation();
  }

  Future<void> selectCity(City city) async {
    final chosen = _locationService.fromCity(city);
    settings = settings.copyWith(useGps: false, savedLocation: chosen);
    location = chosen;
    await _store.save(settings);
    _recalculate();
    await _syncNotifications();
    notifyListeners();
  }

  Future<void> setMethod(CalcMethod method) async {
    settings = settings.copyWith(method: method);
    await _persistAndRecalculate();
  }

  Future<void> setMadhab(MadhabChoice madhab) async {
    settings = settings.copyWith(madhab: madhab);
    await _persistAndRecalculate();
  }

  Future<void> setNotifications(bool enabled) async {
    settings = settings.copyWith(notificationsEnabled: enabled);
    await _store.save(settings);
    await _syncNotifications();
    notifyListeners();
  }

  Future<void> setThemePreference(ThemePreference preference) async {
    settings = settings.copyWith(themePreference: preference);
    await _store.save(settings);
    notifyListeners();
  }

  ThemeMode get themeMode => switch (settings.themePreference) {
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
    ThemePreference.system => ThemeMode.system,
  };

  Future<void> _persistAndRecalculate() async {
    await _store.save(settings);
    _recalculate();
    await _syncNotifications();
    notifyListeners();
  }

  void _recalculate() {
    now = DateTime.now();
    today = _calculator.forDate(
      location: location,
      date: now,
      method: settings.method,
      madhab: settings.madhab,
    );
    tomorrow = _calculator.forDate(
      location: location,
      date: now.add(const Duration(days: 1)),
      method: settings.method,
      madhab: settings.madhab,
    );
    yesterday = _calculator.forDate(
      location: location,
      date: now.subtract(const Duration(days: 1)),
      method: settings.method,
      madhab: settings.madhab,
    );
  }

  Future<void> _syncNotifications() async {
    if (today == null || tomorrow == null) return;
    await _notifications.syncSchedule(
      enabled: settings.notificationsEnabled,
      today: today!,
      tomorrow: tomorrow!,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
