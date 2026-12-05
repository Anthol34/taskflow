import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int taskId;

  Future<void> _saveTitleUpdate(
    BuildContext context,
    Task task,
    String newTitle,
  ) async {
    try {
      await context.read<TasksViewModel>().updateTask(
        task.copyWith(title: newTitle),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea actualizada')));
      }
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            action: SnackBarAction(
              label: 'Reintentar',
              onPressed: () => _saveTitleUpdate(context, task, newTitle),
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo actualizar la tarea.')),
        );
      }
    }
  }

  Future<void> _editTitle(BuildContext context, Task task) async {
    final controller = TextEditingController(text: task.title);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar título'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Título',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (!context.mounted || newTitle == null) return;
    if (newTitle.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El título debe tener al menos 3 caracteres.'),
        ),
      );
      return;
    }

    await _saveTitleUpdate(context, task, newTitle);
  }

  Future<void> _toggleCompleted(BuildContext context, Task task) async {
    try {
      await context.read<TasksViewModel>().updateTask(
        task.copyWith(isCompleted: !task.isCompleted),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              !task.isCompleted
                  ? 'Tarea marcada como completada'
                  : 'Tarea marcada como pendiente',
            ),
          ),
        );
      }
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            action: SnackBarAction(
              label: 'Reintentar',
              onPressed: () => _toggleCompleted(context, task),
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo cambiar el estado.')),
        );
      }
    }
  }

  Future<void> _performDelete(BuildContext context, Task task) async {
    try {
      await context.read<TasksViewModel>().deleteTask(task.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea eliminada')));
        context.pop();
      }
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            action: SnackBarAction(
              label: 'Reintentar',
              onPressed: () => _performDelete(context, task),
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar la tarea.')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Eliminar "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await _performDelete(context, task);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final Task? task = viewModel.findTask(taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detalle de tarea'),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No se encontró la tarea seleccionada.'),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => context.pop(),
                child: const Text('Volver al listado'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea'), centerTitle: true),
      body: Column(
        children: [
          if (viewModel.isSaving) const LinearProgressIndicator(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(task.description),
                  const SizedBox(height: 16),
                  Chip(
                    avatar: Icon(
                      task.isCompleted ? Icons.check_circle : Icons.pending,
                      size: 18,
                      color: task.isCompleted ? Colors.green : Colors.orange,
                    ),
                    label: Text('Prioridad: ${task.priority}'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    task.isCompleted
                        ? 'Estado: completada'
                        : 'Estado: pendiente',
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: viewModel.isSaving
                            ? null
                            : () => _editTitle(context, task),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar título'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: viewModel.isSaving
                            ? null
                            : () => _toggleCompleted(context, task),
                        icon: Icon(
                          task.isCompleted
                              ? Icons.undo
                              : Icons.check_circle_outline,
                        ),
                        label: Text(
                          task.isCompleted
                              ? 'Marcar pendiente'
                              : 'Marcar completada',
                        ),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: viewModel.isSaving
                            ? null
                            : () => _confirmDelete(context, task),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                      ),
                    ],
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Volver al listado'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
