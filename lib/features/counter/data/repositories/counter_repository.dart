import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/counter.dart';

class CounterRepository {
  static const _countersKey = 'counters_list';
  static const _historyKey = 'counters_history';
  static const _oldSingleKey = 'counter_value';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _getPrefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Optional: Pre-initialize to avoid first-call latency
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<List<Counter>> getCounters() async {
    final prefs = await _getPrefs;
    
    // Migration logic
    final oldVal = prefs.getInt(_oldSingleKey);
    if (oldVal != null) {
      final initialCounter = Counter(
        id: 'initial',
        name: 'Main Counter',
        value: oldVal.toDouble(),
        colorHex: 0xFF9C27B0, // Deep Purple
        createdAt: DateTime.now(),
      );
      await saveCounters([initialCounter]);
      await prefs.remove(_oldSingleKey);
      return [initialCounter];
    }

    final data = prefs.getString(_countersKey);
    if (data == null) return [];
    
    final List decoded = json.decode(data);
    return decoded.map((e) => Counter.fromMap(e)).toList();
  }

  Future<void> saveCounters(List<Counter> counters) async {
    final prefs = await _getPrefs;
    final data = json.encode(counters.map((e) => e.toMap()).toList());
    await prefs.setString(_countersKey, data);
  }

  Future<List<CounterLog>> getHistory() async {
    final prefs = await _getPrefs;
    final data = prefs.getString(_historyKey);
    if (data == null) return [];
    
    final List decoded = json.decode(data);
    return decoded.map((e) => CounterLog.fromMap(e)).toList();
  }

  Future<void> saveHistory(List<CounterLog> logs) async {
    final prefs = await _getPrefs;
    // Keep only last 100 entries to stay lightweight
    final subset = logs.length > 100 ? logs.sublist(logs.length - 100) : logs;
    final data = json.encode(subset.map((e) => e.toMap()).toList());
    await prefs.setString(_historyKey, data);
  }
}
