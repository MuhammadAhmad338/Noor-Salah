// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../app.dart';
import '../core/app_palette.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final next = app.nextPrayer;
    final previous = app.previousPrayer;
    final today = app.today;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Hero(
            location: app.location.label,
            fromGps: app.location.fromGps,
            now: app.now,
            card: next != null && previous != null
                ? _CountdownCard(
                    next: next,
                    previous: previous,
                    now: app.now,
                    countdown: app.countdown,
                  )
                : const _SkeletonCard(height: 210),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          sliver: SliverList.list(
            children: [
              if (app.errorMessage != null) ...[
                _Notice(text: app.errorMessage!),
                const SizedBox(height: 20),
              ],
              _SectionTitle(
                title: 'Today’s prayers',
                trailing: today == null
                    ? null
                    : '${_completed(today.salahSlots, next)} of 5 passed',
              ),
              const SizedBox(height: 12),
              if (today != null)
                _PrayerPreview(slots: today.salahSlots, next: next, now: app.now)
              else
                const _SkeletonCard(height: 300),
              const SizedBox(height: 28),
              const _SectionTitle(title: 'Dua of the day'),
              const SizedBox(height: 12),
              _DuaCard(dua: app.featuredDua),
            ],
          ),
        ),
      ],
    );
  }

  static int _completed(List<PrayerSlot> slots, PrayerSlot? next) {
    final nextIndex = slots.indexWhere((s) => s.id == next?.id);
    return nextIndex < 0 ? slots.length : nextIndex;
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        if (trailing != null)
          Text(trailing!, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Gradient header with a faint star pattern. The countdown card overlaps its
/// bottom edge.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.location,
    required this.fromGps,
    required this.now,
    required this.card,
  });

  final String location;
  final bool fromGps;
  final DateTime now;
  final Widget card;

  static const _overlap = 64.0;

  @override
  Widget build(BuildContext context) {
    final white70 = Colors.white.withValues(alpha: 0.72);
    return Stack(
      children: [
        Positioned.fill(
          bottom: _overlap,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.forest, AppColors.pine, AppColors.emerald],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
              child: CustomPaint(
                painter: StarPatternPainter(
                  color: AppColors.goldSoft.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'السَّلَامُ عَلَيْكُمْ',
                            style: TextStyle(
                              fontFamily: AppTheme.arabicFont,
                              fontSize: 15,
                              color: AppColors.goldSoft.withValues(alpha: 0.9),
                            ),
                          ),
                          Text(
                            greetingFor(now),
                            style: AppTheme.style(
                              size: 24,
                              weight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.4,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _DateBadge(now: now),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      fromGps
                          ? Icons.my_location_rounded
                          : Icons.location_on_rounded,
                      size: 15,
                      color: AppColors.goldSoft,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.style(
                          size: 13,
                          weight: FontWeight.w600,
                          color: white70,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                card,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final parts = formatHijri(now).split(' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            dateFormat.format(now),
            style: AppTheme.style(
              size: 12,
              weight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            parts.length >= 3 ? '${parts[0]} ${parts[1]} ${parts[2]}' : formatHijri(now),
            style: AppTheme.style(size: 11, color: AppColors.goldSoft),
          ),
        ],
      ),
    );
  }
}

class _CountdownCard extends StatelessWidget {
  const _CountdownCard({
    required this.next,
    required this.previous,
    required this.now,
    required this.countdown,
  });

  final PrayerSlot next;
  final PrayerSlot previous;
  final DateTime now;
  final Duration countdown;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final progress = progressBetween(previous.time, next.time, now);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
        boxShadow: cardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: next.id.icon, color: AppColors.gold, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT PRAYER',
                      style: AppTheme.style(
                        size: 10.5,
                        weight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: palette.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          next.id.english,
                          style: AppTheme.style(
                            size: 22,
                            weight: FontWeight.w700,
                            color: palette.ink,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          next.id.arabic,
                          style: TextStyle(
                            fontFamily: AppTheme.arabicFont,
                            color: palette.arabic,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Pill(
                label: timeFormat.format(next.time),
                icon: Icons.schedule_rounded,
                foreground: palette.accent,
                background: palette.accent.withValues(alpha: 0.12),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatCountdown(countdown),
                style: AppTheme.style(
                  size: 40,
                  weight: FontWeight.w700,
                  color: palette.ink,
                  letterSpacing: -0.5,
                  height: 1,
                ).copyWith(fontFeatures: tabular),
              ),
              const SizedBox(width: 8),
              Text('remaining', style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: palette.line,
                color: AppColors.gold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${previous.id.english} · ${timeFormat.format(previous.time)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Text(
                '${(progress * 100).round()}% of the way',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerPreview extends StatelessWidget {
  const _PrayerPreview({
    required this.slots,
    required this.next,
    required this.now,
  });

  final List<PrayerSlot> slots;
  final PrayerSlot? next;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        children: [
          for (final slot in slots)
            _MiniPrayerRow(
              slot: slot,
              isNext: next?.id == slot.id,
              passed: !slot.time.isAfter(now) && next?.id != slot.id,
            ),
        ],
      ),
    );
  }
}

class _MiniPrayerRow extends StatelessWidget {
  const _MiniPrayerRow({
    required this.slot,
    required this.isNext,
    required this.passed,
  });

  final PrayerSlot slot;
  final bool isNext;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = passed ? palette.muted : palette.ink;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isNext ? AppColors.gold.withValues(alpha: 0.12) : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconBadge(
            icon: slot.id.icon,
            size: 36,
            color: isNext
                ? AppColors.gold
                : passed
                ? palette.muted
                : palette.accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              slot.id.english,
              style: AppTheme.style(size: 15, weight: FontWeight.w600, color: fg),
            ),
          ),
          if (isNext) ...[
            Pill(
              label: 'Next',
              foreground: AppColors.forest,
              background: AppColors.goldSoft.withValues(alpha: 0.8),
            ),
            const SizedBox(width: 10),
          ] else if (passed) ...[
            Icon(Icons.check_circle_rounded, size: 16, color: AppColors.sage),
            const SizedBox(width: 10),
          ],
          Text(
            timeFormat.format(slot.time),
            style: AppTheme.style(
              size: 14,
              weight: FontWeight.w700,
              color: isNext ? AppColors.gold : fg,
            ).copyWith(fontFeatures: tabular),
          ),
        ],
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.dua});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(
                icon: Icons.auto_awesome_rounded,
                color: AppColors.gold,
                size: 34,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  dua.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: palette.cream,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              dua.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppTheme.arabicFont,
                fontSize: 22,
                height: 1.8,
                color: palette.arabic,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '“${dua.translation}”',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: palette.ink,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            dua.source,
            style: AppTheme.style(
              size: 12,
              weight: FontWeight.w600,
              color: palette.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: dark ? 0.16 : 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTheme.style(
                size: 13,
                height: 1.4,
                color: context.palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({this.height = 160});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(26),
        boxShadow: cardShadow(context),
      ),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.4),
      ),
    );
  }
}
