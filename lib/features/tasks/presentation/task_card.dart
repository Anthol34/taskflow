import 'package:flutter/material.dart';

import '../domain/task.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, this.onTap});

  final Task task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final statusLabel = task.isCompleted ? 'Completada' : 'Pendiente';

    return Semantics(
      button: onTap != null,
      label: '${task.title}, prioridad ${task.priority}, estado $statusLabel',
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: Icon(
            task.isCompleted
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: task.isCompleted ? Colors.green : null,
            semanticLabel: statusLabel,
          ),
          title: Text(task.title),
          subtitle: Text(
            '${task.priority} · $statusLabel · ${task.description}',
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
