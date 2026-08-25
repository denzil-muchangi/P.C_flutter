import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class InnovativeCounterValue extends StatelessWidget {
  const InnovativeCounterValue({
    super.key,
    required this.value,
    required this.color,
  });

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final displayValue = value % 1 == 0 
        ? value.toInt().toString() 
        : value.toStringAsFixed(2);
    
    return Stack(
      alignment: Alignment.center,
      children: [
        // 1. Shadow/Glow Layer (Ghosting effect)
        Text(
          displayValue,
          style: TextStyle(
            fontSize: 100,
            fontWeight: FontWeight.bold,
            color: color.withValues(alpha: 0.2),
          ),
        ).animate(key: ValueKey('glow_$displayValue'))
         .fadeOut(duration: 800.ms)
         .scale(begin: const Offset(1, 1), end: const Offset(1.5, 1.5), duration: 800.ms)
         .blur(begin: const Offset(0, 0), end: const Offset(10, 10), duration: 800.ms),

        // 2. Technical Readout Background (Floating Hex)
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
        ).animate(key: ValueKey('main_$displayValue'))
         .custom(
           duration: 400.ms,
           builder: (context, value, child) => Transform.translate(
             offset: Offset(0, (1 - value) * -20),
             child: child,
           ),
         )
         .shimmer(duration: 1.5.seconds, color: color.withValues(alpha: 0.3)),

        // 4. Scanning Energy Line
        Positioned.fill(
          child: Container(
            alignment: Alignment.topCenter,
            child: Container(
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
            ).animate(onPlay: (c) => c.repeat())
             .moveY(begin: 0, end: 100, duration: 4.seconds, curve: Curves.easeInOut),
          ),
        ),
      ],
    );
  }
}
