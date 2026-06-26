import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Bottom-nav shell wrapper. Cream nav bar, flat (a single hairline top rule),
/// active tab in ink — matching the DESIGN.md nav vocabulary.
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onTap,
  });

  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (_NavItem(icon: Icons.home_outlined, active: Icons.home, label: 'Home')),
    (_NavItem(
        icon: Icons.school_outlined, active: Icons.school, label: 'Learn')),
    (_NavItem(
        icon: Icons.bolt_outlined, active: Icons.bolt, label: 'Review')),
    (_NavItem(
        icon: Icons.insights_outlined,
        active: Icons.insights,
        label: 'Progress')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.canvas,
          border: Border(top: BorderSide(color: AppColors.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: _NavButton(
                      item: _items[i],
                      selected: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.active,
    required this.label,
  });
  final IconData icon;
  final IconData active;
  final String label;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.mute;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(selected ? item.active : item.icon, color: color, size: 24),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            item.label,
            style: AppType.captionXs(color),
          ),
        ],
      ),
    );
  }
}
