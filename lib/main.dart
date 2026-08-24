import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:persistent_counter/core/theme/app_theme.dart';
import 'package:persistent_counter/core/widgets/adaptive_scaffold.dart';
import 'package:persistent_counter/features/counter/presentation/providers/counter_provider.dart';
import 'package:persistent_counter/features/counter/presentation/providers/settings_provider.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/glass_panel.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/history_view.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/math_orbiter.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/settings_view.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/number_pad_dialog.dart';
import 'package:persistent_counter/features/splash/presentation/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: PersistentCounterApp(),
    ),
  );
}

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

class CounterAppContainer extends StatefulWidget {
  const CounterAppContainer({super.key});

  @override
  State<CounterAppContainer> createState() => _CounterAppContainerState();
}

class _CounterAppContainerState extends State<CounterAppContainer> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      selectedIndex: _selectedIndex,
      onSelectedIndexChange: (index) => setState(() => _selectedIndex = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.timer_outlined),
          selectedIcon: Icon(Icons.timer),
          label: 'Counters',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_outlined),
          selectedIcon: Icon(Icons.history),
          label: 'History',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
      body: Stack(
        children: [
          const _SpatialBackground(),
          IndexedStack(
            index: _selectedIndex,
            children: const [
              CounterScreen(),
              HistoryView(),
              SettingsView(),
            ],
          ),
        ],
      ),
    );
  }
}

class CounterScreen extends ConsumerStatefulWidget {
  const CounterScreen({super.key});

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _onGravitySwipe(DragEndDetails details) {
    if (!ref.read(settingsProvider).gestureMathEnabled) return;
    
    final counters = ref.read(counterProvider).value ?? [];
    if (counters.isEmpty || _currentPage >= counters.length) return;
    
    final id = counters[_currentPage].id;
    final velocity = details.primaryVelocity ?? 0;

    if (velocity < -100) { // Swipe Up
      ref.read(counterProvider.notifier).performOperation(id, MathOperator.multiply, 2.0);
    } else if (velocity > 100) { // Swipe Down
      ref.read(counterProvider.notifier).performOperation(id, MathOperator.divide, 2.0);
    }
  }

  void _showNumberPad(BuildContext context, String id, double currentValue) {
    showDialog(
      context: context,
      builder: (context) => NumberPadDialog(
        initialValue: currentValue,
        onConfirm: (val) => ref.read(counterProvider.notifier).setValue(id, val),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final countersAsync = ref.watch(counterProvider);
    final theme = Theme.of(context);

    return countersAsync.when(
      data: (counters) {
        if (counters.isEmpty) {
          return Center(
            child: ElevatedButton.icon(
              onPressed: () => _showAddCounterDialog(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('CREATE FIRST'),
            ),
          );
        }

        final currentCounter = counters[_currentPage];

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: counters.length,
                itemBuilder: (context, index) {
                  final counter = counters[index];
                  return Center(
                    child: GestureDetector(
                      onVerticalDragEnd: _onGravitySwipe,
                      onTap: () => _showNumberPad(context, counter.id, counter.value),
                      child: GlassPanel(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                counter.name.toUpperCase(),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  letterSpacing: 4,
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                counter.value % 1 == 0 
                                    ? counter.value.toInt().toString() 
                                    : counter.value.toStringAsFixed(2),
                                style: theme.textTheme.displayLarge?.copyWith(
                                  fontSize: 100,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Color(counter.colorHex).withValues(alpha: 0.5),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ).animate(key: ValueKey('${counter.id}_${counter.value}'))
                             .scale(duration: 400.ms, curve: Curves.elasticOut),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              // Vertical Step Slider
              Positioned(
                left: 0,
                top: 100,
                bottom: 100,
                width: 60,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'STEP', 
                      style: TextStyle(
                        color: Colors.white38, 
                        fontSize: 10, 
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      )
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Slider(
                          value: currentCounter.stepValue,
                          min: 1.0,
                          max: 100.0,
                          divisions: 99,
                          label: currentCounter.stepValue.toInt().toString(),
                          activeColor: Color(currentCounter.colorHex),
                          onChanged: (val) => ref.read(counterProvider.notifier).updateStepValue(currentCounter.id, val),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: Stack(
            alignment: Alignment.bottomRight,
            children: [
              Positioned(
                bottom: 80,
                right: 0,
                child: FloatingActionButton.small(
                  heroTag: 'add_btn',
                  onPressed: () => _showAddCounterDialog(context, ref),
                  child: const Icon(Icons.add),
                ),
              ),
              MathOrbiter(
                onOpSelected: (op) {
                  if (counters.isNotEmpty) {
                    ref.read(counterProvider.notifier).performOperation(
                      currentCounter.id,
                      op,
                      currentCounter.stepValue,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  void _showAddCounterDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    int selectedColor = 0xFF9C27B0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Counter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ColorOption(color: 0xFF9C27B0, onSelect: (c) => selectedColor = c),
                _ColorOption(color: 0xFF2196F3, onSelect: (c) => selectedColor = c),
                _ColorOption(color: 0xFF4CAF50, onSelect: (c) => selectedColor = c),
                _ColorOption(color: 0xFFFF9800, onSelect: (c) => selectedColor = c),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                ref.read(counterProvider.notifier).addCounter(nameController.text, selectedColor);
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({required this.color, required this.onSelect});
  final int color;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelect(color),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Color(color),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}

class _SpatialBackground extends ConsumerWidget {
  const _SpatialBackground();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.5,
          colors: [
            Color(0xFF1A1A2E),
            Colors.black,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -100,
            left: -100,
            child: _BlurryOrb(
              color: Colors.deepPurple.withValues(alpha: settings.auraIntensity), 
              size: 400
            ),
          ),
          Positioned(
            bottom: -150,
            right: -50,
            child: _BlurryOrb(
              color: Colors.blue.withValues(alpha: settings.auraIntensity * 0.6), 
              size: 500
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurryOrb extends StatelessWidget {
  const _BlurryOrb({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    ).animate(onPlay: (controller) => controller.repeat(reverse: true))
     .move(duration: 10.seconds, begin: const Offset(-20, -20), end: const Offset(20, 20));
  }
}
