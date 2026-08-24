import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final double auraIntensity;
  final double blurDepth;
  final bool hapticsEnabled;
  final bool snapToInteger;
  final bool gestureMathEnabled;

  SettingsState({
    this.auraIntensity = 0.3,
    this.blurDepth = 18.0,
    this.hapticsEnabled = true,
    this.snapToInteger = true,
    this.gestureMathEnabled = true,
  });

  SettingsState copyWith({
    double? auraIntensity,
    double? blurDepth,
    bool? hapticsEnabled,
    bool? snapToInteger,
    bool? gestureMathEnabled,
  }) {
    return SettingsState(
      auraIntensity: auraIntensity ?? this.auraIntensity,
      blurDepth: blurDepth ?? this.blurDepth,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      snapToInteger: snapToInteger ?? this.snapToInteger,
      gestureMathEnabled: gestureMathEnabled ?? this.gestureMathEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'auraIntensity': auraIntensity,
      'blurDepth': blurDepth,
      'hapticsEnabled': hapticsEnabled,
      'snapToInteger': snapToInteger,
      'gestureMathEnabled': gestureMathEnabled,
    };
  }

  factory SettingsState.fromMap(Map<String, dynamic> map) {
    return SettingsState(
      auraIntensity: map['auraIntensity'] ?? 0.3,
      blurDepth: map['blurDepth'] ?? 18.0,
      hapticsEnabled: map['hapticsEnabled'] ?? true,
      snapToInteger: map['snapToInteger'] ?? true,
      gestureMathEnabled: map['gestureMathEnabled'] ?? true,
    );
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(() {
  return SettingsNotifier();
});

class SettingsNotifier extends Notifier<SettingsState> {
  static const _key = 'app_settings';

  @override
  SettingsState build() {
    _loadSettings();
    return SettingsState();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data != null) {
      state = SettingsState.fromMap(json.decode(data));
    }
  }

  Future<void> updateAura(double value) async {
    state = state.copyWith(auraIntensity: value);
    await _save();
  }

  Future<void> updateBlur(double value) async {
    state = state.copyWith(blurDepth: value);
    await _save();
  }

  Future<void> toggleHaptics(bool value) async {
    state = state.copyWith(hapticsEnabled: value);
    await _save();
  }

  Future<void> toggleSnap(bool value) async {
    state = state.copyWith(snapToInteger: value);
    await _save();
  }

  Future<void> toggleGestures(bool value) async {
    state = state.copyWith(gestureMathEnabled: value);
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(state.toMap()));
  }
}
