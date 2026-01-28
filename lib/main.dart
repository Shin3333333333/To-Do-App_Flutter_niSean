import 'package:flutter/material.dart';
import 'package:todo_app_nisean/services/notification_service.dart';
import 'package:todo_app_nisean/views/todo_list_view.dart';
import 'package:todo_app_nisean/controllers/todo_controller.dart';

final TodoController todoController = TodoController();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init((id) {
    todoController.removeItemById(id);
  });
  // TEMP: show a test notification on app start to verify setup.
  await NotificationService().showImmediateTestNotification();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: TodoListView(controller: todoController),
    );
  }
}