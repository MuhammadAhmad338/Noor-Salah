import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/app_palette.dart';
import 'core/theme.dart';
import 'screens/overview_screen.dart';
import 'screens/shell.dart';
import 'screens/splash_screen.dart';
import 'state/app_controller.dart';

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}

class NoorSalahApp extends StatefulWidget {
  const NoorSalahApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<NoorSalahApp> createState() => _NoorSalahAppState();
}

class _NoorSalahAppState extends State<NoorSalahApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.controller.themeMode;
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final next = widget.controller.themeMode;
    if (next != _themeMode && mounted) {
      setState(() => _themeMode = next);
    }
  }

  void _applySystemChrome(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor:
            isDark ? AppPalette.dark.navBar : AppColors.parchment,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Noor Salah',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        builder: (context, child) {
          final systemDark =
              MediaQuery.platformBrightnessOf(context) == Brightness.dark;
          final isDark = switch (_themeMode) {
            ThemeMode.dark => true,
            ThemeMode.light => false,
            ThemeMode.system => systemDark,
          };
          _applySystemChrome(isDark ? Brightness.dark : Brightness.light);
          return child ?? const SizedBox.shrink();
        },
        home: const SplashScreen(),
        routes: {
          '/overview': (context) => const OverviewScreen(),
          '/main': (context) => const AppShell(),
        },
      ),
    );
  }
}
