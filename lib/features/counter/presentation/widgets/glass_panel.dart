import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:persistent_counter/core/theme/app_theme.dart';
import '../providers/settings_provider.dart';

/// A glassmorphic container that provides a frosted glass effect.
/// 
/// Uses [BackdropFilter] with dynamic blur depth based on user settings.
/// This widget is a core building block for the "Spatial 2026" UI, 
/// providing depth and translucency to the interface.
class GlassPanel extends ConsumerWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24.0),
  });

  /// The widget to be displayed inside the glass panel.
  final Widget child;
  /// Internal padding for the content.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.glassCornerRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: settings.blurDepth,
            sigmaY: settings.blurDepth,
          ),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: AppTheme.glassOpacity),
              borderRadius: BorderRadius.circular(AppTheme.glassCornerRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: AppTheme.glassBorderOpacity),
                width: 1.5,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
