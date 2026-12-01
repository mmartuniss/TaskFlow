import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import 'statistics_page.dart';
import 'task_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskCubit, TaskState>(
      listenWhen: (_, current) => current is TaskError,
      listener: (context, state) {
        if (state case TaskError(:final message)) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      child: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          return switch (state) {
            TaskInitial() => _buildMessageScreen(
              context,
              const CircularProgressIndicator(),
            ),
            TaskLoading() => _buildMessageScreen(
              context,
              const CircularProgressIndicator(),
            ),
            TaskLoaded() => _buildLoadedScreen(context),
            TaskError(:final message) => _buildErrorScreen(context, message),
          };
        },
      ),
    );
  }

  Widget _buildMessageScreen(BuildContext context, Widget content) {
    return Scaffold(
      appBar: AppBar(title: const Text('TaskFlow')),
      body: Center(child: content),
    );
  }

  Widget _buildLoadedScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? 'Task List' : 'Productivity Statistics',
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Menu',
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
      body: IndexedStack(
        index: _selectedIndex,
        children: const [TaskPage(), StatisticsPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist),
            label: 'Task List',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Productivity Statistics',
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String message) {
    return Scaffold(
      appBar: AppBar(title: const Text('TaskFlow')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  context.read<TaskCubit>().loadInitialTasks();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
