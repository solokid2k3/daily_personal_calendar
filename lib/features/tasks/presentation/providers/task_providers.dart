import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/category.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';

// ── Repository providers ──
final taskRepositoryProvider = Provider((_) => TaskRepositoryImpl());
final categoryRepositoryProvider = Provider((_) => CategoryRepository());

// ── Selected date ──
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

// ── Tasks for selected date ──
final tasksForDateProvider = FutureProvider.autoDispose<List<Task>>((ref) async {
  final repo = ref.read(taskRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  return repo.getTasksForDate(date);
});

// ── Today's tasks ──
final todayTasksProvider = FutureProvider.autoDispose<List<Task>>((ref) async {
  final repo = ref.read(taskRepositoryProvider);
  return repo.getTodayTasks();
});

// ── All tasks (for kanban) ──
final allTasksProvider = FutureProvider.autoDispose<List<Task>>((ref) async {
  final repo = ref.read(taskRepositoryProvider);
  return repo.getAllTasks();
});

// ── Categories ──
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repo = ref.read(categoryRepositoryProvider);
  return repo.getAll();
});

// ── Task refresh trigger ──
final taskRefreshProvider = StateProvider<int>((ref) => 0);

/// Helper to refresh task data after mutations.
void refreshTasks(WidgetRef ref) {
  ref.invalidate(tasksForDateProvider);
  ref.invalidate(todayTasksProvider);
  ref.invalidate(allTasksProvider);
}
