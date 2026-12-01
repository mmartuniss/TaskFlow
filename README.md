# TaskFlow

Aplikasi manajemen tugas dan statistik produktivitas berbasis Flutter yang menerapkan pola **Global State Management (BLoC / Cubit)** sesuai spesifikasi Modul Praktikum Minggu 5.

## Fitur Utama

- **Daftar Tugas (`TaskPage`)**: Menampilkan daftar tugas beserta prioritas (`Tinggi`, `Sedang`, `Rendah`) dan status penyelesaian (`Selesai` / `Belum selesai`).
- **Tambah Tugas (`AddTaskForm`)**: Form bottom sheet dengan validasi judul wajib diisi serta minimal 5 karakter dan pilihan prioritas.
- **Checklist & Hapus Tugas**: Mengubah status selesai/belum selesai dan menghapus tugas secara real-time.
- **Filter Status**: Menyaring tugas berdasarkan kategori **Semua**, **Belum Selesai**, dan **Selesai**.
- **Statistik Produktivitas (`StatisticsPage`)**: Menampilkan persentase progres penyelesaian (`LinearProgressIndicator`), total tugas, jumlah selesai, jumlah belum selesai, serta rincian per prioritas yang tersinkronisasi otomatis dengan daftar tugas.
- **Loading, Empty, & Error Handling**: Simulasi loading awal 1 detik (`CircularProgressIndicator`), tampilan kosong (`EmptyState`), menu **Simulasi Gagal Muat** dengan notifikasi `SnackBar`, dan tombol **Coba Lagi** (Retry).

## Teknologi

- **Flutter** & **Dart SDK** (`^3.13.3`)
- **Material 3** (`useMaterial3: true`)
- **`flutter_bloc`** (`^9.1.2`)
- **`cupertino_icons`** (`^1.0.8`)
- **`flutter_lints`** (`^6.0.0`)

## Arsitektur Cubit & Empat State

`TaskCubit` didaftarkan pada root aplikasi (`MyApp`) menggunakan `BlocProvider` sehingga `TaskPage` dan `StatisticsPage` berbagi Global State yang sama tanpa mengirim data melalui constructor halaman:

- **`TaskCubit` (`lib/cubits/task_cubit.dart`)**: Mengelola seluruh business logic (`loadInitialTasks`, `addTask`, `toggleTaskStatus`, `deleteTask`, `filterByStatus`, `simulateError`, dan `filteredTasks`).
- **Local State (`lib/widgets/add_task_form.dart` & `lib/pages/main_page.dart`)**: `TextEditingController`, `GlobalKey<FormState>`, pilihan prioritas sementara, serta `_selectedIndex` tab navigasi dikelola secara lokal pada widget.
- **`BlocListener` & `BlocBuilder` (`lib/pages/main_page.dart`)**: `BlocListener` menangani side-effect (`SnackBar` saat `TaskError`), sedangkan `BlocBuilder` merender UI.

### Empat State (`sealed class TaskState`)

Didefinisikan di `lib/cubits/task_state.dart` dan ditangani secara exhaustive menggunakan Dart 3 `switch` pattern matching pada `MainPage`, `TaskPage`, dan `StatisticsPage`:

1. **`TaskInitial`**: State awal sebelum proses pemuatan dimulai.
2. **`TaskLoading`**: State saat proses pemuatan tugas berjalan (simulasi 1 detik).
3. **`TaskLoaded`**: State yang menyimpan daftar `tasks` dan `selectedFilter` aktif (`'Semua'`, `'Belum Selesai'`, `'Selesai'`).
4. **`TaskError`**: State ketika terjadi kegagalan pemuatan tugas, membawa `message` error untuk ditampilkan melalui `SnackBar` dan layar error dengan tombol Retry.

## Struktur Folder

```text
lib/
├── main.dart                     # Entry point dan BlocProvider root (MyApp)
├── cubits/
│   ├── task_cubit.dart           # Business logic pengelolaan tugas
│   └── task_state.dart           # Sealed class TaskState & 4 state turunan
├── models/
│   └── task_model.dart           # Model data Task dengan copyWith
├── pages/
│   ├── main_page.dart            # Navigasi tab, BlocListener, & Error/Loading screen
│   ├── task_page.dart            # Halaman daftar tugas, filter, & FAB tambah tugas
│   └── statistics_page.dart      # Halaman statistik produktivitas
└── widgets/
    ├── add_task_form.dart        # Bottom sheet form tambah tugas & validasi
    ├── empty_state.dart          # Tampilan saat daftar tugas kosong
    └── task_card.dart            # Komponen kartu item tugas

test/
├── task_cubit_test.dart          # Unit test TaskCubit (state & business logic)
└── widget_test.dart              # Widget test alur UI, form, filter, statistik, & error
```

## Cara Menjalankan Aplikasi & Pengujian

1. Ambil dependensi:
   ```bash
   flutter pub get
   ```
2. Analisis kode statis:
   ```bash
   flutter analyze
   ```
3. Jalankan seluruh unit test dan widget test:
   ```bash
   flutter test
   ```
4. Jalankan aplikasi di perangkat atau emulator:
   ```bash
   flutter run
   ```
