import 'package:dio/dio.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';

export 'task_api_service.dart';

const demoTasks = [
  Task(
    id: 1,
    title: 'Diseñar arquitectura de TaskFlow',
    description: 'Estructurar capas y componentes principales',
    priority: 'Alta',
    isCompleted: true,
    userId: 1,
  ),
  Task(
    id: 2,
    title: 'Implementar listado dinámico',
    description: 'Construir tarjetas con ListView.builder',
    priority: 'Alta',
    isCompleted: false,
    userId: 1,
  ),
  Task(
    id: 3,
    title: 'Configurar navegación de tareas',
    description: 'Preparar flujo hacia el detalle por id',
    priority: 'Media',
    isCompleted: false,
    userId: 1,
  ),
  Task(
    id: 4,
    title: 'Conectar API REST de tareas',
    description: 'Integrar endpoints de sincronización remota',
    priority: 'Alta',
    isCompleted: false,
    userId: 1,
  ),
  Task(
    id: 5,
    title: 'Ejecutar análisis y pruebas',
    description: 'Garantizar calidad con flutter test y analyze',
    priority: 'Baja',
    isCompleted: true,
    userId: 1,
  ),
];

abstract class TaskRepository {
  Future<List<Task>> getTasks();
  Future<Task?> getTaskById(int id);
  Future<Task> createTask(String title, String description, String priority);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(int id);
  int? get lastStatusCode;
}

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository({required this.apiService});

  final TaskApiService apiService;
  int? _lastStatusCode;
  List<Task> _tasks = [];

  @override
  int? get lastStatusCode => _lastStatusCode;

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const TaskFailure('El servidor tardó demasiado en responder.');
      }
      final statusCode = error.response?.statusCode;
      if (statusCode != null) {
        throw TaskFailure('La API respondió con HTTP $statusCode.');
      }
      throw const TaskFailure('Revisa tu conexión a internet.');
    } on FormatException {
      throw const TaskFailure('La API devolvió datos inesperados.');
    } on TypeError {
      throw const TaskFailure('La API devolvió datos inesperados.');
    }
  }

  @override
  Future<List<Task>> getTasks() async {
    return _execute(() async {
      final result = await apiService.getTasks();
      _lastStatusCode = result.statusCode;
      _tasks = List.of(result.tasks);
      return List.unmodifiable(_tasks);
    });
  }

  @override
  Future<Task?> getTaskById(int id) async {
    try {
      return await apiService.getTaskById(id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    return _execute(() async {
      final response = await apiService.createTask(title);
      final hasCollision = _tasks.any((t) => t.id == response.id);
      final assignedId = hasCollision
          ? (_tasks.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1)
          : response.id;
      final task = Task(
        id: assignedId,
        title: title,
        description: description.isEmpty
            ? 'Sin descripción adicional'
            : description,
        priority: priority,
        isCompleted: false,
        userId: response.userId,
      );
      _tasks = [..._tasks, task];
      return task;
    });
  }

  @override
  Future<void> updateTask(Task task) async {
    return _execute(() async {
      await apiService.updateTask(task);
      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
    });
  }

  @override
  Future<void> deleteTask(int id) async {
    return _execute(() async {
      await apiService.deleteTask(id);
      _tasks = _tasks.where((task) => task.id != id).toList();
    });
  }
}

class LocalTaskRepository implements TaskRepository {
  final List<Task> _tasks = List.of(demoTasks);

  @override
  int? get lastStatusCode => 200;

  @override
  Future<List<Task>> getTasks() async {
    return List.unmodifiable(_tasks);
  }

  @override
  Future<Task?> getTaskById(int id) async {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final nextId = _tasks.isEmpty
        ? 1
        : _tasks.map((task) => task.id).reduce((a, b) => a > b ? a : b) + 1;
    final task = Task(
      id: nextId,
      title: title,
      description: description.isEmpty
          ? 'Sin descripción adicional'
          : description,
      priority: priority,
      isCompleted: false,
      userId: 1,
    );
    _tasks.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((task) => task.id == id);
  }
}
