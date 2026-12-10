import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskSearchControls extends StatefulWidget {
  const TaskSearchControls({super.key});

  @override
  State<TaskSearchControls> createState() => _TaskSearchControlsState();
}

class _TaskSearchControlsState extends State<TaskSearchControls> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<TasksViewModel>().query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksViewModel>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Buscar por título',
              hintText: 'Ej. delectus, arquitectura...',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: model.query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Limpiar búsqueda',
                      onPressed: () {
                        _searchController.clear();
                        context.read<TasksViewModel>().setQuery('');
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
            ),
            onChanged: context.read<TasksViewModel>().setQuery,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                label: const Text('Solo pendientes'),
                selected: model.onlyPending,
                onSelected: context.read<TasksViewModel>().setOnlyPending,
              ),
              for (final priority in const ['Alta', 'Media', 'Baja'])
                ChoiceChip(
                  label: Text(priority),
                  selected: model.priorityFilter == priority,
                  onSelected: (selected) {
                    context.read<TasksViewModel>().setPriorityFilter(
                      selected ? priority : null,
                    );
                  },
                ),
              if (model.hasActiveFilters)
                TextButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    context.read<TasksViewModel>().clearFilters();
                  },
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                  label: const Text('Limpiar filtros'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

