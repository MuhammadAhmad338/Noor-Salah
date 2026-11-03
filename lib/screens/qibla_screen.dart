import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';

import '../app.dart';
import '../core/theme.dart';
import '../widgets/qibla_compass.dart';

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
    _support = FlutterQiblah.androidDeviceSensorSupport();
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
              Text('Qibla', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'From ${app.location.label}, Kaaba is ${bearing.toStringAsFixed(0)}° from north.',
                style: Theme.of(context).textTheme.bodyMedium,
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

class _LiveQibla extends StatelessWidget {
  const _LiveQibla({required this.fallbackBearing});

  final double fallbackBearing;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _StaticQibla(bearing: fallbackBearing);
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!;
        final compass = QiblaCompass(
          heading: data.direction,
          qibla: data.qiblah,
        );

        return Column(
          children: [
            compass,
            const SizedBox(height: 24),
            Text(
              compass.facingQibla
                  ? 'You are facing the Qibla'
                  : 'Turn until the gold marker points up',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.font,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: compass.facingQibla ? AppColors.emerald : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Heading ${data.direction.toStringAsFixed(0)}°  ·  Qibla ${data.qiblah.toStringAsFixed(0)}°',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      },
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
            color: AppColors.parchment,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gold),
          ),
          child: Text(
            '${bearing.toStringAsFixed(0)}° from North',
            style: const TextStyle(
              fontFamily: AppTheme.font,
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: AppColors.forest,
            ),
          ),
        ),
      ],
    );
  }
}
