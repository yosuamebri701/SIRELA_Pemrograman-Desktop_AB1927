import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mysql_dart/mysql_dart.dart';
import '../models/user_model.dart';
import '../models/relawan_model.dart';
import '../models/siswa_model.dart';
import '../models/kelas_model.dart';
import '../models/sesi_model.dart';
import '../models/donasi_model.dart';

/// Pengaturan koneksi MySQL. Nilai di bawah adalah default XAMPP.
/// Kalau MySQL kamu pakai password atau port lain, ubah di sini.
class DbConfig {
  static const String host = '127.0.0.1';
  static const int port = 3306;
  static const String user = 'sirela';
  static const String password = 'sirela123';
  static const String dbName = 'sirela_app_db';
}

class DbHelper {
  DbHelper._internal();
  static final DbHelper instance = DbHelper._internal();

  MySQLConnection? _conn;
  Future<void> _lastOp = Future.value();

  /// Membuka koneksi (sekali saja). Database dan tabel dibuat otomatis
  /// kalau belum ada.
  Future<MySQLConnection> _connection() async {
    final existing = _conn;
    if (existing != null && existing.connected) return existing;

    final admin = await MySQLConnection.createConnection(
      host: DbConfig.host,
      port: DbConfig.port,
      userName: DbConfig.user,
      password: DbConfig.password,
      secure: false,
    );
    await admin.connect();
    await admin.execute('CREATE DATABASE IF NOT EXISTS `${DbConfig.dbName}` '
        'CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci');
    await admin.close();

    final conn = await MySQLConnection.createConnection(
      host: DbConfig.host,
      port: DbConfig.port,
      userName: DbConfig.user,
      password: DbConfig.password,
      databaseName: DbConfig.dbName,
      secure: false,
    );
    await conn.connect();
    await _createTables(conn);
    _conn = conn;
    return conn;
  }

  Future<void> _createTables(MySQLConnection c) async {
    await c.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id VARCHAR(50) PRIMARY KEY,
        username VARCHAR(100) NOT NULL UNIQUE,
        password VARCHAR(255) NOT NULL,
        namaLengkap VARCHAR(150),
        role VARCHAR(30),
        nik VARCHAR(30),
        jenisKelamin VARCHAR(20),
        tempatLahir VARCHAR(100),
        tanggalLahir VARCHAR(30),
        alamat TEXT,
        noWhatsapp VARCHAR(30),
        email VARCHAR(150),
        tanggalBergabung VARCHAR(50),
        terverifikasi TINYINT(1) DEFAULT 1
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ''');
    await c.execute('''
      CREATE TABLE IF NOT EXISTS relawan (
        id VARCHAR(50) PRIMARY KEY,
        nama VARCHAR(150),
        nik VARCHAR(30),
        jenisKelamin VARCHAR(20),
        noWhatsapp VARCHAR(30),
        mataPelajaran VARCHAR(255),
        statusAktif VARCHAR(20),
        statusVerifikasi VARCHAR(30),
        domisili VARCHAR(255) NOT NULL DEFAULT '',
        akun VARCHAR(100) NOT NULL DEFAULT ''
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ''');
    await c.execute('''
      CREATE TABLE IF NOT EXISTS siswa (
        id VARCHAR(50) PRIMARY KEY,
        nama VARCHAR(150),
        nis VARCHAR(30),
        jenisKelamin VARCHAR(20),
        alamat TEXT,
        namaOrtu VARCHAR(150),
        noHp VARCHAR(30),
        kelasId VARCHAR(50)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ''');
    await c.execute('''
      CREATE TABLE IF NOT EXISTS kelas (
        id VARCHAR(50) PRIMARY KEY,
        namaKelas VARCHAR(150),
        mapel VARCHAR(100),
        tingkat VARCHAR(100),
        relawanId VARCHAR(50)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ''');
    await c.execute('''
      CREATE TABLE IF NOT EXISTS sesi (
        id VARCHAR(50) PRIMARY KEY,
        relawanId VARCHAR(50),
        kelasId VARCHAR(50),
        hari VARCHAR(20),
        jamMulai VARCHAR(5),
        jamSelesai VARCHAR(5),
        ruang VARCHAR(100)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ''');

    await c.execute('''
      CREATE TABLE IF NOT EXISTS donasi (
        id VARCHAR(50) PRIMARY KEY,
        donatur VARCHAR(150),
        jenis VARCHAR(20),
        nominal BIGINT NOT NULL DEFAULT 0,
        jumlahBarang INT NOT NULL DEFAULT 0,
        keterangan VARCHAR(255),
        tanggal VARCHAR(10),
        status VARCHAR(20),
        dicatatOleh VARCHAR(50),
        diverifikasiOleh VARCHAR(50)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ''');

    // Kalau tabel relawan sudah dibuat versi lama (tanpa kolom baru),
    // tambahkan kolomnya otomatis.
    await _addColumnIfMissing(
        c, 'relawan', 'domisili', "VARCHAR(255) NOT NULL DEFAULT ''");
    await _addColumnIfMissing(
        c, 'relawan', 'akun', "VARCHAR(100) NOT NULL DEFAULT ''");
  }

  Future<void> _addColumnIfMissing(
      MySQLConnection c, String table, String column, String definition) async {
    final res = await c.execute("SHOW COLUMNS FROM `$table` LIKE '$column'");
    if (res.rows.isEmpty) {
      await c.execute('ALTER TABLE `$table` ADD COLUMN `$column` $definition');
    }
  }

  /// Semua operasi database dijalankan satu per satu (antre), karena satu
  /// koneksi MySQL tidak boleh dipakai dua query sekaligus.
  Future<T> _enqueue<T>(Future<T> Function(MySQLConnection c) op) {
    final completer = Completer<T>();
    _lastOp = _lastOp.then((_) async {
      try {
        final c = await _connection();
        completer.complete(await op(c));
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  /// Operasi tulis (insert/update/delete). Error dicatat di console dan
  /// tidak membuat aplikasi crash.
  Future<void> _write(String sql, Map<String, dynamic> params) async {
    try {
      await _enqueue((c) => c.execute(sql, params));
    } catch (e) {
      debugPrint('MySQL write error: $e');
    }
  }

  // ---------------- USERS ----------------
  Future<List<UserModel>> getAllUsers() {
    return _enqueue<List<UserModel>>((c) async {
      final res = await c.execute('SELECT * FROM users');
      return res.rows.map((row) {
        final m = row.assoc();
        return UserModel(
          id: m['id'] ?? '',
          username: m['username'] ?? '',
          password: m['password'] ?? '',
          namaLengkap: m['namaLengkap'] ?? '',
          role: UserRole.values.firstWhere(
            (e) => e.name == m['role'],
            orElse: () => UserRole.relawan,
          ),
          nik: m['nik'] ?? '-',
          jenisKelamin: m['jenisKelamin'] ?? '-',
          tempatLahir: m['tempatLahir'] ?? '-',
          tanggalLahir: m['tanggalLahir'] ?? '-',
          alamat: m['alamat'] ?? '-',
          noWhatsapp: m['noWhatsapp'] ?? '-',
          email: m['email'] ?? '-',
          tanggalBergabung: m['tanggalBergabung'] ?? '-',
          terverifikasi: m['terverifikasi'] != '0',
        );
      }).toList();
    });
  }

  Future<void> insertUser(UserModel u) {
    return _write(
      'INSERT INTO users (id, username, password, namaLengkap, role, nik, '
      'jenisKelamin, tempatLahir, tanggalLahir, alamat, noWhatsapp, email, '
      'tanggalBergabung, terverifikasi) VALUES (:id, :username, :password, '
      ':namaLengkap, :role, :nik, :jenisKelamin, :tempatLahir, :tanggalLahir, '
      ':alamat, :noWhatsapp, :email, :tanggalBergabung, :terverifikasi)',
      {
        'id': u.id,
        'username': u.username,
        'password': u.password,
        'namaLengkap': u.namaLengkap,
        'role': u.role.name,
        'nik': u.nik,
        'jenisKelamin': u.jenisKelamin,
        'tempatLahir': u.tempatLahir,
        'tanggalLahir': u.tanggalLahir,
        'alamat': u.alamat,
        'noWhatsapp': u.noWhatsapp,
        'email': u.email,
        'tanggalBergabung': u.tanggalBergabung,
        'terverifikasi': u.terverifikasi ? 1 : 0,
      },
    );
  }

  // ---------------- RELAWAN ----------------
  Map<String, dynamic> _relawanParams(RelawanModel r) => {
        'id': r.id,
        'nama': r.nama,
        'nik': r.nik,
        'jenisKelamin': r.jenisKelamin,
        'noWhatsapp': r.noWhatsapp,
        'mataPelajaran': r.mataPelajaran,
        'statusAktif': r.statusAktif,
        'statusVerifikasi': r.statusVerifikasi,
        'domisili': r.domisili,
        'akun': r.akun,
      };

  Future<List<RelawanModel>> getAllRelawan() {
    return _enqueue<List<RelawanModel>>((c) async {
      final res = await c.execute('SELECT * FROM relawan');
      return res.rows.map((row) {
        final m = row.assoc();
        return RelawanModel(
          id: m['id'] ?? '',
          nama: m['nama'] ?? '',
          nik: m['nik'] ?? '',
          jenisKelamin: m['jenisKelamin'] ?? '',
          noWhatsapp: m['noWhatsapp'] ?? '',
          mataPelajaran: m['mataPelajaran'] ?? '',
          statusAktif: m['statusAktif'] ?? 'Aktif',
          statusVerifikasi: m['statusVerifikasi'] ?? 'Terverifikasi',
          domisili: m['domisili'] ?? '',
          akun: m['akun'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> insertRelawan(RelawanModel r) {
    return _write(
      'INSERT INTO relawan (id, nama, nik, jenisKelamin, noWhatsapp, '
      'mataPelajaran, statusAktif, statusVerifikasi, domisili, akun) '
      'VALUES (:id, :nama, :nik, :jenisKelamin, :noWhatsapp, :mataPelajaran, '
      ':statusAktif, :statusVerifikasi, :domisili, :akun)',
      _relawanParams(r),
    );
  }

  Future<void> updateRelawan(RelawanModel r) {
    return _write(
      'UPDATE relawan SET nama=:nama, nik=:nik, jenisKelamin=:jenisKelamin, '
      'noWhatsapp=:noWhatsapp, mataPelajaran=:mataPelajaran, '
      'statusAktif=:statusAktif, statusVerifikasi=:statusVerifikasi, '
      'domisili=:domisili, akun=:akun WHERE id=:id',
      _relawanParams(r),
    );
  }

  Future<void> deleteRelawan(String id) {
    return _write('DELETE FROM relawan WHERE id = :id', {'id': id});
  }

  // ---------------- SISWA ----------------
  Map<String, dynamic> _siswaParams(SiswaModel s) => {
        'id': s.id,
        'nama': s.nama,
        'nis': s.nis,
        'jenisKelamin': s.jenisKelamin,
        'alamat': s.alamat,
        'namaOrtu': s.namaOrtu,
        'noHp': s.noHp,
        'kelasId': s.kelasId.isEmpty ? null : s.kelasId,
      };

  Future<List<SiswaModel>> getAllSiswa() {
    return _enqueue<List<SiswaModel>>((c) async {
      final res = await c.execute('SELECT * FROM siswa');
      return res.rows.map((row) {
        final m = row.assoc();
        return SiswaModel(
          id: m['id'] ?? '',
          nama: m['nama'] ?? '',
          nis: m['nis'] ?? '',
          jenisKelamin: m['jenisKelamin'] ?? '',
          alamat: m['alamat'] ?? '',
          namaOrtu: m['namaOrtu'] ?? '',
          noHp: m['noHp'] ?? '',
          kelasId: m['kelasId'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> insertSiswa(SiswaModel s) {
    return _write(
      'INSERT INTO siswa (id, nama, nis, jenisKelamin, alamat, namaOrtu, noHp, '
      'kelasId) VALUES (:id, :nama, :nis, :jenisKelamin, :alamat, :namaOrtu, '
      ':noHp, :kelasId)',
      _siswaParams(s),
    );
  }

  Future<void> updateSiswa(SiswaModel s) {
    return _write(
      'UPDATE siswa SET nama=:nama, nis=:nis, jenisKelamin=:jenisKelamin, '
      'alamat=:alamat, namaOrtu=:namaOrtu, noHp=:noHp, kelasId=:kelasId '
      'WHERE id=:id',
      _siswaParams(s),
    );
  }

  Future<void> deleteSiswa(String id) {
    return _write('DELETE FROM siswa WHERE id = :id', {'id': id});
  }

  // ---------------- KELAS ----------------
  Map<String, dynamic> _kelasParams(KelasModel k) => {
        'id': k.id,
        'namaKelas': k.namaKelas,
        'mapel': k.mapel,
        'tingkat': k.tingkat,
        'relawanId': k.relawanId.isEmpty ? null : k.relawanId,
      };

  Future<List<KelasModel>> getAllKelas() {
    return _enqueue<List<KelasModel>>((c) async {
      final res = await c.execute('SELECT * FROM kelas');
      return res.rows.map((row) {
        final m = row.assoc();
        return KelasModel(
          id: m['id'] ?? '',
          namaKelas: m['namaKelas'] ?? '',
          mapel: m['mapel'] ?? '',
          tingkat: m['tingkat'] ?? '',
          relawanId: m['relawanId'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> insertKelas(KelasModel k) {
    return _write(
      'INSERT INTO kelas (id, namaKelas, mapel, tingkat, relawanId) '
      'VALUES (:id, :namaKelas, :mapel, :tingkat, :relawanId)',
      _kelasParams(k),
    );
  }

  Future<void> updateKelas(KelasModel k) {
    return _write(
      'UPDATE kelas SET namaKelas=:namaKelas, mapel=:mapel, tingkat=:tingkat, '
      'relawanId=:relawanId WHERE id=:id',
      _kelasParams(k),
    );
  }

  Future<void> deleteKelas(String id) {
    return _write('DELETE FROM kelas WHERE id = :id', {'id': id});
  }

  // ---------------- SESI MENGAJAR ----------------
  Map<String, dynamic> _sesiParams(SesiModel s) => {
        'id': s.id,
        'relawanId': s.relawanId,
        'kelasId': s.kelasId,
        'hari': s.hari,
        'jamMulai': s.jamMulai,
        'jamSelesai': s.jamSelesai,
        'ruang': s.ruang,
      };

  Future<List<SesiModel>> getAllSesi() {
    return _enqueue<List<SesiModel>>((c) async {
      final res = await c.execute('SELECT * FROM sesi');
      return res.rows.map((row) {
        final m = row.assoc();
        return SesiModel(
          id: m['id'] ?? '',
          relawanId: m['relawanId'] ?? '',
          kelasId: m['kelasId'] ?? '',
          hari: m['hari'] ?? 'Senin',
          jamMulai: m['jamMulai'] ?? '08:00',
          jamSelesai: m['jamSelesai'] ?? '09:00',
          ruang: m['ruang'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> insertSesi(SesiModel s) {
    return _write(
      'INSERT INTO sesi (id, relawanId, kelasId, hari, jamMulai, jamSelesai, ruang) '
      'VALUES (:id, :relawanId, :kelasId, :hari, :jamMulai, :jamSelesai, :ruang)',
      _sesiParams(s),
    );
  }

  Future<void> updateSesi(SesiModel s) {
    return _write(
      'UPDATE sesi SET relawanId=:relawanId, kelasId=:kelasId, hari=:hari, '
      'jamMulai=:jamMulai, jamSelesai=:jamSelesai, ruang=:ruang WHERE id=:id',
      _sesiParams(s),
    );
  }

  Future<void> deleteSesi(String id) {
    return _write('DELETE FROM sesi WHERE id = :id', {'id': id});
  }

  Future<void> deleteSesiByRelawan(String relawanId) {
    return _write('DELETE FROM sesi WHERE relawanId = :id', {'id': relawanId});
  }

    // ---------------- DONASI ----------------
  Map<String, dynamic> _donasiParams(DonasiModel d) => {
        'id': d.id,
        'donatur': d.donatur,
        'jenis': d.jenis,
        'nominal': d.nominal,
        'jumlahBarang': d.jumlahBarang,
        'keterangan': d.keterangan,
        'tanggal': d.tanggal,
        'status': d.status,
        'dicatatOleh': d.dicatatOleh,
        'diverifikasiOleh': d.diverifikasiOleh,
      };

  Future<List<DonasiModel>> getAllDonasi() {
    return _enqueue<List<DonasiModel>>((c) async {
      final res = await c.execute('SELECT * FROM donasi');
      return res.rows.map((row) {
        final m = row.assoc();
        return DonasiModel(
          id: m['id'] ?? '',
          donatur: m['donatur'] ?? '',
          jenis: m['jenis'] ?? 'Tunai',
          nominal: int.tryParse(m['nominal'] ?? '') ?? 0,
          jumlahBarang: int.tryParse(m['jumlahBarang'] ?? '') ?? 0,
          keterangan: m['keterangan'] ?? '',
          tanggal: m['tanggal'] ?? '',
          status: m['status'] ?? 'Menunggu',
          dicatatOleh: m['dicatatOleh'] ?? '',
          diverifikasiOleh: m['diverifikasiOleh'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> insertDonasi(DonasiModel d) {
    return _write(
      'INSERT INTO donasi (id, donatur, jenis, nominal, jumlahBarang, keterangan, '
      'tanggal, status, dicatatOleh, diverifikasiOleh) '
      'VALUES (:id, :donatur, :jenis, :nominal, :jumlahBarang, :keterangan, '
      ':tanggal, :status, :dicatatOleh, :diverifikasiOleh)',
      _donasiParams(d),
    );
  }

  Future<void> updateDonasi(DonasiModel d) {
    return _write(
      'UPDATE donasi SET donatur=:donatur, jenis=:jenis, nominal=:nominal, '
      'jumlahBarang=:jumlahBarang, keterangan=:keterangan, tanggal=:tanggal, '
      'status=:status, dicatatOleh=:dicatatOleh, diverifikasiOleh=:diverifikasiOleh '
      'WHERE id=:id',
      _donasiParams(d),
    );
  }

  Future<void> deleteDonasi(String id) {
    return _write('DELETE FROM donasi WHERE id = :id', {'id': id});
  }

  // ---------------- LAPORAN DONASI (query agregasi) ----------------

  /// Rekap donasi terverifikasi per bulan: SUM + COUNT dengan GROUP BY bulan.
  /// [jenis] 'Tunai' menjumlahkan kolom nominal, 'Barang' menjumlahkan jumlahBarang.
  /// [dari] dan [sampai] berformat yyyy-MM-dd.
  Future<List<RekapBulanan>> rekapDonasiPerBulan({
    required String jenis,
    required String dari,
    required String sampai,
  }) {
    // Nama kolom dipilih dari nilai tetap (bukan input pengguna), jadi aman.
    final kolom = jenis == 'Tunai' ? 'nominal' : 'jumlahBarang';
    return _enqueue<List<RekapBulanan>>((c) async {
      final res = await c.execute(
        'SELECT SUBSTRING(tanggal, 1, 7) AS bulan, SUM($kolom) AS total, COUNT(*) AS jumlah '
        'FROM donasi '
        "WHERE status = 'Terverifikasi' AND jenis = :jenis "
        'AND tanggal BETWEEN :dari AND :sampai '
        'GROUP BY bulan ORDER BY bulan',
        {'jenis': jenis, 'dari': dari, 'sampai': sampai},
      );
      return res.rows.map((row) {
        final m = row.assoc();
        return RekapBulanan(
          m['bulan'] ?? '',
          (num.tryParse(m['total'] ?? '') ?? 0).round(),
          (num.tryParse(m['jumlah'] ?? '') ?? 0).round(),
        );
      }).toList();
    });
  }

  /// Jumlah donasi per status pada periode tertentu (GROUP BY status).
  Future<Map<String, int>> rekapDonasiPerStatus({
    required String dari,
    required String sampai,
  }) {
    return _enqueue<Map<String, int>>((c) async {
      final res = await c.execute(
        'SELECT status, COUNT(*) AS jumlah FROM donasi '
        'WHERE tanggal BETWEEN :dari AND :sampai GROUP BY status',
        {'dari': dari, 'sampai': sampai},
      );
      final hasil = <String, int>{};
      for (final row in res.rows) {
        final m = row.assoc();
        hasil[m['status'] ?? ''] = (num.tryParse(m['jumlah'] ?? '') ?? 0).round();
      }
      return hasil;
    });
  }

  /// Jumlah donasi terverifikasi per jenis pada periode tertentu (GROUP BY jenis).
  Future<Map<String, int>> rekapDonasiPerJenis({
    required String dari,
    required String sampai,
  }) {
    return _enqueue<Map<String, int>>((c) async {
      final res = await c.execute(
        'SELECT jenis, COUNT(*) AS jumlah FROM donasi '
        "WHERE status = 'Terverifikasi' AND tanggal BETWEEN :dari AND :sampai "
        'GROUP BY jenis',
        {'dari': dari, 'sampai': sampai},
      );
      final hasil = <String, int>{};
      for (final row in res.rows) {
        final m = row.assoc();
        hasil[m['jenis'] ?? ''] = (num.tryParse(m['jumlah'] ?? '') ?? 0).round();
      }
      return hasil;
    });
  }

  Future<void> updateUserPassword(String id, String password) {
    return _write(
      'UPDATE users SET password = :p WHERE id = :id',
      {'id': id, 'p': password},
    );
  }

  // ---------------- STATUS VERIFIKASI AKUN ----------------
  Future<void> updateUserVerifikasi(String id, bool terverifikasi) {
    return _write(
      'UPDATE users SET terverifikasi = :v WHERE id = :id',
      {'id': id, 'v': terverifikasi ? 1 : 0},
    );
  }
}
