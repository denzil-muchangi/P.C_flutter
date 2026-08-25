import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A futuristic display for the counter value with spatial effects.
/// 
/// This widget implements a "Spatial 2026" aesthetic through:
/// - Ghosting effects: A scaling shadow layer that fades out on change.
/// - Technical Readout: A hexadecimal memory address representation of the value.
/// - Scanning Energy Line: A moving gradient line that traverses the value.
/// - Animated Tap Indicator: Visual cue for interactivity.
class InnovativeCounterValue extends StatelessWidget {
  const InnovativeCounterValue({
    super.key,
    required this.value,
    required this.color,
  });

  /// The numeric value to display.
  final double value;
  /// The accent color used for effects and scanning lines.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final displayValue = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(2);

    return RepaintBoundary(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Shadow/Glow Layer (Ghosting effect)
          // Appears briefly when the value changes to simulate a holographic flicker.
          Text(
                displayValue,
                style: TextStyle(
                  fontSize: 100,
                  fontWeight: FontWeight.bold,
                  color: color.withValues(alpha: 0.2),
                ),
              )
              .animate(key: ValueKey('glow_$displayValue'))
              .fadeOut(duration: 800.ms)
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.5, 1.5),
                duration: 800.ms,
              )
              .blur(
                begin: const Offset(0, 0),
                end: const Offset(10, 10),
                duration: 800.ms,
              ),

          // 2. Technical Readout Background (Floating Hex)
          // Displays the value in hexadecimal to reinforce the "tech" aesthetic.
          Positioned(
            top: 0,
            child: Opacity(
              opacity: 0.1,
              child: Text(
                'MEM_0x${value.toInt().toRadixString(16).padLeft(4, '0').toUpperCase()}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // 3. Main Number Layer
          // The primary high-contrast display of the counter value.
          Text(
                displayValue,
                style: const TextStyle(
                  fontSize: 100,
                  height: 1.0,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -2,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      offset: Offset(0, 10),
                      blurRadius: 20,
                    ),
                  ],
                ),
              )
              .animate(key: ValueKey('main_$displayValue'))
              .custom(
                duration: 400.ms,
                builder: (context, value, child) => Transform.translate(
                  offset: Offset(0, (1 - value) * -20),
                  child: child,
                ),
              )
              .shimmer(
                duration: 1.5.seconds,
                color: color.withValues(alpha: 0.3),
              ),

          // 4. Scanning Energy Line
          // A decorative line that loops vertically over the number.
          Positioned.fill(
            child: Container(
              alignment: Alignment.topCenter,
              child:
                  Container(
                        width: 150,
                        height: 1,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: color,
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                          gradient: LinearGradient(
                            colors: [
                              color.withValues(alpha: 0),
                              color,
                              color.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat())
                      .moveY(
                        begin: 0,
                        end: 100,
                        duration: 4.seconds,
                        curve: Curves.easeInOut,
                      ),
            ),
          ),

          // 5. Interactive Indicator
          // Pulsing text to inform the user that the value is tappable for manual input.
          Positioned(
            bottom: -15,
            child: Opacity(
              opacity: 0.5,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_note, color: color, size: 14),
                  const SizedBox(width: 4),
                  const Text(
                    'TAP TO INPUT',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .fadeIn(duration: 1.seconds)
           .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: 2.seconds),
        ],
      ),
    );
  }
}
