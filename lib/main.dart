import 'app.dart';
import 'dart:async';
import 'core/theme.dart';
import 'data/ads_service.dart';
import 'state/app_controller.dart';
import 'package:flutter/services.dart';
import 'data/notification_service.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.parchment,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final controller = AppController();
  runApp(NoorSalahApp(controller: controller));

  // Start services after the first frame so the splash can always appear.
  unawaited(_startBackground(controller));
}

Future<void> _startBackground(AppController controller) async {
  try {
    await AdsService.instance.init().timeout(const Duration(seconds: 4));
  } catch (_) {}
  try {
    await NotificationService.instance.init().timeout(
      const Duration(seconds: 6),
    );
  } catch (_) {}
  try {
    await controller.load();
  } catch (_) {
    await controller.loadWithoutLocation();
  }
}
