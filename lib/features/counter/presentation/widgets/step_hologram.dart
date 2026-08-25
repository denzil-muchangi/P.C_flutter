import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

class StepHologram extends StatefulWidget {
  const StepHologram({
    super.key,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  State<StepHologram> createState() => _StepHologramState();
}

class _StepHologramState extends State<StepHologram> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  double _dragStartY = 0;
  double _startValue = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: 2.seconds,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onVerticalDragStart(DragStartDetails details) {
    _dragStartY = details.localPosition.dy;
    _startValue = widget.value;
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    final dy = _dragStartY - details.localPosition.dy;
    // Sensitivity: 5 pixels for 1 unit
    final delta = (dy / 5).roundToDouble();
    final newValue = (_startValue + delta).clamp(1.0, 100.0);
    if (newValue != widget.value) {
      widget.onChanged(newValue);
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragStart: _onVerticalDragStart,
      onVerticalDragUpdate: _onVerticalDragUpdate,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 100,
        height: 400,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The Energy Beam
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(60, 400),
                  painter: _HologramPainter(
                    value: widget.value,
                    color: widget.color,
                    pulse: _pulseController.value,
                  ),
                );
              },
            ),

            // The Floating Display
            Positioned(
              // Map 1-100 to 300-100 Y coordinate
              top: 300 - (widget.value * 2.5), 
              child: _StepDisplay(
                value: widget.value,
                color: widget.color,
              ),
            ),

            // Instructional Text
            const Positioned(
              bottom: 20,
              child: Text(
                'DRAG TO TUNE',
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 8,
                  letterSpacing: 3,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDisplay extends StatelessWidget {
  const _StepDisplay({required this.value, required this.color});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'STEP',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value.toInt().toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Courier',
                  shadows: [
                    Shadow(
                      color: color,
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate(key: ValueKey(value))
         .scale(duration: 200.ms, curve: Curves.easeOutBack)
         .shimmer(delay: 200.ms, duration: 1.seconds),
        
        // Connector Line
        Container(
          width: 20,
          height: 2,
          color: color.withValues(alpha: 0.5),
        ),
      ],
    );
  }
}

class _HologramPainter extends CustomPainter {
  _HologramPainter({
    required this.value,
    required this.color,
    required this.pulse,
  });

  final double value;
  final Color color;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // 1. Draw the Background Glow
    final bgGlow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0),
          color.withValues(alpha: 0.1),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(centerX - 15, 0, 30, size.height), bgGlow);

    // 2. Draw the Core Beam
    final corePaint = Paint()
      ..color = color.withValues(alpha: 0.3 + (pulse * 0.2))
      ..strokeWidth = 2;
    canvas.drawLine(Offset(centerX, 50), Offset(centerX, size.height - 50), corePaint);

    // 3. Draw Scanning Rings
    final scanPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      final yPos = (pulse * size.height + (i * 40)) % size.height;
      scanPaint.color = color.withValues(alpha: (1.0 - (yPos / size.height)) * 0.3);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(centerX, yPos), width: 40, height: 10),
        scanPaint,
      );
    }

    // 4. Draw Graduation Marks
    final markPaint = Paint()..strokeWidth = 1.5;
    for (int i = 0; i <= 100; i += 10) {
      final y = 300 - (i * 2.5) + 38; // Align with display mapping
      markPaint.color = color.withValues(alpha: 0.2);
      
      canvas.drawLine(
        Offset(centerX - 10, y),
        Offset(centerX + 10, y),
        markPaint,
      );
      
      if (i % 20 == 0) {
        // Larger marks
        canvas.drawCircle(Offset(centerX, y), 3, markPaint..style = PaintingStyle.fill);
      }
    }
  }

  @override
  bool shouldRepaint(_HologramPainter oldDelegate) =>
      oldDelegate.value != value || 
      oldDelegate.color != color ||
      oldDelegate.pulse != pulse;
}
