import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/relawan_model.dart';
import '../models/siswa_model.dart';
import '../models/kelas_model.dart';
import 'db_helper.dart';
import '../models/sesi_model.dart';
import '../models/donasi_model.dart';

class AppData extends ChangeNotifier {
  AppData._internal();
  static final AppData instance = AppData._internal();

  final DbHelper _db = DbHelper.instance;
  bool _initialized = false;

  // ---------------- AUTH ----------------
  UserModel? currentUser;

  final List<UserModel> _accounts = [
    UserModel(
      id: 'REL-KOOR-01',
      username: 'dimas.koordinator',
      password: 'koordinator123',
      namaLengkap: 'Dimas Pratama, S.Pd.',
      role: UserRole.koordinator,
      nik: '3273185204980003',
      jenisKelamin: 'Laki-laki',
      tempatLahir: 'Bandung',
      tanggalLahir: '24/05/1998',
      alamat: 'Jl. Sukamaju No. 14, RT 03/RW 05, Babakan Ciparay, Kota Bandung',
      noWhatsapp: '+62 812-3456-7890',
      email: 'dimas.koordinator@bimbelpeduli.id',
      tanggalBergabung: '14 Januari 2023',
    ),
    UserModel(
      id: 'BEN-01',
      username: 'nisa.bendahara',
      password: 'bendahara123',
      namaLengkap: 'Nisa Ramadhani',
      role: UserRole.bendahara,
      nik: '3273189905970002',
      jenisKelamin: 'Perempuan',
      tanggalBergabung: '03 Maret 2023',
    ),
    UserModel(
      id: 'REL-AJR-02',
      username: 'fauzan.pengajar',
      password: 'pengajar123',
      namaLengkap: 'Fauzan Ramadhan',
      role: UserRole.relawan,
      nik: '3273180101990004',
      jenisKelamin: 'Laki-laki',
      tanggalBergabung: '20 Juli 2023',
    ),
  ];

  bool login(String username, String password) {
    for (final akun in _accounts) {
      if (akun.username == username && akun.password == password) {
        currentUser = akun;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void registerAccount(UserModel akun) {
    _accounts.add(akun);
    notifyListeners();
    _db.insertUser(akun);
  }

  bool usernameTerpakai(String username) =>
      _accounts.any((a) => a.username == username);

  bool nikTerpakai(String nik) =>
      _accounts.any((a) => a.nik == nik) ||
      relawanList.any((r) => r.nik == nik);

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  // ---------------- MASTER DATA: RELAWAN ----------------
  final List<RelawanModel> relawanList = seedRelawan();

  void addRelawan(RelawanModel r) {
    relawanList.add(r);
    notifyListeners();
    _db.insertRelawan(r);
  }

  void updateRelawan(RelawanModel r) {
    final idx = relawanList.indexWhere((e) => e.id == r.id);
    if (idx != -1) relawanList[idx] = r;
    notifyListeners();
    _db.updateRelawan(r);
  }

  void deleteRelawan(String id) {
    relawanList.removeWhere((e) => e.id == id);
    sesiList.removeWhere((s) => s.relawanId == id);
    for (final k in kelasList) {
      if (k.relawanId == id) k.relawanId = '';    // di DB jadi NULL (SET NULL)
    }
    notifyListeners();
    _db.deleteRelawan(id);
    _db.deleteSesiByRelawan(id);
  }

  // ---------------- MASTER DATA: SISWA ----------------
  final List<SiswaModel> siswaList = seedSiswa();

  void addSiswa(SiswaModel s) {
    siswaList.add(s);
    notifyListeners();
    _db.insertSiswa(s);
  }

  void updateSiswa(SiswaModel s) {
    final idx = siswaList.indexWhere((e) => e.id == s.id);
    if (idx != -1) siswaList[idx] = s;
    notifyListeners();
    _db.updateSiswa(s);
  }

  void deleteSiswa(String id) {
    siswaList.removeWhere((e) => e.id == id);
    notifyListeners();
    _db.deleteSiswa(id);
  }

  // ---------------- MASTER DATA: KELAS ----------------
  final List<KelasModel> kelasList = seedKelas();

  void addKelas(KelasModel k) {
    kelasList.add(k);
    notifyListeners();
    _db.insertKelas(k);
  }

  void updateKelas(KelasModel k) {
    final idx = kelasList.indexWhere((e) => e.id == k.id);
    if (idx != -1) kelasList[idx] = k;
    notifyListeners();
    _db.updateKelas(k);
  }

  void deleteKelas(String id) {
    kelasList.removeWhere((e) => e.id == id);
    sesiList.removeWhere((s) => s.kelasId == id); // sesi ikut terhapus (CASCADE)
    for (final s in siswaList) {
      if (s.kelasId == id) s.kelasId = '';        // di DB jadi NULL (SET NULL)
    }
    notifyListeners();
    _db.deleteKelas(id);
  }

  // ---------------- JADWAL / SESI MENGAJAR ----------------
  final List<SesiModel> sesiList = seedSesi();

  void addSesi(SesiModel s) {
    sesiList.add(s);
    notifyListeners();
    _db.insertSesi(s);
  }

  void updateSesi(SesiModel s) {
    final idx = sesiList.indexWhere((e) => e.id == s.id);
    if (idx != -1) sesiList[idx] = s;
    notifyListeners();
    _db.updateSesi(s);
  }

  void deleteSesi(String id) {
    sesiList.removeWhere((e) => e.id == id);
    notifyListeners();
    _db.deleteSesi(id);
  }

  int _urutSesi(SesiModel a, SesiModel b) {
    final h = kHariKerja.indexOf(a.hari).compareTo(kHariKerja.indexOf(b.hari));
    return h != 0 ? h : a.menitMulai.compareTo(b.menitMulai);
  }

  List<SesiModel> sesiByRelawan(String relawanId) {
    final list = sesiList.where((s) => s.relawanId == relawanId).toList();
    list.sort(_urutSesi);
    return list;
  }

  double totalJamRelawan(String relawanId) {
    return sesiList
        .where((s) => s.relawanId == relawanId)
        .fold<double>(0, (sum, s) => sum + s.durasiJam);
  }

  String kelasNamaById(String id) {
    final match = kelasList.where((k) => k.id == id);
    return match.isEmpty ? '(Kelas dihapus)' : match.first.namaKelas;
  }

  /// Dua sesi dianggap bentrok kalau jamnya beririsan di hari yang sama
  /// DAN (pengajarnya sama ATAU ruangnya sama).
  bool _bentrok(SesiModel a, SesiModel b) {
    if (a.id == b.id || !a.beririsanDengan(b)) return false;
    final pengajarSama = a.relawanId == b.relawanId;
    final ruangSama =
        a.ruang.trim().toLowerCase() == b.ruang.trim().toLowerCase();
    return pengajarSama || ruangSama;
  }

  String _pesanBentrok(SesiModel a, SesiModel b) {
    final sebab = <String>[];
    if (a.relawanId == b.relawanId) {
      sebab.add('pengajar sama (${relawanNamaById(a.relawanId)})');
    }
    if (a.ruang.trim().toLowerCase() == b.ruang.trim().toLowerCase()) {
      sebab.add('ruang sama (${a.ruang})');
    }
    final alasan = sebab.join(' & ');
    return '${a.hari}: ${kelasNamaById(a.kelasId)} (${a.jamMulai}-${a.jamSelesai}) vs '
        '${kelasNamaById(b.kelasId)} (${b.jamMulai}-${b.jamSelesai}) - $alasan';
  }

  /// Bentrok antara sesi yang AKAN disimpan dengan sesi-sesi yang sudah ada.
  List<String> bentrokUntuk(SesiModel baru, {String? kecualiId}) {
    return sesiList
        .where((s) => s.id != kecualiId && _bentrok(baru, s))
        .map((s) => _pesanBentrok(baru, s))
        .toList();
  }

  List<String> cariBentrok() {
    final hasil = <String>[];
    for (var i = 0; i < sesiList.length; i++) {
      for (var j = i + 1; j < sesiList.length; j++) {
        if (_bentrok(sesiList[i], sesiList[j])) {
          hasil.add(_pesanBentrok(sesiList[i], sesiList[j]));
        }
      }
    }
    return hasil;
  }

  List<String> bentrokRelawan(String relawanId) {
    final hasil = <String>[];
    for (var i = 0; i < sesiList.length; i++) {
      for (var j = i + 1; j < sesiList.length; j++) {
        final a = sesiList[i];
        final b = sesiList[j];
        if ((a.relawanId == relawanId || b.relawanId == relawanId) &&
            _bentrok(a, b)) {
          hasil.add(_pesanBentrok(a, b));
        }
      }
    }
    return hasil;
  }

  Set<String> idSesiBentrok() {
    final ids = <String>{};
    for (var i = 0; i < sesiList.length; i++) {
      for (var j = i + 1; j < sesiList.length; j++) {
        if (_bentrok(sesiList[i], sesiList[j])) {
          ids.add(sesiList[i].id);
          ids.add(sesiList[j].id);
        }
      }
    }
    return ids;
  }

  /// Mengganti kata sandi akun yang sedang login.
  /// Mengembalikan pesan error, atau null kalau berhasil.
  String? changePassword({
    required String lama,
    required String baru,
    required String ulangi,
  }) {
    final user = currentUser;
    if (user == null) return 'Tidak ada akun yang sedang login.';
    if (lama != user.password) return 'Kata sandi lama salah.';
    if (baru.length < 8) return 'Kata sandi baru minimal 8 karakter.';
    if (baru != ulangi) return 'Konfirmasi kata sandi tidak sesuai.';
    if (baru == lama) return 'Kata sandi baru harus berbeda dari yang lama.';

    final updated = UserModel(
      id: user.id,
      username: user.username,
      password: baru,
      namaLengkap: user.namaLengkap,
      role: user.role,
      nik: user.nik,
      jenisKelamin: user.jenisKelamin,
      tempatLahir: user.tempatLahir,
      tanggalLahir: user.tanggalLahir,
      alamat: user.alamat,
      noWhatsapp: user.noWhatsapp,
      email: user.email,
      tanggalBergabung: user.tanggalBergabung,
      terverifikasi: user.terverifikasi,
    );
    final idx = _accounts.indexWhere((a) => a.id == user.id);
    if (idx != -1) _accounts[idx] = updated;
    currentUser = updated;
    notifyListeners();
    _db.updateUserPassword(user.id, baru);
    return null;
  }

  /// Dipanggil saat Koordinator menyetujui/menolak KTP relawan, supaya
  /// status akun loginnya (kalau ada) ikut berubah.
  void setUserVerified(String id, bool terverifikasi) {
    final idx = _accounts.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final a = _accounts[idx];
    final updated = UserModel(
      id: a.id,
      username: a.username,
      password: a.password,
      namaLengkap: a.namaLengkap,
      role: a.role,
      nik: a.nik,
      jenisKelamin: a.jenisKelamin,
      tempatLahir: a.tempatLahir,
      tanggalLahir: a.tanggalLahir,
      alamat: a.alamat,
      noWhatsapp: a.noWhatsapp,
      email: a.email,
      tanggalBergabung: a.tanggalBergabung,
      terverifikasi: terverifikasi,
    );
    _accounts[idx] = updated;
    if (currentUser?.id == id) currentUser = updated;
    notifyListeners();
    _db.updateUserVerifikasi(id, terverifikasi);
  }

    // ---------------- DONASI (TRANSAKSI) ----------------
  final List<DonasiModel> donasiList = seedDonasi();

  void addDonasi(DonasiModel d) {
    donasiList.add(d);
    notifyListeners();
    _db.insertDonasi(d);
  }

  void updateDonasi(DonasiModel d) {
    final idx = donasiList.indexWhere((e) => e.id == d.id);
    if (idx != -1) donasiList[idx] = d;
    notifyListeners();
    _db.updateDonasi(d);
  }

  void deleteDonasi(String id) {
    donasiList.removeWhere((e) => e.id == id);
    notifyListeners();
    _db.deleteDonasi(id);
  }

  /// Alur transaksi: Menunggu -> Terverifikasi / Ditolak.
  /// Donasi yang sudah final tidak bisa diverifikasi ulang.
  void verifikasiDonasi(String id, bool setuju) {
    final idx = donasiList.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final d = donasiList[idx];
    if (!d.menunggu) return;
    d.status = setuju ? 'Terverifikasi' : 'Ditolak';
    d.diverifikasiOleh = currentUser?.id ?? '';
    notifyListeners();
    _db.updateDonasi(d);
  }

  /// Total donasi tunai yang sudah terverifikasi (Rupiah).
  int get totalDonasiTunai => donasiList
      .where((d) => d.terverifikasi && d.isTunai)
      .fold<int>(0, (a, d) => a + d.nominal);

  /// Total donasi barang yang sudah terverifikasi (unit/paket).
  int get totalDonasiBarang => donasiList
      .where((d) => d.terverifikasi && !d.isTunai)
      .fold<int>(0, (a, d) => a + d.jumlahBarang);

  int get jumlahDonasiMenunggu => donasiList.where((d) => d.menunggu).length;

    // Laporan: data diambil langsung dari MySQL lewat query agregasi.
  Future<List<RekapBulanan>> rekapDonasiPerBulan({
    required String jenis,
    required String dari,
    required String sampai,
  }) =>
      _db.rekapDonasiPerBulan(jenis: jenis, dari: dari, sampai: sampai);

  Future<Map<String, int>> rekapDonasiPerStatus({
    required String dari,
    required String sampai,
  }) =>
      _db.rekapDonasiPerStatus(dari: dari, sampai: sampai);

  Future<Map<String, int>> rekapDonasiPerJenis({
    required String dari,
    required String sampai,
  }) =>
      _db.rekapDonasiPerJenis(dari: dari, sampai: sampai);

  /// Total donasi tunai terverifikasi per bulan untuk [jumlah] bulan terakhir
  /// (termasuk bulan ini), urut dari yang terlama.
  List<TotalBulanan> donasiTunaiPerBulan({int jumlah = 6}) {
    final now = DateTime.now();
    final hasil = <TotalBulanan>[];
    for (var i = jumlah - 1; i >= 0; i--) {
      final dt = DateTime(now.year, now.month - i, 1);
      final key = tanggalIso(dt).substring(0, 7); // yyyy-MM
      final total = donasiList
          .where((d) => d.terverifikasi && d.isTunai && d.tanggal.startsWith(key))
          .fold<int>(0, (a, d) => a + d.nominal);
      hasil.add(TotalBulanan('${kNamaBulanSingkat[dt.month - 1]} ${dt.year % 100}', total));
    }
    return hasil;
  }

  /// Donasi tunai terverifikasi pada bulan berjalan (Rupiah).
  int get totalDonasiTunaiBulanIni {
    final bulan = tanggalIso(DateTime.now()).substring(0, 7); // yyyy-MM
    return donasiList
        .where((d) => d.terverifikasi && d.isTunai && d.tanggal.startsWith(bulan))
        .fold<int>(0, (a, d) => a + d.nominal);
  }

    /// Membuat ID akun berurutan per peran: BEN-02, REL-KOOR-02, REL-AJR-09, dst.
  String generateUserId(UserRole role) {
    final prefix = role == UserRole.bendahara
        ? 'BEN-'
        : role == UserRole.koordinator
            ? 'REL-KOOR-'
            : 'REL-AJR-';
    var maks = 0;
    final semuaId = [
      ..._accounts.map((a) => a.id),
      ...relawanList.map((r) => r.id),
    ];
    for (final id in semuaId) {
      if (!id.startsWith(prefix)) continue;
      final n = int.tryParse(id.substring(prefix.length)) ?? 0;
      if (n > maks) maks = n;
    }
    return '$prefix${(maks + 1).toString().padLeft(2, '0')}';
  }

    /// ID berurutan generik, contoh: nextId('DON-', ids, pad: 3) -> DON-009.
  /// ID lama berbentuk timestamp (angka sangat panjang) diabaikan.
  String nextId(String prefix, Iterable<String> idAda, {int pad = 3}) {
    var maks = 0;
    for (final id in idAda) {
      if (!id.startsWith(prefix)) continue;
      final akhiran = id.substring(prefix.length);
      if (akhiran.length > 6) continue;
      final n = int.tryParse(akhiran) ?? 0;
      if (n > maks) maks = n;
    }
    return '$prefix${(maks + 1).toString().padLeft(pad, '0')}';
  }

  /// ID relawan baru yang ditambahkan Koordinator: REL-AJR-09, dst.
  String generateRelawanId() => generateUserId(UserRole.relawan);

  String relawanNamaById(String id) {
    final match = relawanList.where((r) => r.id == id);
    return match.isEmpty ? '-' : match.first.nama;
  }

  int generateNextId(String prefix, int currentLength) {
    return currentLength + 1;
  }

  // ---------------- INISIALISASI DARI DATABASE ----------------
  /// Dipanggil sekali saat aplikasi dibuka (lihat main.dart).
  /// Kalau tabel masih kosong, data demo di atas dimasukkan ke database.
  /// Kalau sudah ada isinya, data dari database yang dipakai.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    final existingUsers = await _db.getAllUsers();
    if (existingUsers.isEmpty) {
      for (final u in _accounts) {
        await _db.insertUser(u);
      }
    } else {
      _accounts
        ..clear()
        ..addAll(existingUsers);
    }

    final existingRelawan = await _db.getAllRelawan();
    if (existingRelawan.isEmpty) {
      for (final r in relawanList) {
        await _db.insertRelawan(r);
      }
    } else {
      relawanList
        ..clear()
        ..addAll(existingRelawan);
    }

    final existingSiswa = await _db.getAllSiswa();
    if (existingSiswa.isEmpty) {
      for (final s in siswaList) {
        await _db.insertSiswa(s);
      }
    } else {
      siswaList
        ..clear()
        ..addAll(existingSiswa);
    }

    final existingKelas = await _db.getAllKelas();
    if (existingKelas.isEmpty) {
      for (final k in kelasList) {
        await _db.insertKelas(k);
      }
    } else {
      kelasList
        ..clear()
        ..addAll(existingKelas);
    }

    final existingSesi = await _db.getAllSesi();
    if (existingSesi.isEmpty) {
      // Jangan simpan sesi contoh yang relawannya tidak ada.
      sesiList.removeWhere((s) => !relawanList.any((r) => r.id == s.relawanId));
      for (final s in sesiList) {
        await _db.insertSesi(s);
      }
    } else {
      sesiList
        ..clear()
        ..addAll(existingSesi);
    }

    final existingDonasi = await _db.getAllDonasi();
    if (existingDonasi.isEmpty) {
      for (final d in donasiList) {
        await _db.insertDonasi(d);
      }
    } else {
      donasiList
        ..clear()
        ..addAll(existingDonasi);
    }
  }
}
