class TodoItem {
  String title;
  bool isDone;
  DateTime? deadline;

  TodoItem({required this.title, this.isDone = false, this.deadline});
}