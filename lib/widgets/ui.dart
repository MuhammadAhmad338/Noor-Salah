import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_palette.dart';
import '../core/theme.dart';
import '../data/models.dart';

/// Tabular figures keep countdowns and times from jittering as digits change.
const tabular = [FontFeature.tabularFigures()];

extension PrayerIdIcon on PrayerId {
  IconData get icon => switch (this) {
    PrayerId.fajr => Icons.nights_stay_rounded,
    PrayerId.sunrise => Icons.wb_twilight_rounded,
    PrayerId.dhuhr => Icons.wb_sunny_rounded,
    PrayerId.asr => Icons.light_mode_rounded,
    PrayerId.maghrib => Icons.wb_twilight_outlined,
    PrayerId.isha => Icons.dark_mode_rounded,
  };
}

/// Large page title used at the top of every tab.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.arabic,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? arabic;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: AppTheme.style(
                        size: 28,
                        weight: FontWeight.w700,
                        letterSpacing: -0.6,
                        color: palette.ink,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (arabic != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      arabic!,
                      style: TextStyle(
                        fontFamily: AppTheme.arabicFont,
                        fontSize: 18,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// A rounded, tinted square holding an icon.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color,
    this.background,
    this.size = 40,
  });

  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = color ?? palette.accent;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.52, color: fg),
    );
  }
}

/// Small pill label.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final IconData? icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTheme.style(
              size: 11,
              weight: FontWeight.w700,
              color: foreground,
            ).copyWith(fontFeatures: tabular),
          ),
        ],
      ),
    );
  }
}

/// Drag handle shown at the top of bottom sheets.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: context.palette.muted.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

/// Wraps a tappable child with a gentle scale-down on press and a haptic tick.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  var _down = false;

  void _set(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Soft card shadow used for elevated surfaces.
List<BoxShadow> cardShadow(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    BoxShadow(
      color: (dark ? Colors.black : AppColors.forest).withValues(
        alpha: dark ? 0.35 : 0.10,
      ),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
}

/// Faint tiled eight-point-star pattern, drawn over the hero gradient.
class StarPatternPainter extends CustomPainter {
  const StarPatternPainter({required this.color, this.cell = 44});

  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = cell * 0.32;
    for (var y = 0.0; y < size.height + cell; y += cell) {
      final offsetRow = ((y / cell).round().isOdd) ? cell / 2 : 0.0;
      for (var x = -cell; x < size.width + cell; x += cell) {
        final c = Offset(x + offsetRow, y);
        for (final rot in [0.0, math.pi / 4]) {
          final path = Path();
          for (var i = 0; i < 4; i++) {
            final a = rot + i * math.pi / 2 + math.pi / 4;
            final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
            i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
          }
          path.close();
          canvas.drawPath(path, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(StarPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.cell != cell;
}
