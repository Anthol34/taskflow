import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

class TasksViewModel extends ChangeNotifier {
  TasksViewModel({required this.repository}) {
    loadTasks();
  }

  final TaskRepository repository;

  List<Task> _tasks = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  int? _statusCode;
  Future<void>? _inFlightLoad;

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  int? get statusCode => _statusCode;
  bool get isEmpty => !_isLoading && _errorMessage == null && _tasks.isEmpty;

  Future<void> loadTasks() {
    if (_inFlightLoad != null) return _inFlightLoad!;
    _inFlightLoad = _performLoad().whenComplete(() {
      _inFlightLoad = null;
    });
    return _inFlightLoad!;
  }

  Future<void> _performLoad() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await repository.getTasks();
      _statusCode = repository.lastStatusCode;
    } on TaskFailure catch (failure) {
      _tasks = [];
      _statusCode = null;
      _errorMessage = failure.message;
    } catch (error) {
      _tasks = [];
      _statusCode = null;
      _errorMessage = 'Ocurrió un problema inesperado.';
      debugPrint('Error inesperado: $error');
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
    if (_isSaving) return;
    _isSaving = true;
    notifyListeners();

    try {
      final created = await repository.createTask(title, description, priority);
      _tasks = [..._tasks, created];
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> updateTask(Task task) async {
    if (_isSaving) return;
    _isSaving = true;
    notifyListeners();

    try {
      await repository.updateTask(task);
      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    if (_isSaving) return;
    _isSaving = true;
    notifyListeners();

    try {
      await repository.deleteTask(id);
      _tasks = _tasks.where((task) => task.id != id).toList();
    } finally {
      _isSaving = false;
      notifyListeners();
    }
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
