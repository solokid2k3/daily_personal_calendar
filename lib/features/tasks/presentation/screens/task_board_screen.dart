import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glassmorphic_card.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../widgets/task_card.dart';
import '../widgets/task_form_dialog.dart';

/// Task board screen with Kanban-style columns.
class TaskBoardScreen extends ConsumerWidget {
  const TaskBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksForDateProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Task Board', style: AppTypography.displayMedium.copyWith(color: AppColors.textPrimary))
                      .animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEEE, MMMM d, yyyy').format(selectedDate),
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ).animate().fadeIn(delay: 100.ms),
                ],
              ),
              const Spacer(),
              _AddTaskButton(
                onPressed: () => _showCreateDialog(context, ref, selectedDate),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Kanban columns
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryStart)),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.textMuted),
                    const SizedBox(height: 12),
                    Text('Cannot connect to server', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text('Make sure docker compose is running', style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                  ],
                ),
              ),
              data: (tasks) => _buildKanban(context, ref, tasks, selectedDate),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKanban(BuildContext context, WidgetRef ref, List<Task> tasks, DateTime selectedDate) {
    final todo = tasks.where((t) => t.status == 'todo').toList();
    final inProgress = tasks.where((t) => t.status == 'in_progress').toList();
    final done = tasks.where((t) => t.status == 'done').toList();

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: 0, end: -8, duration: 2.seconds),
            const SizedBox(height: 16),
            Text('No tasks for this day', style: AppTypography.headlineMedium.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Click + to add your first task', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
          ],
        ).animate().fadeIn(duration: 500.ms),
      );
    }

    return Row(
      children: [
        _KanbanColumn(title: 'To Do', count: todo.length, color: AppColors.textSecondary, tasks: todo, ref: ref, selectedDate: selectedDate),
        const SizedBox(width: 16),
        _KanbanColumn(title: 'In Progress', count: inProgress.length, color: AppColors.warning, tasks: inProgress, ref: ref, selectedDate: selectedDate),
        const SizedBox(width: 16),
        _KanbanColumn(title: 'Done', count: done.length, color: AppColors.success, tasks: done, ref: ref, selectedDate: selectedDate),
      ],
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref, DateTime selectedDate) {
    showDialog(
      context: context,
      builder: (_) => TaskFormDialog(
        selectedDate: selectedDate,
        onSaved: () => refreshTasks(ref),
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final List<Task> tasks;
  final WidgetRef ref;
  final DateTime selectedDate;

  const _KanbanColumn({
    required this.title,
    required this.count,
    required this.color,
    required this.tasks,
    required this.ref,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassmorphicCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Text(title, style: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('$count', style: AppTypography.labelSmall.copyWith(color: color)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.surfaceBorder),
            const SizedBox(height: 8),
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: Text('No tasks', style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                    )
                  : ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        return TaskCard(
                          task: tasks[index],
                          onStatusChanged: (status) async {
                            final repo = ref.read(taskRepositoryProvider);
                            await repo.updateTaskStatus(tasks[index].id!, status);
                            refreshTasks(ref);
                          },
                          onDelete: () async {
                            final repo = ref.read(taskRepositoryProvider);
                            await repo.deleteTask(tasks[index].id!);
                            refreshTasks(ref);
                          },
                          onEdit: () {
                            showDialog(
                              context: context,
                              builder: (_) => TaskFormDialog(
                                selectedDate: selectedDate,
                                existingTask: tasks[index],
                                onSaved: () => refreshTasks(ref),
                              ),
                            );
                          },
                        ).animate(delay: (60 * index).ms).fadeIn(duration: 300.ms).slideY(begin: 0.1);
                      },
                    ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),
    );
  }
}

class _AddTaskButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _AddTaskButton({required this.onPressed});

  @override
  State<_AddTaskButton> createState() => _AddTaskButtonState();
}

class _AddTaskButtonState extends State<_AddTaskButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: _hovering
                ? [BoxShadow(color: AppColors.primaryStart.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 4))]
                : [],
          ),
          transform: Matrix4.identity()..scale(_hovering ? 1.05 : 1.0),
          transformAlignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('New Task', style: AppTypography.labelLarge.copyWith(color: Colors.white)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.2);
  }
}
