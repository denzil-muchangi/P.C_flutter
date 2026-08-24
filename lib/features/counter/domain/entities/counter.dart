import 'dart:convert';

class Counter {
  final String id;
  final String name;
  final double value;
  final double? goal;
  final double stepValue;
  final int colorHex;
  final DateTime createdAt;

  Counter({
    required this.id,
    required this.name,
    this.value = 0.0,
    this.goal,
    this.stepValue = 1.0,
    required this.colorHex,
    required this.createdAt,
  });

  Counter copyWith({
    String? name,
    double? value,
    double? goal,
    double? stepValue,
    int? colorHex,
  }) {
    return Counter(
      id: id,
      name: name ?? this.name,
      value: value ?? this.value,
      goal: goal ?? this.goal,
      stepValue: stepValue ?? this.stepValue,
      colorHex: colorHex ?? this.colorHex,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'goal': goal,
      'stepValue': stepValue,
      'colorHex': colorHex,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Counter.fromMap(Map<String, dynamic> map) {
    return Counter(
      id: map['id'],
      name: map['name'],
      value: (map['value'] as num).toDouble(),
      goal: map['goal'] != null ? (map['goal'] as num).toDouble() : null,
      stepValue: map['stepValue'] != null ? (map['stepValue'] as num).toDouble() : 1.0,
      colorHex: map['colorHex'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Counter.fromJson(String source) => Counter.fromMap(json.decode(source));
}

class CounterLog {
  final String id;
  final String counterId;
  final double oldValue;
  final double newValue;
  final DateTime timestamp;

  CounterLog({
    required this.id,
    required this.counterId,
    required this.oldValue,
    required this.newValue,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'counterId': counterId,
      'oldValue': oldValue,
      'newValue': newValue,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CounterLog.fromMap(Map<String, dynamic> map) {
    return CounterLog(
      id: map['id'],
      counterId: map['counterId'],
      oldValue: (map['oldValue'] as num).toDouble(),
      newValue: (map['newValue'] as num).toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  String toJson() => json.encode(toMap());

  factory CounterLog.fromJson(String source) => CounterLog.fromMap(json.decode(source));
}
