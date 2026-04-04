
import 'package:assignment_crud/models/todo.dart';
import 'package:isar/isar.dart';

class TodoDatabase {
  final Isar isar;

  TodoDatabase(this.isar);

  // Read
  Stream<List<Todo>> fetchTodos() {
    return isar.todos.where().watch(fireImmediately: true);
  }

  // Create
  Future<void> addTodo(String title, String description) async {
    final newTodo = Todo()
      ..title = title
      ..description = description;
    await isar.writeTxn(() async {
      await isar.todos.put(newTodo);
    });
  }

  // Update Status
  Future<void> toggleStatus(Id id, TodoStatus status) async {
    final todo = await isar.todos.get(id);
    if(todo != null) {
      todo.status = status;
      await isar.writeTxn(() async {
        await isar.todos.put(todo);
      });
    }
  }

  // Delete Todo
  Future<void> deleteTodo(Id id) async {
    await isar.writeTxn(() async {
      await isar.todos.delete(id);
    });
  }
}