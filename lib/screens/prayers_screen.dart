import 'package:flutter/material.dart';

import '../app.dart';
import '../core/app_palette.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/ui.dart';

class PrayersScreen extends StatelessWidget {
  const PrayersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final today = app.today;
    final palette = context.palette;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          ScreenHeader(
            title: 'Prayer times',
            arabic: 'مواقيت',
            subtitle: '${dateFormat.format(app.now)} · ${formatHijri(app.now)}',
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                label: app.location.label,
                icon: Icons.location_on_rounded,
                foreground: palette.accent,
                background: palette.accent.withValues(alpha: 0.10),
              ),
              Pill(
                label: app.settings.method.label,
                icon: Icons.calculate_rounded,
                foreground: palette.muted,
                background: palette.card,
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (today == null)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            for (var i = 0; i < today.slots.length; i++)
              _TimelineRow(
                slot: today.slots[i],
                now: app.now,
                isNext: app.nextPrayer?.id == today.slots[i].id,
                passed:
                    !today.slots[i].time.isAfter(app.now) &&
                    app.nextPrayer?.id != today.slots[i].id,
                isFirst: i == 0,
                isLast: i == today.slots.length - 1,
              ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.slot,
    required this.now,
    required this.isNext,
    required this.passed,
    required this.isFirst,
    required this.isLast,
  });

  final PrayerSlot slot;
  final DateTime now;
  final bool isNext;
  final bool passed;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final lineColor = palette.line;
    final dotColor = isNext
        ? AppColors.gold
        : passed
        ? AppColors.sage
        : palette.muted.withValues(alpha: 0.4);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: isFirst ? Colors.transparent : lineColor,
                  ),
                ),
                Container(
                  width: isNext ? 14 : 10,
                  height: isNext ? 14 : 10,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    boxShadow: isNext
                        ? [
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.45),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : lineColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: _PrayerTile(
                slot: slot,
                now: now,
                isNext: isNext,
                passed: passed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerTile extends StatelessWidget {
  const _PrayerTile({
    required this.slot,
    required this.now,
    required this.isNext,
    required this.passed,
  });

  final PrayerSlot slot;
  final DateTime now;
  final bool isNext;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subdued = !slot.isSalah;

    final String status;
    if (isNext) {
      status = formatRelative(slot.time.difference(now));
    } else if (passed) {
      status = subdued ? 'Sunrise passed' : 'Passed';
    } else {
      status = subdued ? 'Not a prayer time' : formatRelative(slot.time.difference(now));
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: subdued ? 10 : 14),
      decoration: BoxDecoration(
        gradient: isNext
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.forest, AppColors.emerald],
              )
            : null,
        color: isNext ? null : (subdued ? Colors.transparent : palette.card),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isNext ? AppColors.gold.withValues(alpha: 0.6) : palette.line,
        ),
        boxShadow: isNext ? cardShadow(context) : null,
      ),
      child: Row(
        children: [
          IconBadge(
            icon: slot.id.icon,
            size: subdued ? 36 : 44,
            color: isNext
                ? AppColors.goldSoft
                : passed
                ? palette.muted
                : palette.accent,
            background: isNext ? Colors.white.withValues(alpha: 0.12) : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      slot.id.english,
                      maxLines: 1,
                      style: AppTheme.style(
                        size: subdued ? 14 : 16,
                        weight: FontWeight.w700,
                        color: isNext
                            ? Colors.white
                            : (passed ? palette.muted : palette.ink),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        slot.id.arabic,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                          fontFamily: AppTheme.arabicFont,
                          fontSize: 14,
                          color: isNext ? AppColors.goldSoft : palette.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  status,
                  style: AppTheme.style(
                    size: 12,
                    weight: isNext ? FontWeight.w600 : FontWeight.w400,
                    color: isNext
                        ? AppColors.goldSoft
                        : palette.muted,
                  ),
                ),
              ],
            ),
          ),
          if (passed && !subdued) ...[
            const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.sage),
            const SizedBox(width: 8),
          ],
          Text(
            timeFormat.format(slot.time),
            style: AppTheme.style(
              size: subdued ? 13 : 15,
              weight: FontWeight.w700,
              color: isNext
                  ? Colors.white
                  : (passed ? palette.muted : palette.ink),
            ).copyWith(fontFeatures: tabular),
          ),
        ],
      ),
    );
  }
}
