# SIRELA — Sistem Manajemen Relawan & Donasi Bimbel Gratis
### UI Slicing (Flutter/Dart)

## Deskripsi Aplikasi

SIRELA adalah aplikasi desktop yang membantu pengurus program bimbingan belajar (bimbel) gratis mengelola relawan, siswa, kelas, dan donasi secara terpusat, menggantikan pencatatan manual yang sebelumnya tersebar di chat, spreadsheet, dan kertas.

Repositori ini berisi hasil **UI slicing** dari desain yang telah disusun pada tugas analisis kebutuhan sistem sebelumnya, mencakup:

- **Autentikasi**: Registrasi (3 langkah), Login (dengan pemilihan role & quick-login demo), dan Logout
- **CRUD Master Data**: Relawan, Siswa, dan Kelas (data bersifat *in-memory/mock*, belum terhubung ke basis data sungguhan — sesuai tugas UI slicing)
- **Halaman Profil**: informasi biodata, hak akses & penugasan, kredensial & keamanan sandi, serta riwayat sesi

> Catatan: Autentikasi dan data pada versi ini masih bersifat simulasi (disimpan di memori selama aplikasi berjalan), karena fokus tugas adalah *UI slicing*, bukan implementasi backend/basis data.

## Akun Demo (Login)

| Role | Username | Password |
|---|---|---|
| Koordinator | `dimas.koordinator` | `koordinator123` |
| Bendahara | `nisa.bendahara` | `bendahara123` |
| Relawan/Pengajar | `fauzan.pengajar` | `pengajar123` |

Atau gunakan tombol **"Pintasan Cepat Masuk"** pada halaman login untuk mengisi kredensial demo secara otomatis.

## Struktur Proyek

```
lib/
├── main.dart                       # Entry point aplikasi
├── theme/app_theme.dart            # Palet warna & tema Material
├── models/                         # Model data (User, Relawan, Siswa, Kelas)
├── data/app_data.dart              # State management sederhana (ChangeNotifier)
├── widgets/                        # Komponen reusable (TextField, Button, Sidebar, TopBar)
└── screens/
    ├── auth/                       # Login & Registrasi
    ├── dashboard/                  # Shell utama (sidebar + konten)
    ├── profile/                    # Halaman Profil & Pengaturan Akun
    └── master_data/                # CRUD Relawan, Siswa, Kelas
```

## Cara Menjalankan

```bash
flutter pub get
flutter run -d windows   # atau -d chrome / -d linux sesuai target
```

## Informasi Tim

**Kelas:** E
**Mata Kuliah:** Pemrograman Desktop
**Kelompok:** AB1927

| Nama | NPM | Pembagian Tugas |
|---|---|---|
| M. Zaenal Rizky Zharifan | _(25082010192)_ | _(Mengatur arah project, bagi tugas, pastikan deadline kekejar)_ |
| Yosua Jerdianta Mebri | _(25082010205)_ | _(coding, implementasi fitur, testing, debugging)_ |
| Moch. Faruq | _(25082010220)_ | _(membuat desain UI/UX (wireframe, mockup, pemilihan warna & layout) sirela)_ |
| Dawlah Eshan Ghaisani | _(25082010222)_ | _(menentukan masalah apa yang mau diselesaikan, siapa target penggunanya)_ |

