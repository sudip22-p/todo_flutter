class Todo {
  final String id;
  final String name;
  final String description;
  final int priority;
  final DateTime lastUpdated;
  final bool isCompleted;
  const Todo({
    required this.id,
    required this.name,
    required this.description,
    required this.priority,
    required this.lastUpdated,
    required this.isCompleted,
  });
}
