import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../models/task_model.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  static const _priorities = ['Tinggi', 'Sedang', 'Rendah'];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        return switch (state) {
          TaskInitial() => const Center(child: CircularProgressIndicator()),
          TaskLoading() => const Center(child: CircularProgressIndicator()),
          TaskLoaded(:final tasks) => _buildContent(context, tasks),
          TaskError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
        };
      },
    );
  }

  Widget _buildContent(BuildContext context, List<Task> tasks) {
    final totalTasks = tasks.length;
    final completedTasks = tasks.where((task) => task.isCompleted).length;
    final pendingTasks = totalTasks - completedTasks;
    final completionRate = totalTasks == 0 ? 0.0 : completedTasks / totalTasks;
    final completionPercent = (completionRate * 100).round();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progres Penyelesaian',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      '$completionPercent%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: completionRate,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$completedTasks dari $totalTasks tugas telah selesai',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Total Tugas',
                value: '$totalTasks',
                icon: Icons.assignment_outlined,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Selesai',
                value: '$completedTasks',
                icon: Icons.check_circle_outline,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Belum Selesai',
                value: '$pendingTasks',
                icon: Icons.pending_actions_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Rincian Berdasarkan Prioritas',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < _priorities.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _buildPriorityTile(context, tasks, _priorities[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityTile(
    BuildContext context,
    List<Task> tasks,
    String priority,
  ) {
    final matchingTasks =
        tasks.where((task) => task.priority == priority).toList();
    final total = matchingTasks.length;
    final completed = matchingTasks.where((task) => task.isCompleted).length;

    return ListTile(
      leading: const Icon(Icons.flag_outlined),
      title: Text('Prioritas $priority'),
      subtitle: Text('$completed selesai dari $total tugas'),
      trailing: Text(
        '$total',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
