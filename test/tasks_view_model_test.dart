import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  group('TasksViewModel', () {
    test('lista vacía después de cargar cero tareas', () async {
      final model = TasksViewModel(repository: FakeTaskRepository([]));
      await model.loadTasks();

      expect(model.isLoading, isFalse);
      expect(model.isEmpty, isTrue);
      expect(model.errorMessage, isNull);
      expect(model.tasks, isEmpty);
    });

    test('expone mensaje claro cuando Repository lanza TaskFailure', () async {
      final fake = FakeTaskRepository(
        [],
        errorToThrow: const TaskFailure('Revisa tu conexión a internet.'),
      );
      final model = TasksViewModel(repository: fake);
      await model.loadTasks();

      expect(model.isLoading, isFalse);
      expect(model.tasks, isEmpty);
      expect(model.errorMessage, 'Revisa tu conexión a internet.');
    });

    test('createTask, updateTask y deleteTask actualizan el estado', () async {
      final initialTask = const Task(
        id: 1,
        title: 'Inicial',
        description: 'Desc',
        priority: 'Media',
        isCompleted: false,
        userId: 1,
      );
      final model = TasksViewModel(
        repository: FakeTaskRepository([initialTask]),
      );
      await model.loadTasks();

      await model.createTask('Nueva', 'Detalle', 'Alta');
      expect(model.tasks.length, 2);

      await model.updateTask(
        model.tasks.first.copyWith(title: 'Actualizada', isCompleted: true),
      );
      expect(model.tasks.first.title, 'Actualizada');
      expect(model.tasks.first.isCompleted, isTrue);

      await model.deleteTask(1);
      expect(model.tasks.length, 1);
      expect(model.tasks.first.title, 'Nueva');
    });

    test('filtra por texto, estado y prioridad sin alterar tasks', () async {
      final items = const [
        Task(
          id: 1,
          title: 'Diseñar UI',
          description: 'Mockups',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        Task(
          id: 2,
          title: 'Diseñar API',
          description: 'Endpoints',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
        Task(
          id: 3,
          title: 'Escribir pruebas',
          description: 'Tests',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
      ];
      final model = TasksViewModel(repository: FakeTaskRepository(items));
      await model.loadTasks();

      model.setQuery('diseñar');
      expect(model.visibleTasks.length, 2);

      model.setOnlyPending(true);
      expect(model.visibleTasks.length, 1);
      expect(model.visibleTasks.first.id, 1);

      model.setPriorityFilter('Baja');
      expect(model.visibleTasks, isEmpty);

      model.clearFilters();
      expect(model.visibleTasks.length, 3);
      expect(model.tasks.length, 3);
    });
  });
}
