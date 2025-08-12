import 'package:task_and_expense_tracker/features/expense/model/expense_model.dart';
import 'package:task_and_expense_tracker/features/task/models/task_model.dart';
import 'package:task_and_expense_tracker/services/expense_service.dart';
import 'package:task_and_expense_tracker/services/task_service.dart';

class DataMigrationService {
  /// Initialize sample data in Supabase for new users
  static Future<void> initializeSampleDataInSupabase() async {
    try {
      // Check if user already has data
      final existingTasks = await TaskService.getTasks();
      final existingExpenses = await ExpenseService.getExpenses();

      if (existingTasks.isNotEmpty || existingExpenses.isNotEmpty) {
        // User already has data, no need to initialize sample data
        return;
      }

      // Create sample tasks with updated default values
      final sampleTasks = [
        Task(
          id: 'sample-task-1',
          title: 'Prepare quarterly report',
          description:
              'Create comprehensive Q4 financial and performance report',
          category: TaskCategory.work,
          priority: TaskPriority.high,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          dueDate: DateTime.now().add(const Duration(days: 5)),
        ),
        Task(
          id: 'sample-task-2',
          title: 'Gym workout session',
          description: 'Complete cardio and strength training routine',
          category: TaskCategory.fitness,
          priority: TaskPriority.medium,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          dueDate: DateTime.now().add(const Duration(hours: 18)),
        ),
        Task(
          id: 'sample-task-3',
          title: 'Family dinner planning',
          description: 'Plan menu and shop for Sunday family gathering',
          category: TaskCategory.personal,
          priority: TaskPriority.medium,
          createdAt: DateTime.now().subtract(const Duration(hours: 12)),
          dueDate: DateTime.now().add(const Duration(days: 2)),
        ),
        Task(
          id: 'sample-task-4',
          title: 'Learn Flutter animations',
          description: 'Complete advanced animations course module',
          category: TaskCategory.education,
          priority: TaskPriority.low,
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          dueDate: DateTime.now().add(const Duration(days: 10)),
        ),
        Task(
          id: 'sample-task-5',
          title: 'Book vacation hotel',
          description: 'Research and book accommodation for summer vacation',
          category: TaskCategory.travel,
          priority: TaskPriority.high,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          dueDate: DateTime.now().add(const Duration(days: 4)),
        ),
      ];

      // Create sample expenses with updated default values
      final sampleExpenses = [
        Expense(
          id: 'sample-expense-1',
          title: 'Spotify Premium',
          description: 'Monthly music streaming subscription',
          amount: 9.99,
          category: ExpenseCategory.entertainment,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Expense(
          id: 'sample-expense-2',
          title: 'Uber ride to airport',
          description: 'Transportation for business trip',
          amount: 42.75,
          category: ExpenseCategory.transport,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        Expense(
          id: 'sample-expense-3',
          title: 'Italian restaurant',
          description: 'Dinner with colleagues after conference',
          amount: 78.50,
          category: ExpenseCategory.food,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        Expense(
          id: 'sample-expense-4',
          title: 'New running shoes',
          description: 'Nike Air Max for daily jogging routine',
          amount: 129.99,
          category: ExpenseCategory.fitness,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
        ),
        Expense(
          id: 'sample-expense-5',
          title: 'Internet bill',
          description: 'Monthly high-speed internet service',
          amount: 59.99,
          category: ExpenseCategory.utilities,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
        Expense(
          id: 'sample-expense-6',
          title: 'Online course subscription',
          description: 'Udemy course: Advanced Mobile Development',
          amount: 49.99,
          category: ExpenseCategory.education,
          createdAt: DateTime.now().subtract(const Duration(days: 6)),
        ),
        Expense(
          id: 'sample-expense-7',
          title: 'Coffee shop',
          description: 'Morning coffee and pastry at local café',
          amount: 12.45,
          category: ExpenseCategory.food,
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
        ),
        Expense(
          id: 'sample-expense-8',
          title: 'Phone case and screen protector',
          description: 'Protective accessories for new smartphone',
          amount: 34.99,
          category: ExpenseCategory.shopping,
          createdAt: DateTime.now().subtract(const Duration(days: 8)),
        ),
      ];

      // Insert sample data
      for (final task in sampleTasks) {
        await TaskService.createTask(task);
      }

      for (final expense in sampleExpenses) {
        await ExpenseService.createExpense(expense);
      }

      print('Sample data initialized successfully');
    } catch (e) {
      print('Failed to initialize sample data: $e');
      // Don't throw error for sample data failure
    }
  }
}
