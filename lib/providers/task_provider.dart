import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _darkMode = false;
  int _activeTab = 0;
  int _nextId = 10;

  List<Task> get tasks => _tasks;
  bool get darkMode => _darkMode;
  int get activeTab => _activeTab;

  TaskProvider() {
    _loadData();
  }

  void _initSeedData() {
    final now = DateTime.now();
    _tasks = [
      Task(id: 1, text: 'Reunião com equipe de design', completed: false, permanent: false, dueDate: Task.todayKey()),
      Task(id: 2, text: 'Revisar proposta do cliente', completed: false, permanent: false, dueDate: Task.todayKey()),
      Task(id: 3, text: 'Atualizar documentação', completed: true, permanent: false, dueDate: Task.todayKey()),
      Task(id: 4, text: 'Ligar para fornecedor', completed: false, permanent: true, dueDate: Task.toDateKey(now.add(const Duration(days: 1)))),
      Task(id: 5, text: 'Enviar relatório mensal', completed: false, permanent: false, dueDate: Task.toDateKey(now.add(const Duration(days: 2)))),
      Task(id: 6, text: 'Code review do PR #42', completed: true, permanent: false, dueDate: Task.toDateKey(now.subtract(const Duration(days: 1)))),
      Task(id: 7, text: 'Sprint planning', completed: false, permanent: false, dueDate: Task.toDateKey(now.add(const Duration(days: 3)))),
      Task(id: 8, text: 'Pagar conta de luz', completed: false, permanent: false, dueDate: Task.toDateKey(now.subtract(const Duration(days: 2)))),
      Task(id: 9, text: 'Comprar mantimentos', completed: true, permanent: false, dueDate: Task.toDateKey(now.add(const Duration(days: 5)))),
    ];
    _nextId = 10;
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = prefs.getString('tasks');
    _darkMode = prefs.getBool('darkMode') ?? false;
    final savedNextId = prefs.getInt('nextId');

    if (tasksJson != null) {
      final List<dynamic> decoded = json.decode(tasksJson) as List<dynamic>;
      _tasks = decoded.map((e) => Task.fromMap(e as Map<String, dynamic>)).toList();
      _nextId = savedNextId ?? (_tasks.isEmpty ? 10 : _tasks.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1);
    } else {
      _initSeedData();
      await _saveData();
    }
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = json.encode(_tasks.map((t) => t.toMap()).toList());
    await prefs.setString('tasks', tasksJson);
    await prefs.setBool('darkMode', _darkMode);
    await prefs.setInt('nextId', _nextId);
  }

  void setActiveTab(int tab) {
    _activeTab = tab;
    notifyListeners();
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
    _saveData();
  }

  void addTask({required String text, required String dueDate, required bool permanent}) {
    _tasks.add(Task(
      id: _nextId++,
      text: text,
      completed: false,
      permanent: permanent,
      dueDate: dueDate,
    ));
    notifyListeners();
    _saveData();
  }

  void toggleTask(int id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx] = _tasks[idx].copyWith(completed: !_tasks[idx].completed);
      notifyListeners();
      _saveData();
    }
  }

  void deleteTask(int id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    _saveData();
  }

  void editTask(int id, String newText) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx] = _tasks[idx].copyWith(text: newText);
      notifyListeners();
      _saveData();
    }
  }

  void clearCompleted() {
    _tasks.removeWhere((t) => t.completed && !t.permanent);
    notifyListeners();
    _saveData();
  }
}
