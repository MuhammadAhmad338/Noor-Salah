import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../data/models.dart';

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
        SliverToBoxAdapter(child: _HeroHeader(appLocation: app.location.label)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          sliver: SliverList.list(
            children: [
              if (app.errorMessage != null) ...[
                _Notice(text: app.errorMessage!),
                const SizedBox(height: 16),
              ],
              if (next != null && previous != null)
                _CountdownCard(
                  next: next,
                  previous: previous,
                  now: app.now,
                  countdown: app.countdown,
                )
              else
                const _SkeletonCard(),
              const SizedBox(height: 20),
              Text(
                'Today’s prayers',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (today != null)
                _PrayerPreview(
                  slots: today.salahSlots,
                  next: next,
                  now: app.now,
                )
              else
                const _SkeletonCard(height: 180),
              const SizedBox(height: 20),
              _DuaCard(dua: app.featuredDua),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.appLocation});

  final String appLocation;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.forest, AppColors.emerald],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.goldSoft),
                    ),
                    child: const Icon(
                      Icons.brightness_2_rounded,
                      color: AppColors.goldSoft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Noor Salah',
                          style: TextStyle(
                            fontFamily: AppTheme.font,
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'نور صلاح',
                          style: TextStyle(
                            fontFamily: AppTheme.arabicFont,
                            color: AppColors.goldSoft,
                            fontSize: 16,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                dateFormat.format(DateTime.now()),
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatHijri(),
                style: TextStyle(
                  fontFamily: AppTheme.font,
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: AppColors.goldSoft,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        appLocation,
                        style: const TextStyle(
                          fontFamily: AppTheme.font,
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
    final progress = progressBetween(previous.time, next.time, now);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A5A43), Color(0xFF0F3B2E)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330C3328),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Next prayer',
            style: TextStyle(
              fontFamily: AppTheme.font,
              color: AppColors.goldSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                next.id.english,
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  next.id.arabic,
                  style: const TextStyle(
                    fontFamily: AppTheme.arabicFont,
                    color: AppColors.goldSoft,
                    fontSize: 24,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                timeFormat.format(next.time),
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            formatCountdown(countdown),
            style: const TextStyle(
              fontFamily: AppTheme.font,
              color: AppColors.gold,
              fontSize: 40,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white24,
              color: AppColors.gold,
            ),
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < slots.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _MiniPrayerRow(
              slot: slots[i],
              isNext: next?.id == slots[i].id,
              passed: !slots[i].time.isAfter(now) && next?.id != slots[i].id,
            ),
          ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isNext
                  ? AppColors.gold
                  : passed
                  ? AppColors.sage
                  : AppColors.line,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              slot.id.english,
              style: TextStyle(
                fontFamily: AppTheme.font,
                fontWeight: FontWeight.w600,
                color: passed ? AppColors.muted : AppColors.ink,
              ),
            ),
          ),
          if (isNext)
            Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.goldSoft.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Text(
                'Next',
                style: TextStyle(
                  fontFamily: AppTheme.font,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
            ),
          Text(
            timeFormat.format(slot.time),
            style: TextStyle(
              fontFamily: AppTheme.font,
              fontWeight: FontWeight.w600,
              color: isNext ? AppColors.emerald : AppColors.ink,
            ),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dua of the day',
            style: TextStyle(
              fontFamily: AppTheme.font,
              color: AppColors.emerald,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(dua.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          Text(
            dua.arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontFamily: AppTheme.arabicFont,
              fontSize: 26,
              height: 1.7,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            dua.translation,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.ink, height: 1.5),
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: AppTheme.font,
          color: AppColors.forest,
        ),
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
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(24),
      ),
    );
  }
}
