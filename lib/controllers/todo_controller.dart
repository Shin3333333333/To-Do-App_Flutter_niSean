import 'package:flutter/material.dart';
import 'package:todo_app_nisean/models/todo_item.dart';
import 'package:todo_app_nisean/services/notification_service.dart';

class TodoController extends ChangeNotifier {
  final List<TodoItem> _todoItems = [];
  final NotificationService _notificationService = NotificationService();

  List<TodoItem> get todoItems => _todoItems;

  void addItem(String title, {DateTime? deadline}) {
    final newItem = TodoItem(
      title: title,
      deadline: deadline,
    );
    _todoItems.add(newItem);
    if (deadline != null) {
      _notificationService.scheduleNotification(
        id: newItem.hashCode,
        title: 'Todo Reminder',
        body: newItem.title,
        scheduledTime: deadline,
        payload: newItem.hashCode.toString(),
      );
    }
    notifyListeners();
  }

  void toggleTodoStatus(int index) {
    _todoItems[index].isDone = !_todoItems[index].isDone;

    // If the todo is now marked as done, cancel its scheduled notification.
    if (_todoItems[index].isDone) {
      _notificationService.cancelNotification(_todoItems[index].hashCode);
    }

    notifyListeners();
  }

  void removeItem(int index) {
    final item = _todoItems[index];
    _notificationService.cancelNotification(item.hashCode);
    _todoItems.removeAt(index);
    notifyListeners();
  }

  void removeItemById(int id) {
    _todoItems.removeWhere((item) => item.hashCode == id);
    notifyListeners();
  }
}