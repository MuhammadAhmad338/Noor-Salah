import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass_v2/flutter_compass_v2.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';

import '../app.dart';
import '../core/app_palette.dart';
import '../core/theme.dart';
import '../widgets/qibla_compass.dart';
import '../widgets/ui.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  Future<bool?>? _support;

  @override
  void initState() {
    super.initState();
    _support = FlutterQiblah.androidDeviceSensorSupport().timeout(
      const Duration(seconds: 3),
      onTimeout: () => true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final bearing = app.today?.qiblaDegrees ?? 0;

    return SafeArea(
      child: FutureBuilder<bool?>(
        future: _support,
        builder: (context, snapshot) {
          final supported = snapshot.data ?? true;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              ScreenHeader(
                title: 'Qibla',
                arabic: 'القبلة',
                subtitle: 'From ${app.location.label}, the Kaaba is ${bearing.toStringAsFixed(0)}° from north.',
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: context.palette.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: context.palette.line),
                ),
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.stay_current_portrait_rounded, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Hold your phone upward, screen facing you, for the exact direction.',
                        style: AppTheme.style(size: 14, height: 1.35, color: context.palette.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (!supported)
                _StaticQibla(bearing: bearing)
              else
                _LiveQibla(fallbackBearing: bearing),
            ],
          );
        },
      ),
    );
  }
}

class _LiveQibla extends StatefulWidget {
  const _LiveQibla({required this.fallbackBearing});

  final double fallbackBearing;

  @override
  State<_LiveQibla> createState() => _LiveQiblaState();
}

class _LiveQiblaState extends State<_LiveQibla> {
  StreamSubscription<CompassEvent>? _subscription;
  Timer? _timeout;
  double? _heading;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    final events = FlutterCompass.events;
    if (events == null) {
      _failed = true;
      return;
    }

    _timeout = Timer(const Duration(seconds: 4), () {
      if (!mounted || _heading != null) return;
      _subscription?.cancel();
      setState(() => _failed = true);
    });

    _subscription = events.listen(
      (event) {
        final heading = event.heading;
        if (heading == null || !mounted) return;
        _timeout?.cancel();
        setState(() => _heading = heading);
      },
      onError: (_) {
        if (!mounted) return;
        _timeout?.cancel();
        _subscription?.cancel();
        setState(() => _failed = true);
      },
    );
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heading = _heading;
    if (_failed || heading == null) {
      if (_failed) return _StaticQibla(bearing: widget.fallbackBearing);
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final compass = QiblaCompass(
      heading: heading,
      qibla: widget.fallbackBearing,
    );

    return Column(
      children: [
        compass,
        const SizedBox(height: 24),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: compass.facingQibla
                ? AppColors.gold.withValues(alpha: 0.18)
                : context.palette.card,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: compass.facingQibla ? AppColors.gold : context.palette.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                compass.facingQibla
                    ? Icons.check_circle_rounded
                    : Icons.screen_rotation_alt_rounded,
                size: 18,
                color: compass.facingQibla ? AppColors.gold : context.palette.muted,
              ),
              const SizedBox(width: 8),
              Text(
                compass.facingQibla
                    ? 'You are facing the Qibla'
                    : 'Turn until the gold marker points up',
                style: AppTheme.style(
                  size: 14,
                  weight: FontWeight.w700,
                  color: context.palette.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _Stat(label: 'Your heading', value: '${heading.toStringAsFixed(0)}°')),
            const SizedBox(width: 12),
            Expanded(child: _Stat(label: 'Qibla bearing', value: '${widget.fallbackBearing.toStringAsFixed(0)}°')),
          ],
        ),
      ],
    );
  }
}

class _StaticQibla extends StatelessWidget {
  const _StaticQibla({required this.bearing});

  final double bearing;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        QiblaCompass(heading: 0, qibla: bearing),
        const SizedBox(height: 20),
        Text(
          'Compass sensors are not available on this device. Use the bearing below with a physical compass.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: context.palette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gold),
          ),
          child: Text(
            '${bearing.toStringAsFixed(0)}° from North',
            style: AppTheme.style(
              size: 16,
              weight: FontWeight.w700,
              color: context.palette.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTheme.style(
              size: 20,
              weight: FontWeight.w700,
              color: palette.ink,
            ).copyWith(fontFeatures: tabular),
          ),
        ],
      ),
    );
  }
}
