import 'package:flutter/material.dart';

class TaskProvider with ChangeNotifier {
  List<Map<String, dynamic>> tasks = [];

  void addTask(String title) {
    tasks.add({
      "title": title,
      "done": false,
      "createdAt": DateTime.now().toString(),
    });
    notifyListeners();
  }

  void updateTask(int index, String title) {
    tasks[index]["title"] = title;
    notifyListeners();
  }

  void deleteTask(int index) {
    tasks.removeAt(index);
    notifyListeners();
  }

  void toggleTask(int index, bool value) {
    tasks[index]["done"] = value;
    notifyListeners();
  }

  void clearAll() {
    tasks.clear();
    notifyListeners();
  }
}