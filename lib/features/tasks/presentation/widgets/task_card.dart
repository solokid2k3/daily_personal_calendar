import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/task.dart';

/// Individual task card with priority badge, status controls, and hover effects.
class TaskCard extends StatefulWidget {
  final Task task;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskCard({
    super.key,
    required this.task,
    required this.onStatusChanged,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final priorityColor = AppColors.priorityColor(task.priority);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onEdit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _hovering ? AppColors.surfaceLight : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovering ? priorityColor.withValues(alpha: 0.3) : AppColors.surfaceBorder,
            ),
            boxShadow: _hovering
                ? [BoxShadow(color: priorityColor.withValues(alpha: 0.08), blurRadius: 12)]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Priority badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: priorityColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      task.priorityLabel,
                      style: AppTypography.labelSmall.copyWith(color: priorityColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Spacer(),
                  // Time badge
                  if (task.scheduledTime != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.schedule_rounded, size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(task.scheduledTime!, style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted)),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // Title
              Text(
                task.title,
                style: AppTypography.taskTitle.copyWith(
                  color: task.isDone ? AppColors.textMuted : AppColors.textPrimary,
                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              // Description
              if (task.description != null && task.description!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  task.description!,
                  style: AppTypography.taskSubtitle.copyWith(color: AppColors.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              // Duration
              if (task.durationMin != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.timer_outlined, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text('${task.durationMin} min', style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted)),
                    if (task.actualMin != null) ...[
                      Text(' / ', style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted)),
                      Text(
                        '${task.actualMin} actual',
                        style: AppTypography.labelSmall.copyWith(
                          color: task.actualMin! > task.durationMin! ? AppColors.danger : AppColors.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              // Action buttons on hover
              if (_hovering) ...[
                const SizedBox(height: 10),
                const Divider(color: AppColors.surfaceBorder, height: 1),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (task.status != 'done')
                      _ActionButton(
                        icon: task.status == 'todo' ? Icons.play_arrow_rounded : Icons.check_rounded,
                        color: task.status == 'todo' ? AppColors.warning : AppColors.success,
                        tooltip: task.status == 'todo' ? 'Start' : 'Complete',
                        onTap: () {
                          final nextStatus = task.status == 'todo' ? 'in_progress' : 'done';
                          widget.onStatusChanged(nextStatus);
                        },
                      ),
                    if (task.status == 'done')
                      _ActionButton(
                        icon: Icons.undo_rounded,
                        color: AppColors.info,
                        tooltip: 'Reopen',
                        onTap: () => widget.onStatusChanged('todo'),
                      ),
                    const SizedBox(width: 4),
                    _ActionButton(
                      icon: Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      tooltip: 'Delete',
                      onTap: widget.onDelete,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
