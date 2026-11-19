import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'models.dart';

class LocationService {
  static const fallback = AppLocation(
    latitude: 21.3891,
    longitude: 39.8579,
    label: 'Makkah, Saudi Arabia',
    cityId: 'makkah',
  );

  Future<AppLocation?> fromGps() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 5),
        ),
      ).timeout(const Duration(seconds: 6));

      var label = 'Current location';
      try {
        final places = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (places.isNotEmpty) {
          final place = places.first;
          final parts = [
            place.locality,
            place.subAdministrativeArea,
            place.country,
          ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
          if (parts.isNotEmpty) {
            label = parts.take(2).join(', ');
          }
        }
      } catch (_) {}

      return AppLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        label: label,
        fromGps: true,
      );
    } catch (e) {
      // Handle timeout and other errors gracefully
      return null;
    }
  }

  AppLocation fromCity(City city) {
    return AppLocation(
      latitude: city.latitude,
      longitude: city.longitude,
      label: city.label,
      cityId: city.id,
    );
  }

  AppLocation resolve({
    required bool useGps,
    AppLocation? saved,
    AppLocation? gps,
  }) {
    if (useGps && gps != null) return gps;
    if (saved != null) return saved;
    return fallback;
  }
}
