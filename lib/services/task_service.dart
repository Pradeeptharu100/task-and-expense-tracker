import 'package:task_and_expense_tracker/core/supabase/supabase.dart';
import 'package:task_and_expense_tracker/features/task/models/task_model.dart';

class TaskService {
  static const String tableName = 'tasks';

  /// Get all tasks for the current user
  static Future<List<Task>> getTasks() async {
    try {
      final response = await SupabaseService.select(
        tableName,
        orderBy: 'created_at',
        ascending: false,
      );

      return response.map((json) => Task.fromSupabaseJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load tasks: $e');
    }
  }

  /// Get tasks by category
  static Future<List<Task>> getTasksByCategory(TaskCategory category) async {
    try {
      final response = await SupabaseService.select(
        tableName,
        filters: {'category': category.name},
        orderBy: 'created_at',
        ascending: false,
      );

      return response.map((json) => Task.fromSupabaseJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load tasks by category: $e');
    }
  }

  /// Get tasks by priority
  static Future<List<Task>> getTasksByPriority(TaskPriority priority) async {
    try {
      final response = await SupabaseService.select(
        tableName,
        filters: {'priority': priority.name},
        orderBy: 'created_at',
        ascending: false,
      );

      return response.map((json) => Task.fromSupabaseJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load tasks by priority: $e');
    }
  }

  /// Get completed tasks
  static Future<List<Task>> getCompletedTasks() async {
    try {
      final response = await SupabaseService.select(
        tableName,
        filters: {'is_completed': true},
        orderBy: 'updated_at',
        ascending: false,
      );

      return response.map((json) => Task.fromSupabaseJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load completed tasks: $e');
    }
  }

  /// Get pending tasks
  static Future<List<Task>> getPendingTasks() async {
    try {
      final response = await SupabaseService.select(
        tableName,
        filters: {'is_completed': false},
        orderBy: 'created_at',
        ascending: false,
      );

      return response.map((json) => Task.fromSupabaseJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load pending tasks: $e');
    }
  }

  /// Create a new task
  static Future<Task> createTask(Task task) async {
    try {
      final userId = SupabaseAuth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = task.toSupabaseJson();
      data['user_id'] = userId;
      data['created_at'] = DateTime.now().toIso8601String();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await SupabaseService.insert(tableName, data);
      return Task.fromSupabaseJson(response.first);
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  /// Update an existing task
  static Future<Task> updateTask(Task task) async {
    try {
      final data = task.toSupabaseJson();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await SupabaseService.update(
        tableName,
        data,
        filters: {'id': task.id},
      );

      return Task.fromSupabaseJson(response.first);
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  /// Toggle task completion status
  static Future<Task> toggleTaskCompletion(Task task) async {
    try {
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      return await updateTask(updatedTask);
    } catch (e) {
      throw Exception('Failed to toggle task completion: $e');
    }
  }

  /// Delete a task
  static Future<void> deleteTask(String taskId) async {
    try {
      await SupabaseService.delete(tableName, filters: {'id': taskId});
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  /// Get task statistics
  static Future<Map<String, int>> getTaskStats() async {
    try {
      final allTasks = await getTasks();
      final completedTasks = allTasks.where((task) => task.isCompleted).length;
      final pendingTasks = allTasks.where((task) => !task.isCompleted).length;

      return {
        'total': allTasks.length,
        'completed': completedTasks,
        'pending': pendingTasks,
      };
    } catch (e) {
      throw Exception('Failed to get task statistics: $e');
    }
  }

  /// Get tasks by date range
  static Future<List<Task>> getTasksByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      dynamic query = SupabaseConfig.client
          .from(tableName)
          .select()
          .gte('created_at', start.toIso8601String())
          .lte('created_at', end.toIso8601String())
          .order('created_at', ascending: false);

      final response = await query;
      return (response as List)
          .map((json) => Task.fromSupabaseJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load tasks by date range: $e');
    }
  }
}
