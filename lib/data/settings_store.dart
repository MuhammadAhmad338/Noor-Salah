import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class SettingsStore {
  static const _methodKey = 'method';
  static const _madhabKey = 'madhab';
  static const _notificationsKey = 'notifications';
  static const _gpsKey = 'use_gps';
  static const _latKey = 'lat';
  static const _lngKey = 'lng';
  static const _labelKey = 'label';
  static const _cityKey = 'city_id';
  static const _onboardingCompletedKey = 'onboarding_completed';
  static const _themeKey = 'theme_preference';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final methodName = prefs.getString(_methodKey);
    final madhabName = prefs.getString(_madhabKey);
    final lat = prefs.getDouble(_latKey);
    final lng = prefs.getDouble(_lngKey);
    final label = prefs.getString(_labelKey);

    AppLocation? saved;
    if (lat != null && lng != null && label != null) {
      saved = AppLocation(
        latitude: lat,
        longitude: lng,
        label: label,
        cityId: prefs.getString(_cityKey),
        fromGps: prefs.getBool(_gpsKey) ?? true,
      );
    }

    return AppSettings(
      method: CalcMethod.values.firstWhere(
        (value) => value.name == methodName,
        orElse: () => CalcMethod.mwl,
      ),
      madhab: MadhabChoice.values.firstWhere(
        (value) => value.name == madhabName,
        orElse: () => MadhabChoice.shafi,
      ),
      notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
      useGps: prefs.getBool(_gpsKey) ?? true,
      themePreference: ThemePreference.values.firstWhere(
        (value) => value.name == prefs.getString(_themeKey),
        orElse: () => ThemePreference.system,
      ),
      savedLocation: saved,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_methodKey, settings.method.name);
    await prefs.setString(_madhabKey, settings.madhab.name);
    await prefs.setBool(_notificationsKey, settings.notificationsEnabled);
    await prefs.setBool(_gpsKey, settings.useGps);
    await prefs.setString(_themeKey, settings.themePreference.name);

    final location = settings.savedLocation;
    if (location == null) {
      await prefs.remove(_latKey);
      await prefs.remove(_lngKey);
      await prefs.remove(_labelKey);
      await prefs.remove(_cityKey);
      return;
    }

    await prefs.setDouble(_latKey, location.latitude);
    await prefs.setDouble(_lngKey, location.longitude);
    await prefs.setString(_labelKey, location.label);
    if (location.cityId == null) {
      await prefs.remove(_cityKey);
    } else {
      await prefs.setString(_cityKey, location.cityId!);
    }
  }

  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompletedKey, completed);
  }
}
