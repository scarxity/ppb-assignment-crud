import 'package:assignment_crud/controllers/todo_controller.dart';
import 'package:assignment_crud/models/todo.dart';
import 'package:assignment_crud/models/todo_database.dart';
import 'package:assignment_crud/views/add_todo_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeView extends StatelessWidget {
  final TodoDatabase database;
  const HomeView({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TodoController(database),
      child: Scaffold(
        appBar: AppBar(title: const Text("My Todos")),
        body: StreamBuilder<List<Todo>>(
          stream: database.fetchTodos(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final todos = snapshot.data ?? [];
            if (todos.isEmpty) {
              return const Center(
                child: Text("No todos yet. Create a new one."),
              );
            }

            return Consumer<TodoController>(
              builder: (context, controller, child) {
                return ListView.builder(
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    final isExpanded = controller.expandedTodoId == todo.id;

                    return TodoTile(
                      todo: todo,
                      isExpanded: isExpanded,
                      onTap: () => controller.toggleExpansion(todo.id),
                      onChangeStatus: () =>
                          controller.changeStatus(todo.id, todo.status),
                      onDelete: () => controller.deleteTodo(todo.id),
                    );
                  },
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddTodoView(database: database),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class TodoTile extends StatelessWidget {
  final Todo todo;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onChangeStatus;
  final VoidCallback onDelete;

  const TodoTile({
    super.key,
    required this.todo,
    required this.isExpanded,
    required this.onTap,
    required this.onChangeStatus,
    required this.onDelete,
  });

  String get statusText {
    switch (todo.status) {
      case TodoStatus.pending:
        return "Pending";
      case TodoStatus.inProgress:
        return "In Progress";
      case TodoStatus.completed:
        return "Completed";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    todo.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Chip(label: Text(statusText)),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 8),
                Text(todo.description),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: onChangeStatus,
                      child: const Text("Change Status"),
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete, color: Colors.red),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
