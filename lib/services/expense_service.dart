import 'package:task_and_expense_tracker/core/supabase/supabase.dart';
import 'package:task_and_expense_tracker/features/expense/model/expense_model.dart';

class ExpenseService {
  static const String tableName = 'expenses';

  /// Get all expenses for the current user
  static Future<List<Expense>> getExpenses() async {
    try {
      final response = await SupabaseService.select(
        tableName,
        orderBy: 'created_at',
        ascending: false,
      );

      return response.map((json) => Expense.fromSupabaseJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load expenses: $e');
    }
  }

  /// Get expenses by category
  static Future<List<Expense>> getExpensesByCategory(
    ExpenseCategory category,
  ) async {
    try {
      final response = await SupabaseService.select(
        tableName,
        filters: {'category': category.name},
        orderBy: 'created_at',
        ascending: false,
      );

      return response.map((json) => Expense.fromSupabaseJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load expenses by category: $e');
    }
  }

  /// Get expenses by date range
  static Future<List<Expense>> getExpensesByDateRange(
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
          .map((json) => Expense.fromSupabaseJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load expenses by date range: $e');
    }
  }

  /// Get monthly expenses
  static Future<List<Expense>> getMonthlyExpenses(int year, int month) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

      return await getExpensesByDateRange(startDate, endDate);
    } catch (e) {
      throw Exception('Failed to load monthly expenses: $e');
    }
  }

  /// Create a new expense
  static Future<Expense> createExpense(Expense expense) async {
    try {
      final userId = SupabaseAuth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = expense.toSupabaseJson();
      data['user_id'] = userId;
      data['created_at'] = DateTime.now().toIso8601String();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await SupabaseService.insert(tableName, data);
      return Expense.fromSupabaseJson(response.first);
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  /// Update an existing expense
  static Future<Expense> updateExpense(Expense expense) async {
    try {
      final data = expense.toSupabaseJson();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await SupabaseService.update(
        tableName,
        data,
        filters: {'id': expense.id},
      );

      return Expense.fromSupabaseJson(response.first);
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  /// Delete an expense
  static Future<void> deleteExpense(String expenseId) async {
    try {
      await SupabaseService.delete(tableName, filters: {'id': expenseId});
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  /// Get expense statistics
  static Future<Map<String, double>> getExpenseStats() async {
    try {
      final allExpenses = await getExpenses();
      final totalAmount = allExpenses.fold<double>(
        0,
        (sum, expense) => sum + expense.amount,
      );
      final averageAmount = allExpenses.isNotEmpty
          ? totalAmount / allExpenses.length
          : 0.0;

      // Get monthly total for current month
      final now = DateTime.now();
      final monthlyExpenses = await getMonthlyExpenses(now.year, now.month);
      final monthlyTotal = monthlyExpenses.fold<double>(
        0,
        (sum, expense) => sum + expense.amount,
      );

      return {
        'total': totalAmount,
        'average': averageAmount,
        'monthly': monthlyTotal,
        'count': allExpenses.length.toDouble(),
      };
    } catch (e) {
      throw Exception('Failed to get expense statistics: $e');
    }
  }

  /// Get category-wise expense totals
  static Future<Map<ExpenseCategory, double>> getCategoryTotals() async {
    try {
      final expenses = await getExpenses();
      final categoryTotals = <ExpenseCategory, double>{};

      for (final category in ExpenseCategory.values) {
        final categoryExpenses = expenses.where((e) => e.category == category);
        final total = categoryExpenses.fold<double>(
          0,
          (sum, expense) => sum + expense.amount,
        );
        if (total > 0) {
          categoryTotals[category] = total;
        }
      }

      return categoryTotals;
    } catch (e) {
      throw Exception('Failed to get category totals: $e');
    }
  }

  /// Get monthly category totals
  static Future<Map<ExpenseCategory, double>> getMonthlyCategoryTotals(
    int year,
    int month,
  ) async {
    try {
      final expenses = await getMonthlyExpenses(year, month);
      final categoryTotals = <ExpenseCategory, double>{};

      for (final category in ExpenseCategory.values) {
        final categoryExpenses = expenses.where((e) => e.category == category);
        final total = categoryExpenses.fold<double>(
          0,
          (sum, expense) => sum + expense.amount,
        );
        if (total > 0) {
          categoryTotals[category] = total;
        }
      }

      return categoryTotals;
    } catch (e) {
      throw Exception('Failed to get monthly category totals: $e');
    }
  }

  /// Get spending trend data (last 12 months)
  static Future<List<Map<String, dynamic>>> getSpendingTrend() async {
    try {
      final trendData = <Map<String, dynamic>>[];
      final now = DateTime.now();

      for (int i = 11; i >= 0; i--) {
        final date = DateTime(now.year, now.month - i, 1);
        final expenses = await getMonthlyExpenses(date.year, date.month);
        final total = expenses.fold<double>(
          0,
          (sum, expense) => sum + expense.amount,
        );

        trendData.add({
          'month': date,
          'total': total,
          'count': expenses.length,
        });
      }

      return trendData;
    } catch (e) {
      throw Exception('Failed to get spending trend: $e');
    }
  }
}
