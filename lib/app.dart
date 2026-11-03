import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'data/settings_store.dart';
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
  String _initialRoute = '/splash';
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final store = SettingsStore();
    final completed = await store.isOnboardingCompleted();
    setState(() {
      _initialRoute = completed ? '/main' : '/splash';
      _isLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return AppScope(
      controller: widget.controller,
      child: MaterialApp(
        title: 'Noor Salah',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: _initialRoute,
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/overview': (context) => const OverviewScreen(),
          '/main': (context) => const AppShell(),
        },
      ),
    );
  }
}
