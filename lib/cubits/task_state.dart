import '../models/task_model.dart';

sealed class TaskState {
  const TaskState();
}

final class TaskInitial extends TaskState {
  const TaskInitial();
}

final class TaskLoading extends TaskState {
  const TaskLoading();
}

final class TaskLoaded extends TaskState {
  final List<Task> tasks;
  final String selectedFilter;

  const TaskLoaded({
    required this.tasks,
    this.selectedFilter = 'Semua',
  });
}

final class TaskError extends TaskState {
  final String message;

  const TaskError({required this.message});
}
