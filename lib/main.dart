import 'package:assignment_crud/models/todo.dart';
import 'package:assignment_crud/models/todo_database.dart';
import 'package:assignment_crud/pages/add_todo_page.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();

  final isar = await Isar.open(
    [TodoSchema],
    directory: dir.path,
  );

  runApp(MainApp(isar: isar));
}

class MainApp extends StatelessWidget {
  final Isar isar;
  const MainApp({super.key, required this.isar});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: HomeScreen(database: TodoDatabase(isar)),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final TodoDatabase database;
  const HomeScreen({super.key, required this.database});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _expandedTodoId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Todos")),
      body: StreamBuilder<List<Todo>>(
        stream: widget.database.fetchTodos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final todos = snapshot.data ?? [];
          if (todos.isEmpty) {
            return const Center(child: Text("No todos yet. Create a new one."));
          }

          return ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              final isExpanded = _expandedTodoId == todo.id;

              return TodoTile(
                todo: todo,
                isExpanded: isExpanded,
                onTap: () {
                  setState(() {
                    _expandedTodoId = isExpanded ? null : todo.id;
                  });
                },
                onChangeStatus: () {
                  TodoStatus nextStatus;
                  if (todo.status == TodoStatus.pending) {
                    nextStatus = TodoStatus.inProgress;
                  } else if (todo.status == TodoStatus.inProgress) {
                    nextStatus = TodoStatus.completed;
                  } else {
                    nextStatus = TodoStatus.pending;
                  }

                  widget.database.toggleStatus(todo.id, nextStatus);
                },
                onDelete: () {
                  widget.database.deleteTodo(todo.id);

                  if (isExpanded) {
                    setState(() => _expandedTodoId = null);
                  }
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
              builder: (context) => AddTodoPage(database: widget.database),
            ),
          );
        },
        child: const Icon(Icons.add),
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

  const TodoTile({super.key, required this.todo, required this.isExpanded, required this.onTap, required this.onChangeStatus, required this.onDelete});

  String get statusText {
    switch (todo.status) {
      case TodoStatus.pending: return "Pending";
      case TodoStatus.inProgress: return "In Progress";
      case TodoStatus.completed: return "Completed";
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
                  Text(todo.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                    TextButton(onPressed: onChangeStatus, child: const Text("Change Status")),
                    IconButton(onPressed: onDelete, icon: const Icon(Icons.delete, color: Colors.red)),
                  ],
                )
              ]
            ]
          )
        ),
      )
    );
  }
}
