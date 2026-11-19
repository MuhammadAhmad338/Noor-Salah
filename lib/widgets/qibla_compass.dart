import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_palette.dart';
import '../core/theme.dart';

class QiblaCompass extends StatelessWidget {
  const QiblaCompass({
    super.key,
    required this.heading,
    required this.qibla,
    this.size = 280,
  });

  final double heading;
  final double qibla;
  final double size;

  bool get facingQibla {
    final delta = (qibla - heading) % 360;
    final smallest = delta > 180 ? 360 - delta : delta;
    return smallest < 8;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -heading * math.pi / 180,
            child: CustomPaint(
              size: Size.square(size),
              painter: _DialPainter(palette),
            ),
          ),
          Transform.rotate(
            angle: -(qibla - heading) * math.pi / 180,
            child: const _KaabaNeedle(),
          ),
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: facingQibla ? AppColors.gold : palette.card,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.forest, width: 2),
            ),
          ),
        ],
      ),
    );
  }
}

class _KaabaNeedle extends StatelessWidget {
  const _KaabaNeedle();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.mosque_rounded,
            color: AppColors.forest,
            size: 22,
          ),
        ),
        Container(width: 3, height: 86, color: AppColors.gold),
        const SizedBox(height: 86),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.palette);

  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final fill = Paint()..color = palette.card;
    final ring = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    final inner = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18;

    canvas.drawCircle(center, radius - 4, fill);
    canvas.drawCircle(center, radius - 14, inner);
    canvas.drawCircle(center, radius - 4, ring);

    final tick = Paint()
      ..strokeCap = StrokeCap.round
      ..color = palette.ink;

    for (var i = 0; i < 360; i += 5) {
      final major = i % 30 == 0;
      tick.strokeWidth = major ? 2.4 : 1;
      final angle = i * math.pi / 180;
      final outer = Offset(
        center.dx + math.sin(angle) * (radius - 22),
        center.dy - math.cos(angle) * (radius - 22),
      );
      final innerTick = Offset(
        center.dx + math.sin(angle) * (radius - (major ? 38 : 30)),
        center.dy - math.cos(angle) * (radius - (major ? 38 : 30)),
      );
      canvas.drawLine(innerTick, outer, tick);
    }

    const labels = {0: 'N', 90: 'E', 180: 'S', 270: 'W'};
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    labels.forEach((degree, label) {
      final angle = degree * math.pi / 180;
      textPainter.text = TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: AppTheme.font,
          fontWeight: FontWeight.w700,
          fontSize: label == 'N' ? 18 : 14,
          color: label == 'N' ? AppColors.gold : palette.ink,
        ),
      );
      textPainter.layout();
      final offset = Offset(
        center.dx + math.sin(angle) * (radius - 58) - textPainter.width / 2,
        center.dy - math.cos(angle) * (radius - 58) - textPainter.height / 2,
      );
      textPainter.paint(canvas, offset);
    });
  }

  @override
  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
