import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/task_model.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit() : super(const TaskInitial());

  List<Task> get filteredTasks {
    final currentState = state;
    if (currentState is! TaskLoaded) return const [];

    return switch (currentState.selectedFilter) {
      'Belum Selesai' =>
        currentState.tasks.where((task) => !task.isCompleted).toList(),
      'Selesai' =>
        currentState.tasks.where((task) => task.isCompleted).toList(),
      _ => currentState.tasks,
    };
  }

  Future<void> loadInitialTasks() async {
    try {
      emit(const TaskLoading());
      await Future<void>.delayed(const Duration(seconds: 1));
      if (isClosed) return;

      emit(
        const TaskLoaded(
          tasks: [
            Task(
              id: 'task-1',
              title: 'Mengerjakan laporan praktikum',
              priority: 'Tinggi',
              isCompleted: false,
            ),
            Task(
              id: 'task-2',
              title: 'Membaca materi perkuliahan',
              priority: 'Sedang',
              isCompleted: false,
            ),
            Task(
              id: 'task-3',
              title: 'Mengumpulkan tugas minggu lalu',
              priority: 'Rendah',
              isCompleted: true,
            ),
          ],
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit(TaskError(message: 'Gagal memuat tugas: $error'));
      }
    }
  }

  void simulateError() {
    if (isClosed) return;
    emit(const TaskError(message: 'Simulasi gagal memuat tugas.'));
  }

  void addTask(String title, String priority) {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    final newTask = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      priority: priority,
      isCompleted: false,
    );

    emit(
      TaskLoaded(
        tasks: [newTask, ...currentState.tasks],
        selectedFilter: currentState.selectedFilter,
      ),
    );
  }

  void toggleTaskStatus(String id) {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    emit(
      TaskLoaded(
        tasks: currentState.tasks
            .map(
              (task) => task.id == id
                  ? task.copyWith(isCompleted: !task.isCompleted)
                  : task,
            )
            .toList(),
        selectedFilter: currentState.selectedFilter,
      ),
    );
  }

  void deleteTask(String id) {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    emit(
      TaskLoaded(
        tasks: currentState.tasks.where((task) => task.id != id).toList(),
        selectedFilter: currentState.selectedFilter,
      ),
    );
  }

  void filterByStatus(String filter) {
    final currentState = state;
    if (currentState is! TaskLoaded) return;
    if (!{'Semua', 'Belum Selesai', 'Selesai'}.contains(filter)) return;

    emit(TaskLoaded(tasks: currentState.tasks, selectedFilter: filter));
  }
}
