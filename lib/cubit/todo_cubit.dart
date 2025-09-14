import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
// import 'package:todo_app/models/todo_model.dart';
import 'package:todo_app/models/todo.dart';
import "package:uuid/uuid.dart";

final uuid = Uuid();

class TodoCubit extends Cubit<List<Todo>> {
  final Box<Todo> todoBox = Hive.box<Todo>('todos');
  TodoCubit() : super([]) {
    _loadTodos();
  }
  void _loadTodos() {
    //sort by priority
    // final todos = todoBox.values.toList()
    //   ..sort((a, b) => b.priority.compareTo(a.priority));
    //sort by last updated
    final todos = todoBox.values.toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    emit(todos);
  }

  void addTodo(String name, String description, int priority) {
    final todo = Todo(
      id: uuid.v4(),
      name: name,
      description: description,
      priority: priority,
      isCompleted: false,
      lastUpdated: DateTime.now(),
    );
    todoBox.put(todo.id, todo);
    emit([todo, ...state]);
  }

  void editTodo(String name, String description, int priority, String id) {
    final todo = todoBox.get(id);
    if (todo != null) {
      final updatedTodo = Todo(
        id: todo.id,
        name: name,
        description: description,
        priority: priority,
        isCompleted: todo.isCompleted,
        lastUpdated: DateTime.now(),
      );
      todoBox.put(id, updatedTodo);
      _loadTodos();
    }
  }

  void deleteTodo(String id) {
    todoBox.delete(id);
    _loadTodos();
  }

  void toggleCompletion(String id) {
    final todo = todoBox.get(id);
    if (todo != null) {
      final updatedTodo = Todo(
        id: todo.id,
        name: todo.name,
        description: todo.description,
        priority: todo.priority,
        isCompleted: !todo.isCompleted,
        lastUpdated: DateTime.now(),
      );
      todoBox.put(id, updatedTodo);
      _loadTodos();
    }
  }
}
