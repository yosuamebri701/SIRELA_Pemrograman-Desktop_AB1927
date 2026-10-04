/// Role / peran akun yang bisa login ke SIRELA.
enum UserRole { koordinator, bendahara, relawan }

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.koordinator:
        return 'Koordinator';
      case UserRole.bendahara:
        return 'Bendahara';
      case UserRole.relawan:
        return 'Pengajar';
    }
  }

  String get fullLabel {
    switch (this) {
      case UserRole.koordinator:
        return 'Koordinator Relawan & Admin';
      case UserRole.bendahara:
        return 'Bendahara / Pengelola Donasi';
      case UserRole.relawan:
        return 'Relawan Pengajar';
    }
  }
}

class UserModel {
  final String id;
  final String username;
  final String password;
  final String namaLengkap;
  final UserRole role;
  final String nik;
  final String jenisKelamin;
  final String tempatLahir;
  final String tanggalLahir;
  final String alamat;
  final String noWhatsapp;
  final String email;
  final String tanggalBergabung;
  final bool terverifikasi;

  const UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.namaLengkap,
    required this.role,
    this.nik = '-',
    this.jenisKelamin = '-',
    this.tempatLahir = '-',
    this.tanggalLahir = '-',
    this.alamat = '-',
    this.noWhatsapp = '-',
    this.email = '-',
    this.tanggalBergabung = '-',
    this.terverifikasi = true,
  });
}
