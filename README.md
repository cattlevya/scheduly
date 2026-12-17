<div align="center">

![Scheduly Showcase Banner](docs/banner.png)

# Scheduly (Flutter Edition)

**Pendamping jadwal kuliah, tugas, dan kepanitiaan untuk mahasiswa Universitas Jenderal Soedirman (Unsoed)**

[![Flutter](https://img.shields.io/badge/Flutter-3.50.0-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![GetX](https://img.shields.io/badge/Architecture-GetX%20MVC-8E44AD?style=flat-square)](https://pub.dev/packages/get)
[![Release](https://img.shields.io/badge/Release-v1.0.0-466885?style=flat-square)](https://github.com/cattlevya/scheduly/releases/tag/v1.0.0)

[Unduh APK v1.0.0](https://github.com/cattlevya/scheduly/releases/tag/v1.0.0) · [Fitur Utama](#fitur-utama) · [Sinkronisasi Portal Unsoed](#sinkronisasi-portal-teraversa-dan-eldiru) · [Galeri Layar](#galeri-tangkapan-layar) · [Arsitektur MVC](#arsitektur-mvc-dan-struktur-proyek)

</div>

---

## Tentang Scheduly

Scheduly adalah aplikasi Android yang ditulis ulang sepenuhnya menggunakan **Flutter (Dart)** dengan pola arsitektur **GetX MVC** dan persistensi lokal **SQLite (`sqflite`)**. Seluruh kode proyek bebas dari file Kotlin (`MainActivity.java` dan Groovy Gradle).

Saat aplikasi pertama kali dijalankan, mahasiswa Universitas Jenderal Soedirman (Unsoed) dapat langsung melakukan inisiasi melalui portal **Teraversa** dan **eLDirU** untuk mengisi profil KTM, jadwal kuliah mingguan, serta daftar tugas aktif. Ketika sesi web kampus kedaluwarsa, tersedia pintasan **Sync eLDirU** pada Beranda, tab Tugas, Pengaturan, dan menu tambah cepat (`+`) untuk menarik ulang data tugas terbaru tanpa mengulang setup awal.

---

## Fitur Utama

### 1. Inisiasi & Re-Sync Portal Unsoed (Teraversa dan eLDirU)
- **Teraversa SSO (`account.unsoed.ac.id` -> `teraversa.unsoed.ac.id`)**: Mengambil nama lengkap, NIM, program studi, semester berjalan, dan tabel jadwal kuliah mingguan melalui `webview_flutter` + ekstraksi DOM JavaScript.
- **eLDirU Moodle (`eldiru.unsoed.ac.id` + KORI CAS)**: Mendukung autentikasi sesi WebView langsung, pemanggilan Moodle AJAX RPC (`/lib/ajax/service.php?sesskey=...`), token Moodle REST, serta impor URL feed kalender `.ics`.
- **Re-sync cepat saat sesi kedaluwarsa**: Pintasan **Sync eLDirU** membuka portal pada layar yang sama; jika sesi kedaluwarsa pengguna cukup login KORI CAS satu kali lalu menekan **Ambil Data Sekarang**.

### 2. Pemindai Screenshot Jadwal & KRS Berbasis Gemini AI
- Mendukung hingga **5 gambar** tangkapan layar KRS, SIAKAD, atau pengumuman dosen secara sekaligus.
- Gambar diproses dan dikirim ke Google Gemini REST API (`gemini-2.5-flash`, `gemini-2.0-flash`, atau `gemini-1.5-flash`) menggunakan API key pribadi yang disimpan terenkripsi lewat `flutter_secure_storage`.
- Kandidat jadwal dan tugas diperiksa duplikatnya oleh `DuplicateDetectorUtil` sebelum disimpan.

### 3. Jadwal Harian, Grid Mingguan & Deteksi Bentrok Otomatis
- Tampilan timeline harian (`07:00` - `18:00`) dan grid 6 hari (`Sen` sampai `Sab`) per semester aktif.
- Algoritma *interval clustering* (`ScheduleConflictUtil`) mendeteksi dua mata kuliah atau kegiatan yang tumpang tindih jam dan menampilkannya berdampingan lengkap dengan indikator peringatan bentrok.

### 4. Manajemen Tugas & Folder Organisasi Mahasiswa
- Pengelompokan tenggat otomatis (*Terlambat*, *Hari Ini*, *Minggu Ini*, *Mendatang*, dan *Tanpa Deadline*) beserta progres persentase harian dan fitur *Urungkan* saat menandai selesai.
- Folder bawaan (*Pribadi*, *Kuliah*) serta template organisasi (*Himpunan*, *Kepanitiaan*, *UKM*) yang otomatis membuat divisi, Program Kerja (Proker), agenda kegiatan, dan tugas organisasi.

### 5. Pengingat Lokal & Cadangan JSON
- Penjadwalan notifikasi lokal memakai `flutter_local_notifications` untuk tenggat tugas dan sesi kelas mingguan.
- Ekspor dan impor cadangan penuh seluruh 10 tabel SQLite dalam format `.json` via `BackupService` yang divalidasi dan disortir secara topologis sebelum dipulihkan.

---

## Sinkronisasi Portal Teraversa dan eLDirU

| Tahap | Portal Target | Mekanisme Autentikasi | Data yang Diambil |
| :--- | :--- | :--- | :--- |
| **Inisiasi Awal (Onboarding Langkah 2)** | Teraversa UNSOED | WebView SSO `account.unsoed.ac.id` -> `teraversa.unsoed.ac.id/auth/unsoed/redirect` | Profil KTM (Nama, NIM, Prodi, Semester) dan sesi kelas mingguan |
| **Inisiasi Awal / Sync Ulang** | eLDirU UNSOED | WebView + KORI CAS (`login/index.php?authCAS=CAS`) atau Token / `.ics` | Daftar mata kuliah aktif dan tenggat tugas Moodle |
| **Sesi Kedaluwarsa** | eLDirU UNSOED | Pintasan **Sync eLDirU** dari Beranda, Tugas, atau tombol `+` | Menarik tugas terbaru begitu login KORI CAS selesai tanpa menghapus data lokal |

---

## Galeri Tangkapan Layar

| Selamat Datang | Login Portal Unsoed | Atur Profil KTM | Sinkronisasi eLDirU | Pengaturan & Backup |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_onboarding_welcome.png" width="180" alt="Onboarding Welcome" /> | <img src="docs/screenshots/02_onboarding_campus_login.png" width="180" alt="Inisiasi Teraversa & eLDirU" /> | <img src="docs/screenshots/03_onboarding_ktm.png" width="180" alt="Pengisian KTM" /> | <img src="docs/screenshots/11_campus_sync.png" width="180" alt="Sync eLDirU WebView" /> | <img src="docs/screenshots/12_settings.png" width="180" alt="Pengaturan" /> |

| Beranda | Jadwal Harian (Deteksi Bentrok) | Grid Mingguan | Daftar Tugas |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/04_home.png" width="200" alt="Beranda" /> | <img src="docs/screenshots/05_schedule_day.png" width="200" alt="Jadwal Harian" /> | <img src="docs/screenshots/06_schedule_week.png" width="200" alt="Grid Mingguan" /> | <img src="docs/screenshots/07_tasks.png" width="200" alt="Daftar Tugas" /> |

| Daftar Folder | Detail Himpunan & Proker | Pindai Screenshot AI | Menu Tambah Cepat (`+`) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/08_spaces.png" width="200" alt="Daftar Folder" /> | <img src="docs/screenshots/09_space_detail.png" width="200" alt="Detail HMIF Unsoed" /> | <img src="docs/screenshots/10_scan.png" width="200" alt="Pindai Screenshot" /> | <img src="docs/screenshots/13_quick_action_sheet.png" width="200" alt="Menu Tambah Cepat" /> |

---

## Arsitektur MVC dan Struktur Proyek

```text
lib/
├── main.dart
└── app/
    ├── bindings/
    │   └── app_binding.dart
    ├── controllers/
    │   ├── campus_sync_controller.dart
    │   ├── home_controller.dart
    │   ├── main_controller.dart
    │   ├── onboarding_controller.dart
    │   ├── scan_controller.dart
    │   ├── schedule_controller.dart
    │   ├── settings_controller.dart
    │   ├── space_detail_controller.dart
    │   ├── spaces_controller.dart
    │   └── task_controller.dart
    ├── core/
    │   ├── theme/
    │   ├── utils/
    │   └── widgets/
    ├── models/
    ├── routes/
    ├── services/
    │   ├── backup_service.dart
    │   ├── campus_web_extractors.dart
    │   ├── database_service.dart
    │   ├── gemini_scan_service.dart
    │   ├── moodle_eldiru_service.dart
    │   ├── notification_service.dart
    │   └── settings_service.dart
    └── views/
        ├── campus/
        ├── home/
        ├── onboarding/
        ├── scan/
        ├── schedule/
        ├── settings/
        ├── spaces/
        └── tasks/
```

---

## Teknologi yang Digunakan

| Komponen | Pustaka / Teknologi |
| :--- | :--- |
| Framework & Bahasa | Flutter 3.50.0, Dart 3.14.0 |
| State & Routing | GetX (`get: ^4.6.6`) |
| Basis Data Lokal | SQLite (`sqflite`) 10 tabel relasional |
| Penyimpanan Aman | `flutter_secure_storage` & `shared_preferences` |
| Portal Web & API | `webview_flutter`, `http` |
| Kecerdasan Buatan | Google Gemini REST API (`gemini-2.5-flash`) |
| Notifikasi & Berkas | `flutter_local_notifications`, `image_picker`, `file_picker`, `share_plus` |

---

## Menjalankan Proyek & Pengujian Lokal

```powershell
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
```

### Ringkasan Verifikasi Terbaru
- **Zero Kotlin**: Seluruh proyek menggunakan Dart dan host Android Java (`MainActivity.java`) serta skrip Gradle Groovy.
- **Static Analysis (`flutter analyze --no-fatal-infos`)**: 0 error, 0 warning.
- **Unit & Widget Test (`flutter test`)**: 9 pengujian lulus (0 gagal).

---

## Unduh Rilis

APK siap pasang tersedia di [GitHub Releases v1.0.0](https://github.com/cattlevya/scheduly/releases/tag/v1.0.0).
