import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:persistent_counter/core/theme/app_theme.dart';
import 'package:persistent_counter/features/counter/presentation/providers/counter_provider.dart';
import 'package:persistent_counter/features/counter/presentation/screens/counter_screen.dart';
import 'package:persistent_counter/features/splash/presentation/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Pre-initialize repository for persistence
  final container = ProviderContainer();
  await container.read(counterRepositoryProvider).init();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const PersistentCounterApp(),
    ),
  );
}

/// The root widget of the Spatial Counter 2026 application.
/// 
/// Sets up the global theme and initial navigation to the [SplashScreen].
class PersistentCounterApp extends StatelessWidget {
  const PersistentCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spatial Counter 2026',
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
