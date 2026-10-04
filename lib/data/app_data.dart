import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/relawan_model.dart';
import '../models/siswa_model.dart';
import '../models/kelas_model.dart';

/// Pusat data aplikasi (mock/offline, tanpa backend sungguhan).
/// Dibuat sebagai satu ChangeNotifier global supaya seluruh layar bisa
/// baca/tulis data yang sama secara reaktif (UI auto-refresh saat data
/// berubah), tanpa perlu paket state-management tambahan.
class AppData extends ChangeNotifier {
  AppData._internal();
  static final AppData instance = AppData._internal();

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
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  // ---------------- MASTER DATA: RELAWAN ----------------
  final List<RelawanModel> relawanList = seedRelawan();

  void addRelawan(RelawanModel r) {
    relawanList.add(r);
    notifyListeners();
  }

  void updateRelawan(RelawanModel r) {
    final idx = relawanList.indexWhere((e) => e.id == r.id);
    if (idx != -1) relawanList[idx] = r;
    notifyListeners();
  }

  void deleteRelawan(String id) {
    relawanList.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ---------------- MASTER DATA: SISWA ----------------
  final List<SiswaModel> siswaList = seedSiswa();

  void addSiswa(SiswaModel s) {
    siswaList.add(s);
    notifyListeners();
  }

  void updateSiswa(SiswaModel s) {
    final idx = siswaList.indexWhere((e) => e.id == s.id);
    if (idx != -1) siswaList[idx] = s;
    notifyListeners();
  }

  void deleteSiswa(String id) {
    siswaList.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ---------------- MASTER DATA: KELAS ----------------
  final List<KelasModel> kelasList = seedKelas();

  void addKelas(KelasModel k) {
    kelasList.add(k);
    notifyListeners();
  }

  void updateKelas(KelasModel k) {
    final idx = kelasList.indexWhere((e) => e.id == k.id);
    if (idx != -1) kelasList[idx] = k;
    notifyListeners();
  }

  void deleteKelas(String id) {
    kelasList.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  String relawanNamaById(String id) {
    final match = relawanList.where((r) => r.id == id);
    return match.isEmpty ? '-' : match.first.nama;
  }

  int generateNextId(String prefix, int currentLength) {
    return currentLength + 1;
  }
}
