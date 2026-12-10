import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_view.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  group('Widgets de TaskFlow', () {
    testWidgets('formulario valida título vacío y longitud mínima', (
      tester,
    ) async {
      final model = TasksViewModel(repository: FakeTaskRepository([]));
      await model.loadTasks();

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>.value(
          value: model,
          child: const MaterialApp(home: TaskFormScreen()),
        ),
      );

      await tester.tap(find.text('Guardar'));
      await tester.pump();
      expect(find.text('Ingresa un título para la tarea.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Ab');
      await tester.tap(find.text('Guardar'));
      await tester.pump();
      expect(
        find.text('El título debe tener al menos 3 caracteres.'),
        findsOneWidget,
      );
    });

    testWidgets('lista muestra indicador de carga y luego estado vacío', (
      tester,
    ) async {
      final completer = Completer<List<Task>>();
      final model = TasksViewModel(
        repository: FakeTaskRepository([], pendingLoad: completer),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>.value(
          value: model,
          child: const MaterialApp(home: TaskListScreen()),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Consultando tareas desde la API...'), findsOneWidget);

      completer.complete([]);
      await tester.pumpAndSettle();

      expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
      expect(find.text('Actualizar'), findsOneWidget);
    });

    testWidgets('lista muestra error y recupera datos al pulsar Reintentar', (
      tester,
    ) async {
      final fake = FakeTaskRepository(
        [],
        errorToThrow: const TaskFailure('Revisa tu conexión a internet.'),
      );
      final model = TasksViewModel(repository: fake);
      await model.loadTasks();

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>.value(
          value: model,
          child: const MaterialApp(home: TaskListScreen()),
        ),
      );

      expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);

      fake.errorToThrow = null;
      fake.items.add(
        const Task(
          id: 10,
          title: 'Tarea recuperada',
          description: 'Descripción de prueba',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
      );

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Tarea recuperada'), findsOneWidget);
      expect(find.text('HTTP 200'), findsOneWidget);
    });

    testWidgets(
      'búsqueda y filtros muestran sin resultados y permiten limpiar',
      (tester) async {
        final fake = FakeTaskRepository([
          const Task(
            id: 1,
            title: 'Comprar pan',
            description: 'Mercado',
            priority: 'Alta',
            isCompleted: false,
            userId: 1,
          ),
          const Task(
            id: 2,
            title: 'Enviar informe',
            description: 'Trabajo',
            priority: 'Media',
            isCompleted: true,
            userId: 1,
          ),
        ]);
        final model = TasksViewModel(repository: fake);
        await model.loadTasks();

        await tester.pumpWidget(
          ChangeNotifierProvider<TasksViewModel>.value(
            value: model,
            child: const MaterialApp(home: TaskListScreen()),
          ),
        );

        expect(find.text('Comprar pan'), findsOneWidget);
        expect(find.text('Enviar informe'), findsOneWidget);

        await tester.tap(find.text('Solo pendientes'));
        await tester.pumpAndSettle();
        expect(find.text('Comprar pan'), findsOneWidget);
        expect(find.text('Enviar informe'), findsNothing);

        await tester.enterText(find.byType(TextField), 'inexistente');
        await tester.pumpAndSettle();
        expect(
          find.text('No hay resultados para estos filtros.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Limpiar filtros'));
        await tester.pumpAndSettle();
        expect(find.text('Comprar pan'), findsOneWidget);
        expect(find.text('Enviar informe'), findsOneWidget);
      },
    );

    testWidgets(
      'búsqueda y filtros muestran sin resultados y permiten limpiar',
      (tester) async {
        final fake = FakeTaskRepository([
          const Task(
            id: 1,
            title: 'Comprar pan',
            description: 'Mercado',
            priority: 'Alta',
            isCompleted: false,
            userId: 1,
          ),
          const Task(
            id: 2,
            title: 'Enviar informe',
            description: 'Trabajo',
            priority: 'Media',
            isCompleted: true,
            userId: 1,
          ),
        ]);
        final model = TasksViewModel(repository: fake);
        await model.loadTasks();

        await tester.pumpWidget(
          ChangeNotifierProvider<TasksViewModel>.value(
            value: model,
            child: const MaterialApp(home: TaskListScreen()),
          ),
        );

        expect(find.text('Comprar pan'), findsOneWidget);
        expect(find.text('Enviar informe'), findsOneWidget);

        await tester.tap(find.text('Solo pendientes'));
        await tester.pumpAndSettle();
        expect(find.text('Comprar pan'), findsOneWidget);
        expect(find.text('Enviar informe'), findsNothing);

        await tester.enterText(find.byType(TextField), 'inexistente');
        await tester.pumpAndSettle();
        expect(
          find.text('No hay resultados para estos filtros.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Limpiar filtros'));
        await tester.pumpAndSettle();
        expect(find.text('Comprar pan'), findsOneWidget);
        expect(find.text('Enviar informe'), findsOneWidget);
      },
    );
  });
}
