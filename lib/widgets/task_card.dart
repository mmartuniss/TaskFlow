import 'package:flutter/material.dart';

import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleStatus,
    required this.onDelete,
    this.margin,
  });

  final Task task;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final status = task.isCompleted ? 'Selesai' : 'Belum selesai';

    return Card(
      margin: margin,
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggleStatus(),
        ),
        title: Text(task.title),
        subtitle: Text('Prioritas: ${task.priority} · Status: $status'),
        trailing: IconButton(
          tooltip: 'Hapus tugas',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}
