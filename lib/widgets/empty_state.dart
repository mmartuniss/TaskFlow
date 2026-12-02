import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.onAddTask});

  final VoidCallback? onAddTask;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F0FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_turned_in_outlined,
                size: 54,
                color: Color(0xFF1D64EC),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum ada tugas',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan tugas untuk mulai mengatur aktivitasmu.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
            if (onAddTask != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAddTask,
                icon: const Icon(Icons.add_task),
                label: const Text('Tambah Tugas'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
