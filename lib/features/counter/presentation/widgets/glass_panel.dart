import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const .all(24.0),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: .circular(AppTheme.glassCornerRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppTheme.glassBlur,
          sigmaY: AppTheme.glassBlur,
        ),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: .white.withOpacity(AppTheme.glassOpacity),
            borderRadius: .circular(AppTheme.glassCornerRadius),
            border: Border.all(
              color: .white.withOpacity(AppTheme.glassBorderOpacity),
              width: 1.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
