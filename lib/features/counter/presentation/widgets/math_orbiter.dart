import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/counter_provider.dart';

/// A radial menu widget for selecting math operations.
/// 
/// The [MathOrbiter] expands into a ring of four buttons representing:
/// Addition, Subtraction, Multiplication, and Division.
/// It uses a "Math Orbiter" animation style where items orbit the central button.
class MathOrbiter extends StatefulWidget {
  const MathOrbiter({super.key, required this.onOpSelected});
  
  /// Callback triggered when a math operator is selected from the ring.
  final Function(MathOperator) onOpSelected;

  @override
  State<MathOrbiter> createState() => _MathOrbiterState();
}

class _MathOrbiterState extends State<MathOrbiter> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: 400.ms,
      vsync: this,
    );
  }

  /// Toggles the menu state between open and closed with animation.
  void _toggle() {
    setState(() => _isOpen = !_isOpen);
    if (_isOpen) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ring Menu Items: Orbiting operators
          _buildItem(MathOperator.add, Icons.add, 0),
          _buildItem(MathOperator.subtract, Icons.remove, 1),
          _buildItem(MathOperator.multiply, Icons.close, 2),
          _buildItem(MathOperator.divide, Icons.percent, 3),

          // Central Toggle Button
          GestureDetector(
            onTap: _toggle,
            child: AnimatedContainer(
              duration: 300.ms,
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isOpen ? Colors.deepPurple : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                _isOpen ? Icons.calculate : Icons.add,
                color: _isOpen ? Colors.white : Colors.black,
                size: 32,
              ),
            ),
          ).animate(target: _isOpen ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1)),
        ],
      ),
    );
  }

  /// Builds an individual operator item in the ring menu.
  /// 
  /// Calculates the position based on the index and the animation controller's value.
  Widget _buildItem(MathOperator op, IconData icon, int index) {
    final double angle = (index * 90) * (math.pi / 180);
    const double distance = 70.0;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double currentDist = _controller.value * distance;
        return Transform.translate(
          offset: Offset(
            math.cos(angle) * currentDist,
            math.sin(angle) * currentDist,
          ),
          child: Opacity(
            opacity: _controller.value,
            child: child,
          ),
        );
      },
      child: FloatingActionButton.small(
        heroTag: 'op_$index',
        onPressed: () {
          widget.onOpSelected(op);
          _toggle();
        },
        backgroundColor: Colors.white24,
        foregroundColor: Colors.white,
        elevation: 0,
        child: Icon(icon),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
