import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:persistent_counter/core/widgets/adaptive_scaffold.dart';
import 'package:persistent_counter/features/counter/presentation/providers/counter_provider.dart';
import 'package:persistent_counter/features/counter/presentation/providers/settings_provider.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/glass_panel.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/history_view.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/math_orbiter.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/settings_view.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/number_pad_dialog.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/step_hologram.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/innovative_counter_value.dart';
import 'package:persistent_counter/features/counter/presentation/widgets/spatial_background.dart';

/// The main container for the counter application, providing navigation and the spatial background.
/// 
/// It manages the [AdaptiveScaffold] and switches between [CounterScreen], [HistoryView], and [SettingsView].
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
          const RepaintBoundary(child: SpatialBackground()),
          SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _selectedIndex,
              children: const [
                CounterScreen(),
                HistoryView(),
                SettingsView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The primary screen displaying holographic counters and interactions.
/// 
/// Features a [PageView] of counters, a [StepHologram] tuner, and a [MathOrbiter] FAB.
class CounterScreen extends ConsumerStatefulWidget {
  const CounterScreen({super.key});

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  /// Handles "Gravity gestures" for math operations based on vertical swipe direction.
  /// 
  /// Swipe Up triggers a multiplication by 2.
  /// Swipe Down triggers a division by 2.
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

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: counters.length,
                itemBuilder: (context, index) {
                  return Consumer(
                    builder: (context, ref, child) {
                      final counter = ref.watch(counterProvider.select((c) => c.value![index]));
                      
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
                                  child: InnovativeCounterValue(
                                    value: counter.value,
                                    color: Color(counter.colorHex),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              
              Positioned(
                left: -20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final currentCounter = ref.watch(counterProvider.select((c) => c.value![_currentPage]));
                      return RepaintBoundary(
                        child: StepHologram(
                          value: currentCounter.stepValue,
                          color: Color(currentCounter.colorHex),
                          onChanged: (val) => ref.read(counterProvider.notifier).updateStepValue(currentCounter.id, val),
                        ),
                      );
                    },
                  ),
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
              Consumer(
                builder: (context, ref, child) {
                  final currentCounter = ref.watch(counterProvider.select((c) => c.value![_currentPage]));
                  return MathOrbiter(
                    onOpSelected: (op) {
                      ref.read(counterProvider.notifier).performOperation(
                        currentCounter.id,
                        op,
                        currentCounter.stepValue,
                      );
                    },
                  );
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
