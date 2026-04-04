import 'package:assignment_crud/models/todo.dart';
import 'package:assignment_crud/models/todo_database.dart';
import 'package:flutter/material.dart';

class TodoController extends ChangeNotifier {
  final TodoDatabase database;
  int? _expandedTodoId;

  TodoController(this.database);

  int? get expandedTodoId => _expandedTodoId;

  void toggleExpansion(int? id) {
    _expandedTodoId = _expandedTodoId == id ? null : id;
    notifyListeners();
  }

  void changeStatus(int id, TodoStatus currentStatus) {
    TodoStatus nextStatus;
    if (currentStatus == TodoStatus.pending) {
      nextStatus = TodoStatus.inProgress;
    } else if (currentStatus == TodoStatus.inProgress) {
      nextStatus = TodoStatus.completed;
    } else {
      nextStatus = TodoStatus.pending;
    }

    database.toggleStatus(id, nextStatus);
  }

  void deleteTodo(int id) {
    database.deleteTodo(id);
    if (_expandedTodoId == id) {
      _expandedTodoId = null;
      notifyListeners();
    }
  }
}
