import 'models.dart';

const cities = <City>[
  City(
    id: 'makkah',
    name: 'Makkah',
    country: 'Saudi Arabia',
    latitude: 21.3891,
    longitude: 39.8579,
  ),
  City(
    id: 'madinah',
    name: 'Madinah',
    country: 'Saudi Arabia',
    latitude: 24.5247,
    longitude: 39.5692,
  ),
  City(
    id: 'riyadh',
    name: 'Riyadh',
    country: 'Saudi Arabia',
    latitude: 24.7136,
    longitude: 46.6753,
  ),
  City(
    id: 'dubai',
    name: 'Dubai',
    country: 'UAE',
    latitude: 25.2048,
    longitude: 55.2708,
  ),
  City(
    id: 'abu_dhabi',
    name: 'Abu Dhabi',
    country: 'UAE',
    latitude: 24.4539,
    longitude: 54.3773,
  ),
  City(
    id: 'doha',
    name: 'Doha',
    country: 'Qatar',
    latitude: 25.2854,
    longitude: 51.5310,
  ),
  City(
    id: 'kuwait',
    name: 'Kuwait City',
    country: 'Kuwait',
    latitude: 29.3759,
    longitude: 47.9774,
  ),
  City(
    id: 'karachi',
    name: 'Karachi',
    country: 'Pakistan',
    latitude: 24.8607,
    longitude: 67.0011,
  ),
  City(
    id: 'lahore',
    name: 'Lahore',
    country: 'Pakistan',
    latitude: 31.5204,
    longitude: 74.3587,
  ),
  City(
    id: 'islamabad',
    name: 'Islamabad',
    country: 'Pakistan',
    latitude: 33.6844,
    longitude: 73.0479,
  ),
  City(
    id: 'istanbul',
    name: 'Istanbul',
    country: 'Türkiye',
    latitude: 41.0082,
    longitude: 28.9784,
  ),
  City(
    id: 'cairo',
    name: 'Cairo',
    country: 'Egypt',
    latitude: 30.0444,
    longitude: 31.2357,
  ),
  City(
    id: 'casablanca',
    name: 'Casablanca',
    country: 'Morocco',
    latitude: 33.5731,
    longitude: -7.5898,
  ),
  City(
    id: 'jakarta',
    name: 'Jakarta',
    country: 'Indonesia',
    latitude: -6.2088,
    longitude: 106.8456,
  ),
  City(
    id: 'kuala_lumpur',
    name: 'Kuala Lumpur',
    country: 'Malaysia',
    latitude: 3.1390,
    longitude: 101.6869,
  ),
  City(
    id: 'dhaka',
    name: 'Dhaka',
    country: 'Bangladesh',
    latitude: 23.8103,
    longitude: 90.4125,
  ),
  City(
    id: 'london',
    name: 'London',
    country: 'United Kingdom',
    latitude: 51.5074,
    longitude: -0.1278,
  ),
  City(
    id: 'paris',
    name: 'Paris',
    country: 'France',
    latitude: 48.8566,
    longitude: 2.3522,
  ),
  City(
    id: 'new_york',
    name: 'New York',
    country: 'United States',
    latitude: 40.7128,
    longitude: -74.0060,
  ),
  City(
    id: 'toronto',
    name: 'Toronto',
    country: 'Canada',
    latitude: 43.6532,
    longitude: -79.3832,
  ),
  City(
    id: 'singapore',
    name: 'Singapore',
    country: 'Singapore',
    latitude: 1.3521,
    longitude: 103.8198,
  ),
  City(
    id: 'sydney',
    name: 'Sydney',
    country: 'Australia',
    latitude: -33.8688,
    longitude: 151.2093,
  ),
];

City? cityById(String? id) {
  if (id == null) return null;
  for (final city in cities) {
    if (city.id == id) return city;
  }
  return null;
}
