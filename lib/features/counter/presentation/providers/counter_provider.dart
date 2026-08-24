import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/counter_repository.dart';

final counterRepositoryProvider = Provider((ref) => CounterRepository());

final counterProvider = AsyncNotifierProvider<CounterNotifier, int>(() {
  return CounterNotifier();
});

class CounterNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    return ref.read(counterRepositoryProvider).getCounter();
  }

  Future<void> increment() async {
    final currentValue = state.value ?? 0;
    state = .data(currentValue + 1);
    await ref.read(counterRepositoryProvider).saveCounter(currentValue + 1);
  }

  Future<void> reset() async {
    state = .data(0);
    await ref.read(counterRepositoryProvider).saveCounter(0);
  }
}
