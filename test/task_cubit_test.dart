import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/cubits/task_cubit.dart';
import 'package:taskflow/cubits/task_state.dart';

void main() {
  group('TaskCubit', () {
    test('initial state is TaskInitial', () {
      final cubit = TaskCubit();
      addTearDown(cubit.close);

      expect(cubit.state, isA<TaskInitial>());
      expect(cubit.filteredTasks, isEmpty);
    });

    test(
      'loadInitialTasks emits TaskLoading then TaskLoaded after 1 second simulation',
      () async {
        final cubit = TaskCubit();
        addTearDown(cubit.close);

        final emittedStates = <TaskState>[];
        final subscription = cubit.stream.listen(emittedStates.add);
        addTearDown(subscription.cancel);

        final stopwatch = Stopwatch()..start();
        await cubit.loadInitialTasks();
        stopwatch.stop();
        await pumpEventQueue();

        expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(950));
        expect(emittedStates.length, 2);
        expect(emittedStates[0], isA<TaskLoading>());
        expect(emittedStates[1], isA<TaskLoaded>());

        final loaded = cubit.state as TaskLoaded;
        expect(loaded.tasks.length, 3);
        expect(loaded.selectedFilter, 'Semua');
        expect(loaded.tasks[0].title, 'Mengerjakan laporan praktikum');
        expect(loaded.tasks[0].isCompleted, isFalse);
        expect(loaded.tasks[2].isCompleted, isTrue);
      },
    );

    test('addTask adds a new uncompleted task at the top of the list', () async {
      final cubit = TaskCubit();
      addTearDown(cubit.close);
      await cubit.loadInitialTasks();

      cubit.addTask('Menulis unit test', 'Tinggi');

      final loaded = cubit.state as TaskLoaded;
      expect(loaded.tasks.length, 4);
      expect(loaded.tasks.first.title, 'Menulis unit test');
      expect(loaded.tasks.first.priority, 'Tinggi');
      expect(loaded.tasks.first.isCompleted, isFalse);
    });

    test('toggleTaskStatus toggles completion status of the matching task', () async {
      final cubit = TaskCubit();
      addTearDown(cubit.close);
      await cubit.loadInitialTasks();

      cubit.toggleTaskStatus('task-1');

      final loaded = cubit.state as TaskLoaded;
      final toggled = loaded.tasks.firstWhere((t) => t.id == 'task-1');
      final untouched = loaded.tasks.firstWhere((t) => t.id == 'task-2');
      expect(toggled.isCompleted, isTrue);
      expect(untouched.isCompleted, isFalse);
    });

    test('deleteTask removes the matching task from the list', () async {
      final cubit = TaskCubit();
      addTearDown(cubit.close);
      await cubit.loadInitialTasks();

      cubit.deleteTask('task-2');

      final loaded = cubit.state as TaskLoaded;
      expect(loaded.tasks.length, 2);
      expect(loaded.tasks.any((t) => t.id == 'task-2'), isFalse);
    });

    test('filterByStatus updates selectedFilter and filteredTasks', () async {
      final cubit = TaskCubit();
      addTearDown(cubit.close);
      await cubit.loadInitialTasks();

      cubit.filterByStatus('Belum Selesai');
      expect((cubit.state as TaskLoaded).selectedFilter, 'Belum Selesai');
      expect(cubit.filteredTasks.length, 2);
      expect(cubit.filteredTasks.every((t) => !t.isCompleted), isTrue);

      cubit.filterByStatus('Selesai');
      expect((cubit.state as TaskLoaded).selectedFilter, 'Selesai');
      expect(cubit.filteredTasks.length, 1);
      expect(cubit.filteredTasks.every((t) => t.isCompleted), isTrue);

      cubit.filterByStatus('Semua');
      expect((cubit.state as TaskLoaded).selectedFilter, 'Semua');
      expect(cubit.filteredTasks.length, 3);
    });

    test('simulateError emits TaskError and loadInitialTasks recovers', () async {
      final cubit = TaskCubit();
      addTearDown(cubit.close);
      await cubit.loadInitialTasks();

      cubit.simulateError();
      expect(cubit.state, isA<TaskError>());
      expect(
        (cubit.state as TaskError).message,
        'Simulasi gagal memuat tugas.',
      );

      final emittedAfterError = <TaskState>[];
      final subscription = cubit.stream.listen(emittedAfterError.add);
      addTearDown(subscription.cancel);

      await cubit.loadInitialTasks();
      await pumpEventQueue();
      expect(emittedAfterError.length, 2);
      expect(emittedAfterError[0], isA<TaskLoading>());
      expect(emittedAfterError[1], isA<TaskLoaded>());
      expect((cubit.state as TaskLoaded).tasks.length, 3);
    });
  });
}
