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
    final theme = Theme.of(context);
    final status = task.isCompleted ? 'Selesai' : 'Belum selesai';

    return Card(
      margin: margin,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Checkbox(
          value: task.isCompleted,
          shape: const CircleBorder(),
          activeColor: const Color(0xFF1D64EC),
          onChanged: (_) => onToggleStatus(),
        ),
        title: Text(
          task.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: task.isCompleted
                ? const Color(0xFF94A3B8)
                : const Color(0xFF0F172A),
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PriorityBadge(priority: task.priority),
              const SizedBox(height: 4),
              Text(
                'Prioritas: ${task.priority} · Status: $status',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: 'Hapus tugas',
          onPressed: onDelete,
          color: const Color(0xFF94A3B8),
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor) = switch (priority) {
      'Tinggi' => (const Color(0xFFFEE2E2), const Color(0xFFDC2626)),
      'Sedang' => (const Color(0xFFFEF3C7), const Color(0xFFD97706)),
      _ => (const Color(0xFFDCFCE7), const Color(0xFF16A34A)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fgColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            priority,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
