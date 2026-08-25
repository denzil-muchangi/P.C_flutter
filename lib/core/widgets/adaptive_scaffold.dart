import 'package:flutter/material.dart';

/// A layout widget that adapts the navigation UI based on screen width.
/// 
/// For wide screens (tablets/desktops), it uses a [NavigationRail].
/// For narrow screens (phones), it uses a [NavigationBar].
/// This ensures a consistent user experience across different form factors.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.selectedIndex,
    required this.onSelectedIndexChange,
    required this.destinations,
    required this.body,
  });

  /// The index of the currently selected destination.
  final int selectedIndex;
  /// Callback triggered when a new destination is selected.
  final ValueChanged<int> onSelectedIndexChange;
  /// List of navigation destinations.
  final List<NavigationDestination> destinations;
  /// The main content area of the scaffold.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Wide screen layout: Side navigation
        if (constraints.maxWidth > 600) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    backgroundColor: Colors.black,
                    extended: constraints.maxWidth > 900,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onSelectedIndexChange,
                    leading: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Icon(Icons.blur_on, color: Colors.deepPurple, size: 40),
                    ),
                    destinations: destinations.map((d) => NavigationRailDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: Text(d.label),
                    )).toList(),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          );
        }

        // Mobile layout: Bottom navigation
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            backgroundColor: Colors.black,
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelectedIndexChange,
            destinations: destinations,
          ),
        );
      },
    );
  }
}
