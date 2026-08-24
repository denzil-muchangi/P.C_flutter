import 'package:flutter/material.dart';

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.selectedIndex,
    required this.onSelectedIndexChange,
    required this.destinations,
    required this.body,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectedIndexChange;
  final List<NavigationDestination> destinations;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Scaffold(
            body: Row(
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
          );
        }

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
