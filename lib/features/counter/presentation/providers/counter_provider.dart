import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/repositories/counter_repository.dart';
import '../../domain/entities/counter.dart';
import 'settings_provider.dart';

/// Supported math operations for counter manipulation.
enum MathOperator { add, subtract, multiply, divide }

/// Provider for the [CounterRepository] to handle local data persistence.
final counterRepositoryProvider = Provider((ref) => CounterRepository());

/// Main provider for the list of counters, utilizing [AsyncNotifier] for state management.
/// 
/// It handles fetching, adding, updating, and deleting counters while ensuring 
/// data is persisted to the repository.
final counterProvider = AsyncNotifierProvider<CounterNotifier, List<Counter>>(() {
  return CounterNotifier();
});

/// Provider for the history logs of counter changes.
final historyProvider = AsyncNotifierProvider<HistoryNotifier, List<CounterLog>>(() {
  return HistoryNotifier();
});

/// Notifier class that manages counter state and business logic.
class CounterNotifier extends AsyncNotifier<List<Counter>> {
  @override
  Future<List<Counter>> build() async {
    // Initial load from the repository
    return ref.read(counterRepositoryProvider).getCounters();
  }

  /// Adds a new counter with a unique ID and specified name/color.
  Future<void> addCounter(String name, int colorHex) async {
    final newCounter = Counter(
      id: const Uuid().v4(),
      name: name,
      colorHex: colorHex,
      createdAt: DateTime.now(),
    );
    final currentList = state.value ?? [];
    final newList = [...currentList, newCounter];
    state = AsyncData(newList);
    await ref.read(counterRepositoryProvider).saveCounters(newList);
  }

  /// Performs a math operation on a specific counter.
  /// 
  /// Includes logic for snapping to integers if enabled in settings and 
  /// triggers haptic feedback.
  Future<void> performOperation(String id, MathOperator op, double amount) async {
    final currentList = state.value ?? [];
    final index = currentList.indexWhere((c) => c.id == id);
    if (index == -1) return;

    final oldCounter = currentList[index];
    double newValue;

    switch (op) {
      case MathOperator.add:
        newValue = oldCounter.value + amount;
        break;
      case MathOperator.subtract:
        newValue = oldCounter.value - amount;
        break;
      case MathOperator.multiply:
        newValue = oldCounter.value * amount;
        break;
      case MathOperator.divide:
        newValue = amount != 0 ? oldCounter.value / amount : oldCounter.value;
        break;
    }

    if (ref.read(settingsProvider).snapToInteger) {
      newValue = newValue.roundToDouble();
    }

    final newCounter = oldCounter.copyWith(value: newValue);
    final newList = [...currentList];
    newList[index] = newCounter;
    state = AsyncData(newList);

    // Persist and log history
    await ref.read(counterRepositoryProvider).saveCounters(newList);
    await ref.read(historyProvider.notifier).addLog(id, oldCounter.value, newValue);

    if (ref.read(settingsProvider).hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  /// Directly sets the value of a counter, used for manual number pad input.
  Future<void> setValue(String id, double value) async {
    final currentList = state.value ?? [];
    final index = currentList.indexWhere((c) => c.id == id);
    if (index == -1) return;

    final oldCounter = currentList[index];
    final newCounter = oldCounter.copyWith(value: value);
    
    final newList = [...currentList];
    newList[index] = newCounter;
    state = AsyncData(newList);

    await ref.read(counterRepositoryProvider).saveCounters(newList);
    await ref.read(historyProvider.notifier).addLog(id, oldCounter.value, value);
    
    if (ref.read(settingsProvider).hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
  }

  /// Updates the step value used for incrementing/decrementing.
  Future<void> updateStepValue(String id, double step) async {
    final currentList = state.value ?? [];
    final index = currentList.indexWhere((c) => c.id == id);
    if (index == -1) return;

    final newList = [...currentList];
    newList[index] = newList[index].copyWith(stepValue: step);
    state = AsyncData(newList);

    await ref.read(counterRepositoryProvider).saveCounters(newList);
  }

  /// Shorthand for incrementing by the counter's current step value.
  Future<void> increment(String id) {
    final currentList = state.value ?? [];
    final counter = currentList.firstWhere((c) => c.id == id);
    return performOperation(id, MathOperator.add, counter.stepValue);
  }

  /// Resets a counter's value to zero.
  Future<void> reset(String id) async {
    final currentList = state.value ?? [];
    final index = currentList.indexWhere((c) => c.id == id);
    if (index != -1) {
      final oldCounter = currentList[index];
      final newCounter = oldCounter.copyWith(value: 0.0);
      
      final newList = [...currentList];
      newList[index] = newCounter;
      state = AsyncData(newList);
      
      await ref.read(counterRepositoryProvider).saveCounters(newList);
      await ref.read(historyProvider.notifier).addLog(id, oldCounter.value, 0.0);
      
      if (ref.read(settingsProvider).hapticsEnabled) {
        HapticFeedback.heavyImpact();
      }
    }
  }

  /// Deletes a counter from the list and storage.
  Future<void> deleteCounter(String id) async {
    final currentList = state.value ?? [];
    final newList = currentList.where((c) => c.id != id).toList();
    state = AsyncData(newList);
    await ref.read(counterRepositoryProvider).saveCounters(newList);
  }
}

/// Notifier class for managing history logs.
class HistoryNotifier extends AsyncNotifier<List<CounterLog>> {
  @override
  Future<List<CounterLog>> build() async {
    return ref.read(counterRepositoryProvider).getHistory();
  }

  /// Adds a new log entry to the history.
  Future<void> addLog(String counterId, double oldValue, double newValue) async {
    final log = CounterLog(
      id: const Uuid().v4(),
      counterId: counterId,
      oldValue: oldValue,
      newValue: newValue,
      timestamp: DateTime.now(),
    );
    final currentLogs = state.value ?? [];
    final newLogs = [...currentLogs, log];
    state = AsyncData(newLogs);
    await ref.read(counterRepositoryProvider).saveHistory(newLogs);
  }
}
