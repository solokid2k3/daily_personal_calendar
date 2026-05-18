import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glassmorphic_card.dart';

import '../../../tasks/presentation/providers/task_providers.dart';
import '../../../tasks/presentation/widgets/task_card.dart';
import '../../../tasks/presentation/widgets/task_form_dialog.dart';

/// Calendar screen with monthly grid and day detail panel.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final tasksAsync = ref.watch(tasksForDateProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          // Calendar grid
          Expanded(
            flex: 3,
            child: GlassmorphicCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Calendar', style: AppTypography.displayMedium.copyWith(color: AppColors.textPrimary))
                      .animate().fadeIn(duration: 400.ms),
                  const SizedBox(height: 16),
                  Expanded(
                    child: TableCalendar(
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      calendarFormat: _calendarFormat,
                      selectedDayPredicate: (day) => isSameDay(selectedDate, day),
                      onDaySelected: (selected, focused) {
                        ref.read(selectedDateProvider.notifier).state = selected;
                        setState(() => _focusedDay = focused);
                      },
                      onFormatChanged: (format) {
                        setState(() => _calendarFormat = format);
                      },
                      onPageChanged: (focused) {
                        _focusedDay = focused;
                      },
                      calendarStyle: CalendarStyle(
                        defaultTextStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                        weekendTextStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                        outsideTextStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                        todayDecoration: BoxDecoration(
                          color: AppColors.primaryStart.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryStart),
                        ),
                        todayTextStyle: AppTypography.bodyMedium.copyWith(color: AppColors.primaryStart, fontWeight: FontWeight.w700),
                        selectedDecoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        selectedTextStyle: AppTypography.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                        cellMargin: const EdgeInsets.all(4),
                      ),
                      headerStyle: HeaderStyle(
                        titleTextStyle: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary),
                        formatButtonTextStyle: AppTypography.labelMedium.copyWith(color: AppColors.primaryStart),
                        formatButtonDecoration: BoxDecoration(
                          border: Border.all(color: AppColors.primaryStart),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        leftChevronIcon: const Icon(Icons.chevron_left_rounded, color: AppColors.textSecondary),
                        rightChevronIcon: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      ),
                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: AppTypography.labelMedium.copyWith(color: AppColors.textMuted),
                        weekendStyle: AppTypography.labelMedium.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05),
          ),
          const SizedBox(width: 20),
          // Day detail panel
          Expanded(
            flex: 2,
            child: GlassmorphicCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        DateFormat('MMM d').format(selectedDate),
                        style: AppTypography.headlineLarge.copyWith(color: AppColors.textPrimary),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => TaskFormDialog(
                            selectedDate: selectedDate,
                            onSaved: () => refreshTasks(ref),
                          ),
                        ),
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    DateFormat('EEEE').format(selectedDate),
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.surfaceBorder),
                  const SizedBox(height: 12),
                  Expanded(
                    child: tasksAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryStart)),
                      error: (_, __) => Center(
                        child: Text('Cannot load tasks', style: TextStyle(color: AppColors.textMuted)),
                      ),
                      data: (tasks) {
                        if (tasks.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.wb_sunny_rounded, size: 40, color: AppColors.textMuted.withValues(alpha: 0.4)),
                                const SizedBox(height: 12),
                                Text('Free day!', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
                              ],
                            ),
                          );
                        }
                        return ListView.separated(
                          itemCount: tasks.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) => TaskCard(
                            task: tasks[i],
                            onStatusChanged: (s) async {
                              await ref.read(taskRepositoryProvider).updateTaskStatus(tasks[i].id!, s);
                              refreshTasks(ref);
                            },
                            onDelete: () async {
                              await ref.read(taskRepositoryProvider).deleteTask(tasks[i].id!);
                              refreshTasks(ref);
                            },
                            onEdit: () => showDialog(
                              context: context,
                              builder: (_) => TaskFormDialog(
                                selectedDate: selectedDate,
                                existingTask: tasks[i],
                                onSaved: () => refreshTasks(ref),
                              ),
                            ),
                          ).animate(delay: (60 * i).ms).fadeIn().slideY(begin: 0.1),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: 0.05),
          ),
        ],
      ),
    );
  }
}
