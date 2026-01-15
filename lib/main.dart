import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/core/theme/theme_provider.dart';
import 'package:measure_me/core/router/app_router.dart';

void main() {
  runApp(const ProviderScope(child: MeasureMeApp()));
}

class MeasureMeApp extends ConsumerWidget {
  const MeasureMeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    
    return MaterialApp.router(
      title: 'Measure.me',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // Standard Light
      darkTheme: AppTheme.darkTheme, // Standard Dark
      themeMode: themeMode, // Controls the toggle
      routerConfig: router,
    );
  }
}