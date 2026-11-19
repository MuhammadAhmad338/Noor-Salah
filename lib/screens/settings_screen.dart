import 'package:flutter/material.dart';

import '../app.dart';
import '../core/app_palette.dart';
import '../core/theme.dart';
import '../data/cities.dart';
import '../data/models.dart';
import '../widgets/ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final palette = context.palette;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const ScreenHeader(title: 'Settings', arabic: 'الإعدادات'),
          const SizedBox(height: 20),
          _Group(
            title: 'Appearance',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SegmentedButton<ThemePreference>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemePreference.system,
                      icon: Icon(Icons.brightness_auto_rounded, size: 18),
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemePreference.light,
                      icon: Icon(Icons.light_mode_rounded, size: 18),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemePreference.dark,
                      icon: Icon(Icons.dark_mode_rounded, size: 18),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {app.settings.themePreference},
                  onSelectionChanged: (s) => app.setThemePreference(s.first),
                  style: ButtonStyle(
                    textStyle: WidgetStatePropertyAll(
                      AppTheme.style(size: 13, weight: FontWeight.w600),
                    ),
                    side: WidgetStatePropertyAll(BorderSide(color: palette.line)),
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? AppColors.gold.withValues(alpha: 0.22)
                          : Colors.transparent,
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? palette.ink
                          : palette.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            title: 'Location',
            children: [
              _Row(
                icon: Icons.my_location_rounded,
                title: 'Use GPS',
                subtitle: app.location.label,
                trailing: Switch(
                  value: app.settings.useGps,
                  onChanged: (value) async {
                    if (value) {
                      await app.useGps();
                    } else if (context.mounted) {
                      _openCityPicker(context);
                    }
                  },
                ),
              ),
              _Row(
                icon: Icons.location_city_rounded,
                title: 'Choose a city',
                subtitle: 'Set your location manually',
                onTap: () => _openCityPicker(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            title: 'Prayer calculation',
            children: [
              _Row(
                icon: Icons.calculate_rounded,
                title: 'Calculation method',
                subtitle: app.settings.method.label,
                onTap: () => _pickEnum<CalcMethod>(
                  context,
                  title: 'Calculation method',
                  values: CalcMethod.values,
                  selected: app.settings.method,
                  label: (value) => value.label,
                  onSelect: app.setMethod,
                ),
              ),
              _Row(
                icon: Icons.light_mode_rounded,
                title: 'Asr madhab',
                subtitle: app.settings.madhab.label,
                onTap: () => _pickEnum<MadhabChoice>(
                  context,
                  title: 'Asr madhab',
                  values: MadhabChoice.values,
                  selected: app.settings.madhab,
                  label: (value) => value.label,
                  onSelect: app.setMadhab,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            title: 'Reminders',
            children: [
              _Row(
                icon: Icons.notifications_active_rounded,
                title: 'Prayer notifications',
                subtitle: 'Alert at Fajr, Dhuhr, Asr, Maghrib, and Isha',
                trailing: Switch(
                  value: app.settings.notificationsEnabled,
                  onChanged: app.setNotifications,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Center(
            child: Column(
              children: [
                Text(
                  'نور صلاح',
                  style: TextStyle(
                    fontFamily: AppTheme.arabicFont,
                    fontSize: 18,
                    color: palette.accent,
                  ),
                ),
                Text(
                  'Noor Salah · v1.0.0',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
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
      backgroundColor: context.palette.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _CityPicker(currentId: app.location.cityId),
    );
    if (selected != null) {
      await app.selectCity(selected);
    }
  }

  Future<void> _pickEnum<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required T selected,
    required String Function(T) label,
    required Future<void> Function(T) onSelect,
  }) async {
    final palette = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              children: [
                const SheetHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                for (final value in values)
                  _OptionTile(
                    label: label(value),
                    selected: value == selected,
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await onSelect(value);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? AppColors.gold.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTheme.style(
                      size: 15,
                      weight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: palette.ink,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle_rounded, color: AppColors.gold, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              IconBadge(icon: icon, size: 38),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.style(
                        size: 15,
                        weight: FontWeight.w600,
                        color: palette.ink,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.style(
                          size: 12,
                          color: palette.muted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Icon(Icons.chevron_right_rounded, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTheme.style(
              size: 11.5,
              weight: FontWeight.w700,
              letterSpacing: 1,
              color: palette.muted,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.line),
          ),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 52, color: palette.line),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CityPicker extends StatefulWidget {
  const _CityPicker({this.currentId});

  final String? currentId;

  @override
  State<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<_CityPicker> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final filtered = cities
        .where((city) => city.label.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          const SizedBox(height: 12),
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Choose a city',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: TextField(
              autofocus: false,
              onChanged: (value) => setState(() => query = value),
              style: AppTheme.style(size: 14, color: palette.ink),
              decoration: const InputDecoration(
                hintText: 'Search cities',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No cities found',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final city = filtered[index];
                      final selected = city.id == widget.currentId;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        tileColor: selected
                            ? AppColors.gold.withValues(alpha: 0.14)
                            : Colors.transparent,
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor: palette.accent.withValues(alpha: 0.12),
                          child: Text(
                            city.name.characters.first,
                            style: AppTheme.style(
                              size: 14,
                              weight: FontWeight.w700,
                              color: palette.accent,
                            ),
                          ),
                        ),
                        title: Text(city.name),
                        subtitle: Text(city.country),
                        trailing: selected
                            ? const Icon(Icons.check_circle_rounded, color: AppColors.gold)
                            : null,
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
