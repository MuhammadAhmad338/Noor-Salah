import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../data/models.dart';

class PrayersScreen extends StatelessWidget {
  const PrayersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final today = app.today;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Prayer times',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${app.location.label} · ${app.settings.method.label}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          if (today == null)
            const Center(child: CircularProgressIndicator())
          else
            ...today.slots.map(
              (slot) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _PrayerTile(
                  slot: slot,
                  isNext: app.nextPrayer?.id == slot.id,
                  passed:
                      !slot.time.isAfter(app.now) &&
                      app.nextPrayer?.id != slot.id,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Times are calculated on-device, so they work offline. Adjust the method in Settings if they differ from your local mosque.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _PrayerTile extends StatelessWidget {
  const _PrayerTile({
    required this.slot,
    required this.isNext,
    required this.passed,
  });

  final PrayerSlot slot;
  final bool isNext;
  final bool passed;

  IconData get _icon => switch (slot.id) {
    PrayerId.fajr => Icons.nights_stay_rounded,
    PrayerId.sunrise => Icons.wb_twilight_rounded,
    PrayerId.dhuhr => Icons.wb_sunny_rounded,
    PrayerId.asr => Icons.light_mode_rounded,
    PrayerId.maghrib => Icons.wb_twilight_outlined,
    PrayerId.isha => Icons.dark_mode_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: isNext ? AppColors.forest : AppColors.parchment,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isNext ? AppColors.gold : AppColors.line,
          width: isNext ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isNext
                  ? AppColors.gold.withValues(alpha: 0.16)
                  : AppColors.cream,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _icon,
              color: isNext ? AppColors.goldSoft : AppColors.emerald,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.id.english,
                  style: TextStyle(
                    fontFamily: AppTheme.font,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isNext ? Colors.white : AppColors.ink,
                    decoration: passed ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  slot.id.arabic,
                  style: TextStyle(
                    fontFamily: AppTheme.arabicFont,
                    fontSize: 16,
                    color: isNext ? AppColors.goldSoft : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            timeFormat.format(slot.time),
            style: TextStyle(
              fontFamily: AppTheme.font,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isNext ? AppColors.goldSoft : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
