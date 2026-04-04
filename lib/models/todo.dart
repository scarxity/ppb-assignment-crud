import 'package:isar/isar.dart';

part 'todo.g.dart';

enum TodoStatus { completed, inProgress, pending }

@Collection()
class Todo {
  Id id = Isar.autoIncrement;
  late String title;
  late String description;
  
  @enumerated
  TodoStatus status = TodoStatus.pending;
}