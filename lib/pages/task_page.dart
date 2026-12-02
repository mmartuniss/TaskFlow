import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../widgets/add_task_form.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  static const _filters = ['Semua', 'Belum Selesai', 'Selesai'];

  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _openAddTaskForm(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddTaskForm(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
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
        backgroundColor: const Color(0xFF1D64EC),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () => _openAddTaskForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildLoadedContent(BuildContext context, String selectedFilter) {
    final filteredTasks = context.read<TaskCubit>().filteredTasks;
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final visibleTasks = normalizedQuery.isEmpty
        ? filteredTasks
        : filteredTasks
            .where((task) => task.title.toLowerCase().contains(normalizedQuery))
            .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari tugas...',
              fillColor: Colors.white,
              prefixIcon: const Icon(
                Icons.search,
                color: Color(0xFF64748B),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    )
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _filters.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _FilterPill(
                    label: _filters[i],
                    selected: selectedFilter == _filters[i],
                    onTap: () =>
                        context.read<TaskCubit>().filterByStatus(_filters[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: filteredTasks.isEmpty
              ? EmptyState(onAddTask: () => _openAddTaskForm(context))
              : visibleTasks.isEmpty
              ? _buildEmptySearchResult(context)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: visibleTasks.length,
                  itemBuilder: (context, index) {
                    final task = visibleTasks[index];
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

  Widget _buildEmptySearchResult(BuildContext context) {
    final theme = Theme.of(context);
    final queryText = _searchQuery.trim();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F0FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 46,
                color: Color(0xFF1D64EC),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tugas tidak ditemukan',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Tidak ada tugas yang cocok dengan "$queryText".',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _clearSearch,
              icon: const Icon(Icons.close),
              label: const Text('Reset Pencarian'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF1D64EC) : Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected
                  ? const Color(0xFF1D64EC)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF475569),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
