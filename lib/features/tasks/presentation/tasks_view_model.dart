import 'package:flutter/foundation.dart';

import '../data/task_repository.dart';
import '../domain/task.dart';

class TasksViewModel extends ChangeNotifier {
  TasksViewModel({required this.repository}) {
    loadTasks();
  }

  final TaskRepository repository;

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _statusCode;

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get statusCode => _statusCode;
  bool get isEmpty => !_isLoading && _errorMessage == null && _tasks.isEmpty;

  Future<void> loadTasks() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await repository.getTasks();
      _statusCode = repository.lastStatusCode;
    } catch (error) {
      _tasks = [];
      _statusCode = null;
      _errorMessage = 'No se pudieron cargar las tareas.';
      debugPrint('Error al cargar tareas: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final created = await repository.createTask(title, description, priority);
    _tasks = [..._tasks, created];
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await repository.updateTask(task);
    _tasks = [
      for (final item in _tasks)
        if (item.id == task.id) task else item,
    ];
    notifyListeners();
  }

  Future<void> deleteTask(int id) async {
    await repository.deleteTask(id);
    _tasks = _tasks.where((task) => task.id != id).toList();
    notifyListeners();
  }

  Task? findTask(int? id) {
    if (id == null) return null;
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  Future<Task?> getTaskById(int id) async {
    return await repository.getTaskById(id);
  }
}
