class TodoModel {
  final String id;
  String title;
  String description;
  bool isCompleted;
  DateTime createdAt;
  String priority; // 'low', 'medium', 'high'

  TodoModel({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.createdAt,
    this.priority = 'medium',
  });

  TodoModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    String? priority,
  }) {
    return TodoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'is_completed': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'priority': priority,
    };
  }

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate = DateTime.now();
    final rawDate = json['createdAt'] ?? json['created_at'];
    if (rawDate != null) {
      final parsed = DateTime.tryParse(rawDate.toString());
      if (parsed != null) parsedDate = parsed;
    }

    final rawCompleted = json['isCompleted'] ?? json['is_completed'];
    final bool completed = rawCompleted is bool
        ? rawCompleted
        : (rawCompleted == 1 || rawCompleted == 'true');

    return TodoModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      isCompleted: completed,
      createdAt: parsedDate,
      priority: json['priority'] as String? ?? 'medium',
    );
  }
}
