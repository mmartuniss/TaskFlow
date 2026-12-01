import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../widgets/add_task_form.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

class TaskPage extends StatelessWidget {
  const TaskPage({super.key});

  static const _filters = ['Semua', 'Belum Selesai', 'Selesai'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          return switch (state) {
            TaskInitial() => const Center(child: CircularProgressIndicator()),
            TaskLoading() => const Center(child: CircularProgressIndicator()),
            TaskLoaded(:final selectedFilter) => _buildLoadedContent(
              context,
              selectedFilter,
            ),
            TaskError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(message, textAlign: TextAlign.center),
              ),
            ),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah tugas',
        onPressed: () {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (context) => const AddTaskForm(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildLoadedContent(BuildContext context, String selectedFilter) {
    final tasks = context.read<TaskCubit>().filteredTasks;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SegmentedButton<String>(
            segments: _filters
                .map(
                  (filter) =>
                      ButtonSegment<String>(value: filter, label: Text(filter)),
                )
                .toList(),
            selected: {selectedFilter},
            onSelectionChanged: (selection) {
              context.read<TaskCubit>().filterByStatus(selection.first);
            },
          ),
        ),
        Expanded(
          child: tasks.isEmpty
              ? const EmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final cubit = context.read<TaskCubit>();
                    return TaskCard(
                      task: task,
                      margin: const EdgeInsets.only(bottom: 12),
                      onToggleStatus: () => cubit.toggleTaskStatus(task.id),
                      onDelete: () => cubit.deleteTask(task.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
