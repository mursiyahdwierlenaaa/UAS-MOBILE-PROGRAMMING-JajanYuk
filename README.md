# JajanYuk – Aplikasi Resep Dessert

- **Nama:** Mursiyah Dwi Erlena
- **NIM:** 240605110010
- **Mata Kuliah:** Pemrograman Mobile
- **Tugas:** Ujian Akhir Semester (UAS)

## Deskripsi Singkat
**JajanYuk** adalah aplikasi resep dessert berbasis Flutter yang membantu pengguna menjelajahi resep, melihat bahan dan langkah memasak, menyimpan resep favorit, dan menambahkan resep buatan sendiri. Data resep diambil dari **TheMealDB API**, dan langkah memasak diterjemahkan ke bahasa Indonesia.

Aplikasi ini merupakan pengembangan dari tugas UTS. Pada UAS ditambahkan halaman dan fitur baru yang terintegrasi dengan aplikasi sebelumnya.

## Tahap UTS (Versi Awal)

### Fitur Utama
1. **Beranda:** Menampilkan banner, kategori, dan rekomendasi dessert.
2. **Daftar Resep:** Menampilkan, mencari, dan memfilter resep.
3. **Detail Resep:** Menampilkan gambar, bahan, takaran, langkah memasak, terjemahan, dan tautan video jika tersedia.
4. **Favorit:** Menyimpan resep yang disukai menggunakan `SharedPreferences`.
5. **Tambah Resep:** Menyediakan formulir, pemilihan gambar, validasi, dan pratinjau resep.
6. **Profil:** Menampilkan dan mengubah informasi profil sementara.
7. **Navigasi:** Memudahkan perpindahan antarhalaman melalui menu navigasi bawah.

### Struktur Folder (UTS)
```text
lib/
├── core/
│   └── app_colors.dart
├── models/
│   └── meal.dart
├── pages/
│   ├── add_recipe_page.dart
│   ├── favorite_page.dart
│   ├── home_page.dart
│   ├── main_navigation_page.dart
│   ├── profile_page.dart
│   ├── recipe_detail_page.dart
│   └── recipe_list_page.dart
├── services/
│   ├── favorite_service.dart
│   ├── meal_service.dart
│   └── translation_service.dart
├── widgets/
│   └── bottom_nav_bar.dart
└── main.dart
```

### Teknologi yang Digunakan (UTS)
Aplikasi menggunakan API untuk mengambil data resep dan layanan MyMemory untuk menerjemahkan langkah memasak. Favorit disimpan secara lokal. Pada tahap ini, fitur publikasi resep, penyimpanan profil permanen, dan autentikasi belum tersedia.

---

## Tahap UAS (Versi Terbaru)
## Fitur Utama
1. **Beranda:** Resep Hari Ini dan rekomendasi yang diacak otomatis dari API, kategori dessert, dan ikon lonceng menuju Timer Masak.
2. **Daftar Resep:** Daftar resep dari API dan resep buatan sendiri, dengan pencarian dan filter kategori.
3. **Detail Resep:** Gambar, bahan, takaran, langkah memasak yang diterjemahkan, tautan video, dan tombol Mulai Timer Memasak.
4. **Tambah Resep:** Formulir resep beserta foto dari galeri yang tersimpan permanen di perangkat.
5. **Favorit:** Menyimpan dan menghapus resep yang disukai.
6. **Profil:** Statistik, daftar Resep Buatanku, serta edit nama dan username.

## Halaman dan Fitur Baru pada UAS

### 1. Halaman Timer Masak (`timer_page.dart`)
Halaman baru untuk menghitung mundur waktu memasak.
- **Navigasi:** dibuka dari **ikon lonceng di Beranda** atau tombol **Mulai Timer Memasak** di halaman Detail Resep (menggunakan `Navigator.push`).
- Jika dibuka dari Detail Resep, durasi timer otomatis diambil dari waktu memasak resep tersebut.
- Tersedia lingkaran progres, tombol Mulai/Jeda/Lanjutkan/Reset, serta pilihan durasi 1, 5, 10, 15, 30, 60 menit atau atur sendiri.
- Saat waktu habis, muncul notifikasi **"⏰ Timer selesai!"**. Ketika timer berjalan, ikon lonceng di Beranda menampilkan titik merah.

### 2. Penyimpanan dan Publikasi Resep
Resep dari halaman Tambah Resep kini disimpan permanen dan muncul di Daftar Resep (label *Resep Saya*) serta di halaman Profil.

### 3. Edit dan Hapus Resep
Resep buatan sendiri dapat diubah (halaman Tambah Resep dalam mode **Edit Resep**) atau dihapus dengan dialog konfirmasi dari halaman Profil.

### 4. Pembaruan Halaman Profil dan Beranda
- Profil menampilkan statistik Resep, Disukai, dan Kategori, daftar Resep Buatanku, serta data profil yang tersimpan.
- Beranda menampilkan rekomendasi acak dari API dengan penanganan kondisi **loading**, **berhasil**, dan **error**.

## Teknologi dan Package
- **Flutter** dan **Dart** (Material 3)
- **TheMealDB API** – sumber data resep (https://www.themealdb.com/api/json/v1/1/filter.php?c=Dessert)
- **MyMemory Translation API** – penerjemahan langkah memasak

| Package | Fungsi |
|---|---|
| `http` | Mengambil data dari API |
| `shared_preferences` | Menyimpan favorit, resep buatan, dan profil di perangkat |
| `url_launcher` | Membuka video resep di YouTube |
| `image_picker` | Memilih foto resep dari galeri |
| `flutter_local_notifications` | Menampilkan notifikasi Timer Masak (baru di UAS) |

## Struktur Folder
```text
lib/
├── core/
│   └── app_colors.dart
├── models/
│   └── meal.dart
├── pages/
│   ├── add_recipe_page.dart
│   ├── favorite_page.dart
│   ├── home_page.dart
│   ├── main_navigation_page.dart
│   ├── profile_page.dart
│   ├── recipe_detail_page.dart
│   ├── recipe_list_page.dart
│   └── timer_page.dart            (baru)
├── services/
│   ├── favorite_service.dart
│   ├── meal_service.dart
│   ├── notification_service.dart  (baru)
│   ├── profile_service.dart       (baru)
│   ├── recipe_service.dart        (baru)
│   ├── timer_service.dart         (baru)
│   └── translation_service.dart
├── widgets/
│   ├── bottom_nav_bar.dart
│   └── meal_image.dart            (baru)
└── main.dart
```

## Cara Menjalankan Aplikasi
1. Pastikan Flutter SDK dan Android Studio sudah terpasang.
2. Clone repository ini:
   ```bash
   git clone https://github.com/mursiyahdwierlenaaa/UAS-MOBILE-PROGRAMMING-JajanYuk.git
   ```
3. Buka folder project di Android Studio, lalu jalankan:
   ```bash
   flutter pub get
   ```
4. Nyalakan emulator Android atau sambungkan HP Android, lalu jalankan:
   ```bash
   flutter run
   ```
5. Saat Timer Masak pertama kali dimulai, izinkan notifikasi agar notifikasi timer dapat muncul.

> Aplikasi dijalankan di Android. Fitur foto dari galeri tidak didukung di Flutter Web.

## LINK
- **Desain Figma:** https://www.figma.com/design/9ZcrPLLjMeSNTkiJMfh7YZ/UTS-MOBILE-PROGRAMMING
- **Presentasi UTS:** https://youtu.be/yeiBqTCURRo?si=XLYsyUL7mTN6Mrt9
- **Repository:** : https://github.com/mursiyahdwierlenaaa/UTS-MOBILE-PROGRAMMING-JajanYuk 
