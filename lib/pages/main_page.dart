import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../models/task_model.dart';
import 'statistics_page.dart';
import 'task_page.dart';

enum _ActivityType { added, completed, uncompleted, deleted }

class _ActivityLogItem {
  const _ActivityLogItem({
    required this.type,
    required this.message,
    required this.timestamp,
  });

  final _ActivityType type;
  final String message;
  final DateTime timestamp;
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  List<Task>? _previousTasks;
  final List<_ActivityLogItem> _activities = [];
  bool _hasUnreadActivities = false;

  void _handleStateChange(BuildContext context, TaskState state) {
    switch (state) {
      case TaskInitial():
      case TaskLoading():
        _previousTasks = null;
      case TaskError(:final message):
        _previousTasks = null;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(child: Text(message)),
                ],
              ),
            ),
          );
      case TaskLoaded(:final tasks):
        _recordTaskActivities(tasks);
    }
  }

  void _recordTaskActivities(List<Task> currentTasks) {
    final previousTasks = _previousTasks;
    _previousTasks = currentTasks;

    // Initial load or retry baseline should not create activity items.
    if (previousTasks == null) return;

    final prevById = {for (final task in previousTasks) task.id: task};
    final currById = {for (final task in currentTasks) task.id: task};
    final now = DateTime.now();
    final newEntries = <_ActivityLogItem>[];

    for (final task in currentTasks) {
      if (!prevById.containsKey(task.id)) {
        newEntries.add(
          _ActivityLogItem(
            type: _ActivityType.added,
            message: 'Tugas "${task.title}" berhasil ditambahkan',
            timestamp: now,
          ),
        );
      } else {
        final prevTask = prevById[task.id]!;
        if (prevTask.isCompleted != task.isCompleted) {
          newEntries.add(
            _ActivityLogItem(
              type: task.isCompleted
                  ? _ActivityType.completed
                  : _ActivityType.uncompleted,
              message: task.isCompleted
                  ? 'Tugas "${task.title}" ditandai selesai'
                  : 'Tugas "${task.title}" ditandai belum selesai',
              timestamp: now,
            ),
          );
        }
      }
    }

    for (final task in previousTasks) {
      if (!currById.containsKey(task.id)) {
        newEntries.add(
          _ActivityLogItem(
            type: _ActivityType.deleted,
            message: 'Tugas "${task.title}" dihapus',
            timestamp: now,
          ),
        );
      }
    }

    if (newEntries.isEmpty) return;

    setState(() {
      _activities.insertAll(0, newEntries);
      _hasUnreadActivities = true;
    });
  }

  void _openActivityCenter() {
    if (_hasUnreadActivities) {
      setState(() {
        _hasUnreadActivities = false;
      });
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.65,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.notifications_active_outlined,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Aktivitas',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          if (_activities.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _activities.clear();
                                  _hasUnreadActivities = false;
                                });
                                setSheetState(() {});
                              },
                              child: const Text(
                                'Bersihkan',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          IconButton(
                            tooltip: 'Tutup',
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: _activities.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 32,
                                    backgroundColor: Color(0xFFE8F0FE),
                                    child: Icon(
                                      Icons.notifications_none_rounded,
                                      size: 32,
                                      color: Color(0xFF1D64EC),
                                    ),
                                  ),
                                  SizedBox(height: 14),
                                  Text(
                                    'Belum ada aktivitas',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Aktivitas penambahan, perubahan status, dan penghapusan tugas akan muncul di sini.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.all(16),
                              itemCount: _activities.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 1,
                                color: Color(0xFFE2E8F0),
                              ),
                              itemBuilder: (context, index) {
                                final item = _activities[index];
                                return _ActivityTile(item: item);
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskCubit, TaskState>(
      listener: _handleStateChange,
      child: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          return switch (state) {
            TaskInitial() => _buildLoadingScreen(context),
            TaskLoading() => _buildLoadingScreen(context),
            TaskLoaded() => _buildLoadedScreen(context),
            TaskError(:final message) => _buildErrorScreen(context, message),
          };
        },
      ),
    );
  }

  Widget _buildHeader({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF1D64EC), size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'TaskFlow',
                      style: TextStyle(
                        color: Color(0xFFDBEAFE),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFFE0ECFF),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(
            icon: Icons.check_box_rounded,
            title: 'Memuat Tugas',
            subtitle: 'Menyiapkan ruang kerja Anda',
          ),
          const Expanded(
            child: Center(
              child: Card(
                margin: EdgeInsets.all(24),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(
                        'Memuat daftar tugas...',
                        style: TextStyle(
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedScreen(BuildContext context) {
    final isTaskTab = _selectedIndex == 0;

    return Scaffold(
      body: Column(
        children: [
          _buildHeader(
            icon: isTaskTab ? Icons.check_box_rounded : Icons.bar_chart_rounded,
            title: isTaskTab ? 'Task List' : 'Productivity Statistics',
            subtitle: isTaskTab
                ? 'Kelola tugasmu agar lebih produktif'
                : 'Tetap semangat menyelesaikan tugas!',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Aktivitas',
                  onPressed: _openActivityCenter,
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                      ),
                      if (_hasUnreadActivities)
                        Positioned(
                          right: -1,
                          top: -1,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF1D4ED8),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    if (value == 'simulate_error') {
                      context.read<TaskCubit>().simulateError();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'simulate_error',
                      child: Text('Simulasi Gagal Muat'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: const [TaskPage(), StatisticsPage()],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: NavigationBar(
          backgroundColor: Colors.white,
          elevation: 0,
          indicatorColor: const Color(0xFFE0EAFF),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.checklist_outlined),
              selectedIcon: Icon(Icons.checklist, color: Color(0xFF1D64EC)),
              label: 'Task List',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart, color: Color(0xFF1D64EC)),
              label: 'Productivity Statistics',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String message) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          _buildHeader(
            icon: Icons.check_box_rounded,
            title: 'Terjadi Kendala',
            subtitle: 'Gagal memuat data aplikasi',
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 108,
                          height: 108,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8F0FE),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.wifi_off_rounded,
                            size: 52,
                            color: Color(0xFF1D64EC),
                          ),
                        ),
                        const Positioned(
                          right: 2,
                          bottom: 2,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.error_rounded,
                              color: Color(0xFFEF4444),
                              size: 26,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Gagal memuat data',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF64748B),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        context.read<TaskCubit>().loadInitialTasks();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item});

  final _ActivityLogItem item;

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final (icon, bgColor, fgColor) = switch (item.type) {
      _ActivityType.added => (
        Icons.add_task_rounded,
        const Color(0xFFE0EAFF),
        const Color(0xFF1D64EC),
      ),
      _ActivityType.completed => (
        Icons.check_circle_outline_rounded,
        const Color(0xFFDCFCE7),
        const Color(0xFF16A34A),
      ),
      _ActivityType.uncompleted => (
        Icons.replay_rounded,
        const Color(0xFFFEF3C7),
        const Color(0xFFD97706),
      ),
      _ActivityType.deleted => (
        Icons.delete_outline_rounded,
        const Color(0xFFFEE2E2),
        const Color(0xFFDC2626),
      ),
    };

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatar(
        backgroundColor: bgColor,
        child: Icon(icon, color: fgColor, size: 20),
      ),
      title: Text(
        item.message,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF0F172A),
        ),
      ),
      trailing: Text(
        _formatTime(item.timestamp),
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }
}
