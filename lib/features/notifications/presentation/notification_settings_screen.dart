import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glassmorphic_card.dart';
import '../../tasks/presentation/providers/task_providers.dart';
import '../domain/notification_service.dart';

/// Notification settings & upcoming alerts screen.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(todayTasksProvider);
    final notifService = NotificationService.instance;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Notifications', style: AppTypography.displayMedium.copyWith(color: AppColors.textPrimary))
              .animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 4),
          Text('Manage task reminders and alerts',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary))
              .animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 24),

          // Quick actions
          Row(
            children: [
              _QuickAction(
                icon: Icons.notifications_active_rounded,
                label: 'Schedule All Today',
                color: AppColors.primaryStart,
                onTap: () {
                  tasksAsync.whenData((tasks) {
                    notifService.scheduleAllNotifications(tasks);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Scheduled ${notifService.pendingCount} notifications'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  });
                },
              ),
              const SizedBox(width: 16),
              _QuickAction(
                icon: Icons.notifications_off_rounded,
                label: 'Cancel All',
                color: AppColors.danger,
                onTap: () {
                  notifService.cancelAll();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All notifications cancelled'), backgroundColor: AppColors.warning),
                  );
                },
              ),
              const SizedBox(width: 16),
              _QuickAction(
                icon: Icons.notification_important_rounded,
                label: 'Test Notification',
                color: AppColors.accentStart,
                onTap: () {
                  notifService.showNotification(
                    id: 0,
                    title: '🔔 Test Notification',
                    body: 'Daily Personal Calendar is working!',
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Upcoming tasks with notifications
          Expanded(
            child: GlassmorphicCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text("Today's Schedule", style: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryStart.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${notifService.pendingCount} pending',
                          style: AppTypography.labelSmall.copyWith(color: AppColors.primaryStart),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.surfaceBorder),
                  const SizedBox(height: 12),
                  Expanded(
                    child: tasksAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryStart)),
                      error: (_, __) => Center(child: Text('Cannot load', style: TextStyle(color: AppColors.textMuted))),
                      data: (tasks) {
                        final scheduled = tasks.where((t) => t.scheduledTime != null && t.status != 'done').toList();
                        if (scheduled.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.notifications_none_rounded, size: 48, color: AppColors.textMuted.withValues(alpha: 0.4)),
                                const SizedBox(height: 12),
                                Text('No scheduled tasks today', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
                              ],
                            ),
                          );
                        }
                        return ListView.separated(
                          itemCount: scheduled.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final task = scheduled[i];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.surfaceBorder),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.priorityColor(task.priority).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(Icons.alarm_rounded, color: AppColors.priorityColor(task.priority), size: 20),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(task.title, style: AppTypography.taskTitle.copyWith(color: AppColors.textPrimary)),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${task.scheduledTime} • Alert ${task.notifyBefore}min before',
                                          style: AppTypography.taskSubtitle.copyWith(color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                                ],
                              ),
                            ).animate(delay: (60 * i).ms).fadeIn().slideX(begin: 0.05);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: _hovering ? widget.color.withValues(alpha: 0.15) : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _hovering ? widget.color.withValues(alpha: 0.3) : AppColors.surfaceBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, color: widget.color, size: 22),
                const SizedBox(width: 10),
                Text(widget.label, style: AppTypography.labelLarge.copyWith(color: _hovering ? widget.color : AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
