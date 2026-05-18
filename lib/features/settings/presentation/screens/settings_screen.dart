import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glassmorphic_card.dart';

/// Settings screen placeholder.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: AppTypography.displayMedium.copyWith(color: AppColors.textPrimary))
              .animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 24),
          Expanded(
            child: GlassmorphicCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SettingsTile(
                    icon: Icons.palette_rounded,
                    title: 'Appearance',
                    subtitle: 'Light mode',
                  ),
                  const Divider(color: AppColors.surfaceBorder),
                  _SettingsTile(
                    icon: Icons.notifications_rounded,
                    title: 'Default Notification',
                    subtitle: '15 minutes before task',
                  ),
                  const Divider(color: AppColors.surfaceBorder),
                  _SettingsTile(
                    icon: Icons.storage_rounded,
                    title: 'Server',
                    subtitle: 'http://localhost:8080',
                  ),
                  const Divider(color: AppColors.surfaceBorder),
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Version',
                    subtitle: '1.0.0',
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.05),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryStart.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primaryStart, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.taskTitle.copyWith(color: AppColors.textPrimary)),
                Text(subtitle, style: AppTypography.taskSubtitle.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
