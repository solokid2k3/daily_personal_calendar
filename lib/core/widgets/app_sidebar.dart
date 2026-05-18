import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';


/// Navigation sidebar with glowing active indicator.
class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  static const _items = [
    _NavItem(icon: Icons.calendar_month_rounded, label: 'Calendar'),
    _NavItem(icon: Icons.task_alt_rounded, label: 'Tasks'),
    _NavItem(icon: Icons.analytics_rounded, label: 'Analytics'),
    _NavItem(icon: Icons.notifications_rounded, label: 'Alerts'),
    _NavItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Logo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.event_note_rounded, color: Colors.white, size: 24),
          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
          const SizedBox(height: 32),
          // Nav items
          Expanded(
            child: Column(
              children: List.generate(_items.length, (i) {
                final item = _items[i];
                final isActive = i == selectedIndex;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _SidebarItem(
                    icon: item.icon,
                    label: item.label,
                    isActive: isActive,
                    onTap: () => onItemSelected(i),
                  ),
                )
                    .animate(delay: (100 * i).ms)
                    .fadeIn(duration: 300.ms)
                    .slideX(begin: -0.3, end: 0);
              }),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Tooltip(
          message: widget.label,
          preferBelow: false,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: widget.isActive
                  ? AppColors.primaryStart.withValues(alpha: 0.15)
                  : _hovering
                      ? AppColors.surfaceLight
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: widget.isActive
                  ? Border.all(color: AppColors.primaryStart.withValues(alpha: 0.3))
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: widget.isActive
                      ? AppColors.primaryStart
                      : _hovering
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                  size: 22,
                ),
                // Glow dot indicator
                if (widget.isActive)
                  Positioned(
                    left: 0,
                    child: Container(
                      width: 3,
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(2),
                      ),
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
