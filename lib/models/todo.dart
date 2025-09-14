import 'package:hive/hive.dart';

part 'todo.g.dart'; 

@HiveType(typeId: 0) 
class Todo extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  int priority;

  @HiveField(4)
  DateTime lastUpdated;

  @HiveField(5)
  bool isCompleted;

  Todo({
    required this.id,
    required this.name,
    required this.description,
    required this.priority,
    required this.lastUpdated,
    required this.isCompleted,
  });
}
