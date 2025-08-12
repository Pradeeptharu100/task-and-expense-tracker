class Expense {
  final String id;
  final String title;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.category,
    required this.createdAt,
  });

  Expense copyWith({
    String? id,
    String? title,
    String? description,
    double? amount,
    ExpenseCategory? category,
    DateTime? createdAt,
  }) => Expense(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'amount': amount,
    'category': category.name,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    amount: json['amount'],
    category: ExpenseCategory.values.firstWhere(
      (e) => e.name == json['category'],
    ),
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
  );

  /// Convert from Supabase JSON format
  factory Expense.fromSupabaseJson(Map<String, dynamic> json) => Expense(
    id: json['id'],
    title: json['title'],
    description: json['description'] ?? '',
    amount: (json['amount'] as num).toDouble(),
    category: ExpenseCategory.values.firstWhere(
      (e) => e.name == json['category'],
    ),
    createdAt: DateTime.parse(json['created_at']),
  );

  /// Convert to Supabase JSON format
  Map<String, dynamic> toSupabaseJson() => {
    'id': id,
    'title': title,
    'description': description,
    'amount': amount,
    'category': category.name,
  };
}

enum ExpenseCategory {
  food,
  transport,
  entertainment,
  utilities,
  healthcare,
  shopping,
  education,
  travel,
  fitness,
  other;

  String get displayName {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food & Dining';
      case ExpenseCategory.transport:
        return 'Transportation';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.utilities:
        return 'Utilities';
      case ExpenseCategory.healthcare:
        return 'Healthcare';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.education:
        return 'Education';
      case ExpenseCategory.travel:
        return 'Travel';
      case ExpenseCategory.fitness:
        return 'Fitness & Sports';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case ExpenseCategory.food:
        return '🍕';
      case ExpenseCategory.transport:
        return '🚗';
      case ExpenseCategory.entertainment:
        return '🎬';
      case ExpenseCategory.utilities:
        return '💡';
      case ExpenseCategory.healthcare:
        return '🏥';
      case ExpenseCategory.shopping:
        return '🛒';
      case ExpenseCategory.education:
        return '📚';
      case ExpenseCategory.travel:
        return '✈️';
      case ExpenseCategory.fitness:
        return '💪';
      case ExpenseCategory.other:
        return '📦';
    }
  }
}
