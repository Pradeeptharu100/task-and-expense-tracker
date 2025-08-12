class Task {
  final String id;
  final String title;
  final String description;
  final TaskCategory category;
  final TaskPriority priority;
  final DateTime createdAt;
  final DateTime? dueDate;
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.createdAt,
    this.dueDate,
    this.isCompleted = false,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? createdAt,
    DateTime? dueDate,
    bool? isCompleted,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    priority: priority ?? this.priority,
    createdAt: createdAt ?? this.createdAt,
    dueDate: dueDate ?? this.dueDate,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.name,
    'priority': priority.name,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'dueDate': dueDate?.millisecondsSinceEpoch,
    'isCompleted': isCompleted,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    category: TaskCategory.values.firstWhere((e) => e.name == json['category']),
    priority: TaskPriority.values.firstWhere((e) => e.name == json['priority']),
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
    dueDate: json['dueDate'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['dueDate'])
        : null,
    isCompleted: json['isCompleted'],
  );

  /// Convert from Supabase JSON format
  factory Task.fromSupabaseJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    description: json['description'] ?? '',
    category: TaskCategory.values.firstWhere((e) => e.name == json['category']),
    priority: TaskPriority.values.firstWhere((e) => e.name == json['priority']),
    createdAt: DateTime.parse(json['created_at']),
    dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
    isCompleted: json['is_completed'] ?? false,
  );

  /// Convert to Supabase JSON format
  Map<String, dynamic> toSupabaseJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.name,
    'priority': priority.name,
    'due_date': dueDate?.toIso8601String(),
    'is_completed': isCompleted,
  };
}

enum TaskCategory {
  work,
  personal,
  shopping,
  health,
  education,
  finance,
  fitness,
  travel;

  String get displayName {
    switch (this) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.shopping:
        return 'Shopping';
      case TaskCategory.health:
        return 'Health';
      case TaskCategory.education:
        return 'Education';
      case TaskCategory.finance:
        return 'Finance';
      case TaskCategory.fitness:
        return 'Fitness';
      case TaskCategory.travel:
        return 'Travel';
    }
  }

  String get emoji {
    switch (this) {
      case TaskCategory.work:
        return '💼';
      case TaskCategory.personal:
        return '🏠';
      case TaskCategory.shopping:
        return '🛒';
      case TaskCategory.health:
        return '🏥';
      case TaskCategory.education:
        return '📚';
      case TaskCategory.finance:
        return '💰';
      case TaskCategory.fitness:
        return '💪';
      case TaskCategory.travel:
        return '✈️';
    }
  }
}

enum TaskPriority {
  low,
  medium,
  high,
  urgent;

  String get displayName {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.urgent:
        return 'Urgent';
    }
  }

  String get emoji {
    switch (this) {
      case TaskPriority.low:
        return '🟢';
      case TaskPriority.medium:
        return '🟡';
      case TaskPriority.high:
        return '🟠';
      case TaskPriority.urgent:
        return '🔴';
    }
  }
}
