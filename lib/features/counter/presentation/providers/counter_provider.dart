import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/repositories/counter_repository.dart';
import '../../domain/entities/counter.dart';
import 'settings_provider.dart';

enum MathOperator { add, subtract, multiply, divide }

final counterRepositoryProvider = Provider((ref) => CounterRepository());

final counterProvider = AsyncNotifierProvider<CounterNotifier, List<Counter>>(() {
  return CounterNotifier();
});

final historyProvider = AsyncNotifierProvider<HistoryNotifier, List<CounterLog>>(() {
  return HistoryNotifier();
});

class CounterNotifier extends AsyncNotifier<List<Counter>> {
  @override
  Future<List<Counter>> build() async {
    return ref.read(counterRepositoryProvider).getCounters();
  }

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

    await ref.read(counterRepositoryProvider).saveCounters(newList);
    await ref.read(historyProvider.notifier).addLog(id, oldCounter.value, newValue);

    if (ref.read(settingsProvider).hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
  }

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

  Future<void> updateStepValue(String id, double step) async {
    final currentList = state.value ?? [];
    final index = currentList.indexWhere((c) => c.id == id);
    if (index == -1) return;

    final newList = [...currentList];
    newList[index] = newList[index].copyWith(stepValue: step);
    state = AsyncData(newList);

    await ref.read(counterRepositoryProvider).saveCounters(newList);
  }

  Future<void> increment(String id) {
    final currentList = state.value ?? [];
    final counter = currentList.firstWhere((c) => c.id == id);
    return performOperation(id, MathOperator.add, counter.stepValue);
  }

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

  Future<void> deleteCounter(String id) async {
    final currentList = state.value ?? [];
    final newList = currentList.where((c) => c.id != id).toList();
    state = AsyncData(newList);
    await ref.read(counterRepositoryProvider).saveCounters(newList);
  }
}

class HistoryNotifier extends AsyncNotifier<List<CounterLog>> {
  @override
  Future<List<CounterLog>> build() async {
    return ref.read(counterRepositoryProvider).getHistory();
  }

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
