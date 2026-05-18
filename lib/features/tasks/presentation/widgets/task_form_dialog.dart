import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';

/// Glassmorphic dialog for creating / editing tasks.
class TaskFormDialog extends ConsumerStatefulWidget {
  final DateTime selectedDate;
  final Task? existingTask;
  final VoidCallback onSaved;

  const TaskFormDialog({
    super.key,
    required this.selectedDate,
    this.existingTask,
    required this.onSaved,
  });

  @override
  ConsumerState<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends ConsumerState<TaskFormDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late int _priority;
  late TimeOfDay? _time;
  late int? _duration;
  String? _categoryId;
  bool _saving = false;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _priority = t?.priority ?? 2;
    _duration = t?.durationMin;
    _categoryId = t?.categoryId;
    if (t?.scheduledTime != null) {
      final parts = t!.scheduledTime!.split(':');
      if (parts.length >= 2) {
        _time = TimeOfDay(hour: int.tryParse(parts[0]) ?? 0, minute: int.tryParse(parts[1]) ?? 0);
      }
    } else {
      _time = null;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider);

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: 480,
        padding: const EdgeInsets.all(28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _isEditing ? Icons.edit_rounded : Icons.add_task_rounded,
                      color: Colors.white, size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    _isEditing ? 'Edit Task' : 'New Task',
                    style: AppTypography.headlineLarge.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Title
              _label('Title'),
              const SizedBox(height: 8),
              TextField(
                controller: _titleCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'What needs to be done?'),
                autofocus: true,
              ),
              const SizedBox(height: 16),

              // Description
              _label('Description'),
              const SizedBox(height: 8),
              TextField(
                controller: _descCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Add details (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),

              // Priority selector
              _label('Priority'),
              const SizedBox(height: 8),
              Row(
                children: [1, 2, 3, 4].map((p) {
                  final labels = {1: 'Low', 2: 'Medium', 3: 'High', 4: 'Urgent'};
                  final color = AppColors.priorityColor(p);
                  final isSelected = _priority == p;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: GestureDetector(
                        onTap: () => setState(() => _priority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? color.withValues(alpha: 0.2) : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? color : AppColors.surfaceBorder,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              labels[p]!,
                              style: AppTypography.labelMedium.copyWith(
                                color: isSelected ? color : AppColors.textSecondary,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Category & Time row
              Row(
                children: [
                  // Category
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Category'),
                        const SizedBox(height: 8),
                        cats.when(
                          loading: () => const SizedBox(height: 48, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
                          error: (_, __) => const Text('Error loading', style: TextStyle(color: AppColors.textMuted)),
                          data: (categories) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.surfaceBorder),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String?>(
                                value: _categoryId,
                                isExpanded: true,
                                dropdownColor: AppColors.surface,
                                hint: Text('Select', style: TextStyle(color: AppColors.textMuted)),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('None', style: TextStyle(color: AppColors.textSecondary))),
                                  ...categories.map((c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 10, height: 10,
                                              decoration: BoxDecoration(
                                                color: _parseColor(c.color),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(c.name, style: const TextStyle(color: AppColors.textPrimary)),
                                          ],
                                        ),
                                      )),
                                ],
                                onChanged: (v) => setState(() => _categoryId = v),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Time
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Time'),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _pickTime,
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.surfaceBorder),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.schedule_rounded, size: 18, color: AppColors.textMuted),
                                const SizedBox(width: 8),
                                Text(
                                  _time != null ? _time!.format(context) : 'Set time',
                                  style: TextStyle(color: _time != null ? AppColors.textPrimary : AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Duration slider
              _label('Estimated Duration: ${_duration != null ? "$_duration min" : "Not set"}'),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.primaryStart,
                  inactiveTrackColor: AppColors.surfaceLight,
                  thumbColor: AppColors.primaryEnd,
                  overlayColor: AppColors.primaryStart.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: (_duration ?? 30).toDouble(),
                  min: 5,
                  max: 240,
                  divisions: 47,
                  label: '${_duration ?? 30} min',
                  onChanged: (v) => setState(() => _duration = v.round()),
                ),
              ),
              const SizedBox(height: 28),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryStart,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    child: _saving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(_isEditing ? 'Update' : 'Create', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary));

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primaryStart,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    setState(() => _saving = true);

    final timeStr = _time != null
        ? '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}:00'
        : null;

    final task = Task(
      id: widget.existingTask?.id,
      title: title,
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      categoryId: _categoryId,
      priority: _priority,
      status: widget.existingTask?.status ?? 'todo',
      scheduledDate: widget.selectedDate,
      scheduledTime: timeStr,
      durationMin: _duration,
      actualMin: widget.existingTask?.actualMin,
      notifyBefore: 15,
    );

    try {
      final repo = ref.read(taskRepositoryProvider);
      if (_isEditing) {
        await repo.updateTask(task);
      } else {
        await repo.createTask(task);
      }
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.primaryStart;
    }
  }
}
