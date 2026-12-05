import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  group('Task model', () {
    test('fromJson convierte completed y completa campos ausentes', () {
      final task = Task.fromJson({
        'id': 7,
        'title': 'Preparar demo',
        'completed': true,
        'userId': 1,
      });

      expect(task.id, 7);
      expect(task.title, 'Preparar demo');
      expect(task.isCompleted, isTrue);
      expect(task.description, 'Sin descripción adicional');
      expect(task.priority, 'Media');
      expect(task.userId, 1);
    });

    test('copyWith actualiza solo los campos indicados', () {
      const original = Task(
        id: 1,
        title: 'Original',
        description: 'Detalle',
        priority: 'Alta',
        isCompleted: false,
        userId: 2,
      );

      final updated = original.copyWith(title: 'Editada', isCompleted: true);

      expect(updated.id, 1);
      expect(updated.title, 'Editada');
      expect(updated.description, 'Detalle');
      expect(updated.priority, 'Alta');
      expect(updated.isCompleted, isTrue);
      expect(updated.userId, 2);
    });
  });
}
