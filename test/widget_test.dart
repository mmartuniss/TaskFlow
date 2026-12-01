import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/main.dart';

Future<void> _pumpAppAndWaitForLoad(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  expect(find.byType(CircularProgressIndicator), findsOneWidget);

  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  group('TaskFlow Widget Tests', () {
    testWidgets('shows loading state then loaded tasks on startup', (
      WidgetTester tester,
    ) async {
      await _pumpAppAndWaitForLoad(tester);

      expect(find.text('Task List'), findsWidgets);
      expect(find.text('Mengerjakan laporan praktikum'), findsOneWidget);
      expect(find.text('Membaca materi perkuliahan'), findsOneWidget);
      expect(find.text('Mengumpulkan tugas minggu lalu'), findsOneWidget);
    });

    testWidgets(
      'validates form input, adds a new task, and syncs with StatisticsPage',
      (WidgetTester tester) async {
        await _pumpAppAndWaitForLoad(tester);

        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();

        // Empty title validation
        await tester.tap(find.text('Simpan tugas'));
        await tester.pumpAndSettle();
        expect(find.text('Judul tugas wajib diisi.'), findsOneWidget);

        // Title shorter than 5 characters validation
        await tester.enterText(find.byType(TextFormField), 'Abcd');
        await tester.tap(find.text('Simpan tugas'));
        await tester.pumpAndSettle();
        expect(
          find.text('Judul tugas minimal 5 karakter.'),
          findsOneWidget,
        );

        // Valid title submission
        await tester.enterText(
          find.byType(TextFormField),
          'Belajar BLoC Flutter',
        );
        await tester.tap(find.text('Simpan tugas'));
        await tester.pumpAndSettle();

        expect(find.text('Belajar BLoC Flutter'), findsOneWidget);

        // Verify StatisticsPage synchronization (1 completed out of 4 = 25%)
        await tester.tap(find.text('Productivity Statistics'));
        await tester.pumpAndSettle();

        expect(find.text('Progres Penyelesaian'), findsOneWidget);
        expect(find.text('25%'), findsOneWidget);
        expect(find.text('1 dari 4 tugas telah selesai'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
      },
    );

    testWidgets('toggles task status and updates StatisticsPage progress', (
      WidgetTester tester,
    ) async {
      await _pumpAppAndWaitForLoad(tester);

      // Initially 1 of 3 tasks completed (33%)
      await tester.tap(find.text('Productivity Statistics'));
      await tester.pumpAndSettle();
      expect(find.text('33%'), findsOneWidget);

      // Switch back and complete the first task
      await tester.tap(find.text('Task List').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      // Now 2 of 3 tasks completed (67%)
      await tester.tap(find.text('Productivity Statistics'));
      await tester.pumpAndSettle();
      expect(find.text('67%'), findsOneWidget);
      expect(find.text('2 dari 3 tugas telah selesai'), findsOneWidget);
    });

    testWidgets(
      'deletes tasks, syncs statistics, and displays EmptyState when empty',
      (WidgetTester tester) async {
        await _pumpAppAndWaitForLoad(tester);

        // Delete first task
        await tester.tap(find.byIcon(Icons.delete_outline).first);
        await tester.pumpAndSettle();
        expect(find.text('Mengerjakan laporan praktikum'), findsNothing);

        // Statistics now 1 of 2 completed (50%)
        await tester.tap(find.text('Productivity Statistics'));
        await tester.pumpAndSettle();
        expect(find.text('50%'), findsOneWidget);
        expect(find.text('1 dari 2 tugas telah selesai'), findsOneWidget);

        // Delete remaining tasks
        await tester.tap(find.text('Task List').last);
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.delete_outline).first);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.delete_outline).first);
        await tester.pumpAndSettle();

        expect(find.text('Belum ada tugas'), findsOneWidget);

        // Statistics now 0 of 0 (0%)
        await tester.tap(find.text('Productivity Statistics'));
        await tester.pumpAndSettle();
        expect(find.text('0%'), findsOneWidget);
        expect(find.text('0 dari 0 tugas telah selesai'), findsOneWidget);
      },
    );

    testWidgets('filters tasks by Semua, Belum Selesai, and Selesai', (
      WidgetTester tester,
    ) async {
      await _pumpAppAndWaitForLoad(tester);

      // Filter Belum Selesai
      await tester.tap(find.text('Belum Selesai'));
      await tester.pumpAndSettle();
      expect(find.text('Mengerjakan laporan praktikum'), findsOneWidget);
      expect(find.text('Membaca materi perkuliahan'), findsOneWidget);
      expect(find.text('Mengumpulkan tugas minggu lalu'), findsNothing);

      // Filter Selesai
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();
      expect(find.text('Mengerjakan laporan praktikum'), findsNothing);
      expect(find.text('Membaca materi perkuliahan'), findsNothing);
      expect(find.text('Mengumpulkan tugas minggu lalu'), findsOneWidget);

      // Filter Semua
      await tester.tap(find.text('Semua'));
      await tester.pumpAndSettle();
      expect(find.text('Mengerjakan laporan praktikum'), findsOneWidget);
      expect(find.text('Membaca materi perkuliahan'), findsOneWidget);
      expect(find.text('Mengumpulkan tugas minggu lalu'), findsOneWidget);
    });

    testWidgets(
      'displays SnackBar on simulated error and reloads tasks on Retry',
      (WidgetTester tester) async {
        await _pumpAppAndWaitForLoad(tester);

        await tester.tap(find.byTooltip('Menu'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Simulasi Gagal Muat'));
        await tester.pumpAndSettle();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('Simulasi gagal memuat tugas.'), findsWidgets);
        expect(find.text('Coba Lagi'), findsOneWidget);

        // Tap Retry button
        await tester.tap(find.text('Coba Lagi'));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        expect(find.text('Mengerjakan laporan praktikum'), findsOneWidget);
        expect(find.text('Coba Lagi'), findsNothing);
      },
    );

    testWidgets(
      'changes task priority through AddTaskForm dropdown and updates statistics',
      (WidgetTester tester) async {
        await _pumpAppAndWaitForLoad(tester);

        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField),
          'Review arsitektur BLoC',
        );

        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tinggi').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Simpan tugas'));
        await tester.pumpAndSettle();

        expect(find.text('Review arsitektur BLoC'), findsOneWidget);
        expect(
          find.text('Prioritas: Tinggi · Status: Belum selesai'),
          findsNWidgets(2),
        );

        await tester.tap(find.text('Productivity Statistics'));
        await tester.pumpAndSettle();

        expect(find.text('Prioritas Tinggi'), findsOneWidget);
        expect(find.text('0 selesai dari 2 tugas'), findsOneWidget);
      },
    );

    testWidgets(
      'unchecks a completed task and updates status and statistics',
      (WidgetTester tester) async {
        await _pumpAppAndWaitForLoad(tester);

        final completedTaskCheckbox = find.descendant(
          of: find.widgetWithText(ListTile, 'Mengumpulkan tugas minggu lalu'),
          matching: find.byType(Checkbox),
        );

        expect(
          tester.widget<Checkbox>(completedTaskCheckbox).value,
          isTrue,
        );
        expect(
          find.text('Prioritas: Rendah · Status: Selesai'),
          findsOneWidget,
        );

        await tester.tap(completedTaskCheckbox);
        await tester.pumpAndSettle();

        expect(
          tester.widget<Checkbox>(completedTaskCheckbox).value,
          isFalse,
        );
        expect(
          find.text('Prioritas: Rendah · Status: Belum selesai'),
          findsOneWidget,
        );

        await tester.tap(find.text('Productivity Statistics'));
        await tester.pumpAndSettle();

        expect(find.text('0%'), findsOneWidget);
        expect(find.text('0 dari 3 tugas telah selesai'), findsOneWidget);
        expect(
          find.descendant(
            of: find.widgetWithText(ListTile, 'Prioritas Rendah'),
            matching: find.text('0 selesai dari 1 tugas'),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
