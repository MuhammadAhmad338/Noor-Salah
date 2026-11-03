import 'package:flutter/material.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/cities.dart';
import '../data/models.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          _PremiumCard(isPremium: app.settings.isPremium),
          const SizedBox(height: 16),
          _Group(
            title: 'Location',
            children: [
              Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use GPS'),
                  subtitle: Text(app.location.label),
                  value: app.settings.useGps,
                  onChanged: (value) async {
                    if (value) {
                      await app.useGps();
                    } else {
                      _openCityPicker(context);
                    }
                  },
                ),
              ),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_city_rounded),
                  title: const Text('Choose a city'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openCityPicker(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            title: 'Prayer calculation',
            children: [
              Material(
                color: Colors.transparent,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Calculation method'),
                  subtitle: Text(app.settings.method.label),
                  trailing: const Icon(Icons.expand_more_rounded),
                  onTap: () => _pickEnum<CalcMethod>(
                    context,
                    title: 'Calculation method',
                    values: CalcMethod.values,
                    label: (value) => value.label,
                    onSelect: app.setMethod,
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Asr madhab'),
                  subtitle: Text(app.settings.madhab.label),
                  trailing: const Icon(Icons.expand_more_rounded),
                  onTap: () => _pickEnum<MadhabChoice>(
                    context,
                    title: 'Asr madhab',
                    values: MadhabChoice.values,
                    label: (value) => value.label,
                    onSelect: app.setMadhab,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            title: 'Reminders',
            children: [
              Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Prayer notifications'),
                  subtitle: const Text(
                    'Alert at Fajr, Dhuhr, Asr, Maghrib, and Isha',
                  ),
                  value: app.settings.notificationsEnabled,
                  onChanged: app.setNotifications,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Prayer times are calculated on your device with the Adhan method. Replace the AdMob test IDs in Settings before publishing.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Future<void> _openCityPicker(BuildContext context) async {
    final app = AppScope.of(context);
    final selected = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.parchment,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _CityPicker(),
    );
    if (selected != null) {
      await app.selectCity(selected);
    }
  }

  Future<void> _pickEnum<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required String Function(T) label,
    required Future<void> Function(T) onSelect,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.parchment,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final value in values)
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    title: Text(label(value)),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await onSelect(value);
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontFamily: AppTheme.font,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.emerald,
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard({required this.isPremium});

  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF184E3C), Color(0xFF0C3328)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPremium ? 'Premium is active' : 'Go Premium',
            style: const TextStyle(
              fontFamily: AppTheme.font,
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Remove ads and keep prayer times plus duas fully offline.',
            style: TextStyle(
              fontFamily: AppTheme.font,
              color: AppColors.goldSoft,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.forest,
              textStyle: const TextStyle(
                fontFamily: AppTheme.font,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () => _confirmPremium(context, unlock: !isPremium),
            child: Text(isPremium ? 'Manage premium' : 'Unlock ad-free'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmPremium(
    BuildContext context, {
    required bool unlock,
  }) async {
    final app = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(unlock ? 'Unlock Premium?' : 'Turn off Premium?'),
          content: Text(
            unlock
                ? 'This development build stores premium on the device. Connect Google Play Billing with a real product ID before publishing.'
                : 'Ads will show again on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(unlock ? 'Unlock' : 'Turn off'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await app.setPremium(unlock);
    }
  }
}

class _CityPicker extends StatefulWidget {
  const _CityPicker();

  @override
  State<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<_CityPicker> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = cities
        .where((city) => city.label.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                hintText: 'Search cities',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.cream,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final city = filtered[index];
                return ListTile(
                  tileColor: Colors.transparent,
                  title: Text(city.name),
                  subtitle: Text(city.country),
                  onTap: () => Navigator.pop(context, city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
