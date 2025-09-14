import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/models/todo_model.dart';
import "package:uuid/uuid.dart";

final uuid = Uuid();

class TodoCubit extends Cubit<List<Todo>> {
  TodoCubit() : super([]);
  void addTodo(String name, String description, int priority) {
    final todo = Todo(
      id: uuid.v4(),
      name: name,
      description: description,
      priority: priority,
      isCompleted: false,
      lastUpdated: DateTime.now(),
    );
    print(
      "todo inserted: ${todo.id}, ${todo.name}, ${todo.description}, ${todo.priority}, ${todo.isCompleted}, ${todo.lastUpdated}",
    );
    emit([todo, ...state]);
  }

  void editTodo(String name, String description, int priority, String id) {
    final updatedTodos = state.map((todo) {
      if (todo.id == id) {
        return Todo(
          id: todo.id,
          name: name,
          description: description,
          priority: priority,
          isCompleted: todo.isCompleted,
          lastUpdated: DateTime.now(),
        );
      }
      return todo;
    }).toList();
    emit(updatedTodos);
  }

  void deleteTodo(String id) {
    final updatedTodos = state.where((todo) => todo.id != id).toList();
    emit(updatedTodos);
  }

  void toggleCompletion(String id) {
    final updatedTodos = state.map((todo) {
      if (todo.id == id) {
        return Todo(
          id: todo.id,
          name: todo.name,
          description: todo.description,
          priority: todo.priority,
          isCompleted: !todo.isCompleted,
          lastUpdated: DateTime.now(),
        );
      }
      return todo;
    }).toList();
    emit(updatedTodos);
  }
}
