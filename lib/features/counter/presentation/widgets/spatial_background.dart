import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:persistent_counter/features/counter/presentation/providers/settings_provider.dart';

/// A spatial background widget that renders a futuristic aura.
/// 
/// Part of the "Spatial 2026" theme logic, it uses radial gradients and 
/// animated orbs to create a sense of depth and holographic atmosphere.
class SpatialBackground extends ConsumerWidget {
  const SpatialBackground({super.key});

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

/// An animated blurry orb that contributes to the spatial background aesthetic.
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
