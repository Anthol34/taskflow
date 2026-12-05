import 'dart:async';

import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(
    this.items, {
    this.errorToThrow,
    this.pendingLoad,
    this.statusCode = 200,
  });

  final List<Task> items;
  Object? errorToThrow;
  Completer<List<Task>>? pendingLoad;
  int? statusCode;

  @override
  int? get lastStatusCode => errorToThrow == null ? statusCode : null;

  @override
  Future<List<Task>> getTasks() async {
    if (pendingLoad != null) {
      return pendingLoad!.future;
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return List.of(items);
  }

  @override
  Future<Task?> getTaskById(int id) async {
    for (final task in items) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final nextId = items.isEmpty
        ? 1
        : items.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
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
    items.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final index = items.indexWhere((item) => item.id == task.id);
    if (index >= 0) {
      items[index] = task;
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    items.removeWhere((task) => task.id == id);
  }
}

