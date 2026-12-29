# Stok Dapur dan Daftar Belanja

Aplikasi Flutter untuk rumah tangga mencatat stok bahan dapur, memantau bahan yang hampir kedaluwarsa, mencatat pemakaian bahan (dengan konversi satuan otomatis), serta membuat daftar belanja secara otomatis.

## Identitas Mahasiswa
- **Nama**: Christian Ebenhaezer
- **NIM**: 2401020020
- **Mata Kuliah**: Pemrograman Mobile (IF23P1903)
- **Kelas**: TI PAGI1 (Jumat, 13.00–17.05)
- **Dosen**: Ida Bagus Kresna Sudiatmika, S.Kom., M.T.

## Fitur Utama
1. **Kelola Data Bahan (CRUD)**: Tambah, lihat, ubah, dan hapus data bahan dapur (nama, jumlah, satuan, stok minimum, tanggal kedaluwarsa) dengan validasi form.
2. **Catat Pemakaian Bahan**: Mengurangi stok dengan konversi satuan otomatis (`1 kg = 1.000 g`, `1 L = 1.000 ml`) dan menolak pemakaian yang melebihi stok.
3. **Daftar Belanja Otomatis**: Menampilkan bahan dengan stok di bawah stok minimum beserta jumlah yang perlu dibeli (`2 x stok minimum - jumlah sekarang`).
4. **Tandai Belanja Selesai**: Menandai item belanja selesai sehingga stok bahan otomatis bertambah.
5. **Peringatan Kedaluwarsa**: Menampilkan peringatan untuk bahan yang kedaluwarsa dalam 3 hari atau kurang.
6. **Penyimpanan Lokal**: Data tersimpan secara persisten menggunakan `shared_preferences`.

## Struktur Folder
```text
lib/
├── main.dart
├── models/
│   ├── ingredient.dart
│   └── shopping_item.dart
├── services/
│   ├── format_helper.dart
│   ├── pantry_business_rules.dart
│   ├── pantry_provider.dart
│   └── storage_service.dart
├── screens/
│   ├── expiring_soon_screen.dart
│   ├── home_screen.dart
│   ├── ingredient_detail_screen.dart
│   ├── ingredient_form_screen.dart
│   ├── inventory_screen.dart
│   └── shopping_list_screen.dart
└── widgets/
    ├── ingredient_card.dart
    ├── state_views.dart
    └── usage_dialog.dart
test/
└── pantry_business_rules_test.dart
```

## Cara Menjalankan di Laptop
1. Pastikan **Flutter SDK (stable terbaru, Dart 3)** sudah terpasang (`flutter doctor`).
2. Ekstrak folder proyek ini lalu buka terminal di dalam folder `stok_dapur_belanja`.
3. Buat folder platform (Android/Windows/Web/macOS) satu kali saja:
   ```bash
   flutter create . --project-name stok_dapur_belanja
   ```
4. Unduh dependensi:
   ```bash
   flutter pub get
   ```
5. Cek kualitas kode dan jalankan unit test:
   ```bash
   flutter analyze
   flutter test
   ```
6. Jalankan aplikasi (di Emulator Android, HP fisik, Chrome, atau Windows/macOS):
   ```bash
   flutter run
   ```
7. Build file APK release (untuk pengumpulan UAS):
   ```bash
   flutter build apk --release
   ```
   File APK akan tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

## Screenshot Aplikasi
*(Tambahkan minimal 4 screenshot aplikasi setelah dijalankan ke folder `screenshots/` lalu tampilkan di bawah ini)*

1. Layar Stok Dapur (`screenshots/01_stok_dapur.png`)
2. Layar Tambah / Ubah Bahan (`screenshots/02_form_bahan.png`)
3. Layar Detail & Catat Pemakaian Bahan (`screenshots/03_detail_pemakaian.png`)
4. Layar Daftar Belanja Otomatis (`screenshots/04_daftar_belanja.png`)
5. Layar Peringatan Kedaluwarsa (`screenshots/05_kedaluwarsa.png`)
