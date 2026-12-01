class Task {
  final String id;
  final String title;
  final String priority;
  final bool isCompleted;

  const Task({
    required this.id,
    required this.title,
    required this.priority,
    required this.isCompleted,
  });

  Task copyWith({
    String? id,
    String? title,
    String? priority,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
