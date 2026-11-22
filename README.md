# SIRELA — Sistem Manajemen Relawan & Donasi Bimbel Gratis

## Deskripsi Aplikasi

SIRELA adalah aplikasi desktop (Flutter/Dart) yang membantu pengurus program bimbingan belajar (bimbel) gratis mengelola relawan, jadwal mengajar, siswa, kelas, dan donasi secara terpusat, menggantikan pencatatan manual yang sebelumnya tersebar di chat, spreadsheet, dan kertas. Data disimpan di database **MySQL**.

## Fitur

- **Autentikasi & role**: registrasi 3 langkah, login, logout, dengan 3 role (Koordinator, Bendahara, Relawan/Pengajar) dan menu yang berbeda per role.
- **Relawan & jadwal**: verifikasi KTP relawan, penyusunan jadwal mengajar, dan deteksi jadwal bentrok (pengajar atau ruang yang sama).
- **Master data**: CRUD Siswa dan Kelas.
- **Donasi & Kas (fitur transaksional)**: pencatatan donasi tunai/barang dengan alur status *Menunggu → Terverifikasi / Ditolak*. Donasi yang sudah final dikunci agar riwayat kas tidak berubah.
- **Dashboard & Laporan Donasi (data reporting)**: laporan dengan query SQL, filter, dan 3 jenis grafik (lihat bagian di bawah).

## Teknologi

- Flutter / Dart (desktop Windows)
- MySQL (XAMPP) dengan package `mysql_dart`

## Dashboard & Laporan Data

Halaman **Laporan Donasi** mengambil data langsung dari MySQL menggunakan query agregasi, contohnya:

```sql
SELECT SUBSTRING(tanggal, 1, 7) AS bulan, SUM(nominal) AS total, COUNT(*) AS jumlah
FROM donasi
WHERE status = 'Terverifikasi' AND jenis = :jenis
  AND tanggal BETWEEN :dari AND :sampai
GROUP BY bulan ORDER BY bulan;
```

**Filtering & grouping**
- Filter **periode** (3 / 6 / 12 bulan terakhir) dan **jenis donasi** (Tunai / Barang).
- Data dikelompokkan **per bulan** (`GROUP BY bulan`), **per status**, dan **per jenis**.
- Tabel *Rekap per Bulan* menampilkan hasil pengelompokan yang menjadi sumber grafik.

**Jenis chart**
- **Bar chart**: donasi per bulan
- **Line chart**: jumlah transaksi per bulan
- **Pie chart**: komposisi status transaksi dan komposisi jenis donasi

### Screenshot

**Dashboard Utama**

![Dashboard Utama](docs/screenshots/dashboard.png)

**Laporan Donasi (filter, ringkasan, bar chart, line chart)**

![Laporan Donasi 1](docs/screenshots/laporan-1.png)

**Laporan Donasi (pie chart dan rekap per bulan)**

![Laporan Donasi 2](docs/screenshots/laporan-2.png)

**Laporan Donasi (pie chart dan rekap per bulan)**

![Laporan Donasi 3](docs/screenshots/laporan-3.png)

**Donasi & Kas**

![Donasi dan Kas](docs/screenshots/donasi-kas.png)

## Akun Demo (Login)

| Role | Username | Password |
|---|---|---|
| Koordinator | `dimas.koordinator` | `koordinator123` |
| Bendahara | `nisa.bendahara` | `bendahara123` |
| Relawan/Pengajar | `fauzan.pengajar` | `pengajar123` |

## Struktur Proyek

```
lib/
├── main.dart                       # Entry point aplikasi
├── theme/app_theme.dart            # Palet warna & tema Material
├── models/                         # Model data (User, Relawan, Siswa, Kelas, Sesi, Donasi)
├── data/
│   ├── db_helper.dart              # Koneksi & query MySQL
│   └── app_data.dart               # State + logika aplikasi (ChangeNotifier)
├── widgets/                        # Komponen reusable (form, sidebar, top bar, grafik)
└── screens/
    ├── auth/                       # Login & Registrasi
    ├── dashboard/                  # Shell utama & dashboard
    ├── donasi/                     # Donasi & Kas, Laporan Donasi
    ├── profile/                    # Profil & pengaturan akun
    └── master_data/                # Relawan, Siswa, Kelas
```

## Cara Menjalankan

1. Nyalakan **MySQL** di XAMPP.
2. Buat user database (lewat phpMyAdmin tab SQL):

```sql
CREATE USER IF NOT EXISTS 'sirela'@'localhost' IDENTIFIED BY 'sirela123';
GRANT ALL PRIVILEGES ON *.* TO 'sirela'@'localhost';
FLUSH PRIVILEGES;
```

3. Jalankan aplikasi (database `sirela_app_db` dan tabelnya dibuat otomatis saat pertama kali dijalankan):

```bash
flutter pub get
flutter run -d windows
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