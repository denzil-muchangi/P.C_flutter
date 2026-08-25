import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import 'glass_panel.dart';

/// A view for configuring the application's spatial and behavioral settings.
/// 
/// Allows users to tune:
/// - Visuals: Aura intensity and glass blur depth.
/// - Behavior: Tactile haptics, gravity gestures, and integer snapping.
/// All settings are managed via [settingsProvider].
class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'SPATIAL SETTINGS',
          style: theme.textTheme.headlineSmall?.copyWith(
            letterSpacing: 4,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 32),
        
        _buildSection(
          'VISUALS',
          [
            _buildSlider(
              'Aura Intensity',
              settings.auraIntensity,
              (v) => ref.read(settingsProvider.notifier).updateAura(v),
            ),
            _buildSlider(
              'Glass Blur',
              settings.blurDepth / 40.0, // Normalize for slider (0.0 to 1.0)
              (v) => ref.read(settingsProvider.notifier).updateBlur(v * 40.0),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        _buildSection(
          'BEHAVIOR',
          [
            _buildSwitch(
              'Tactile Haptics',
              'Physical feedback on every tap',
              settings.hapticsEnabled,
              (v) => ref.read(settingsProvider.notifier).toggleHaptics(v),
            ),
            _buildSwitch(
              'Gravity Gestures',
              'Swipe counter for quick math',
              settings.gestureMathEnabled,
              (v) => ref.read(settingsProvider.notifier).toggleGestures(v),
            ),
            _buildSwitch(
              'Snap to Integer',
              'Round decimals automatically',
              settings.snapToInteger,
              (v) => ref.read(settingsProvider.notifier).toggleSnap(v),
            ),
          ],
        ),
      ],
    );
  }

  /// Helper to build a labeled section with a [GlassPanel] background.
  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(title, style: const TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold)),
        ),
        GlassPanel(
          padding: const EdgeInsets.all(16),
          child: Column(children: children),
        ),
      ],
    );
  }

  /// Helper to build a labeled slider.
  Widget _buildSlider(String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        Slider(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.deepPurple,
        ),
      ],
    );
  }

  /// Helper to build a labeled switch with a subtitle.
  Widget _buildSwitch(String label, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: Colors.deepPurpleAccent,
      ),
    );
  }
}
