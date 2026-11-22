class RelawanModel {
  String id;
  String nama;
  String nik;
  String jenisKelamin;
  String noWhatsapp;
  String mataPelajaran; // dipisah koma, contoh: "Matematika SD, IPA SMP"
  String statusAktif; // Aktif / Cuti / Nonaktif
  String statusVerifikasi; // Terverifikasi / Menunggu / Ditolak
  String domisili;
  String akun; // username login; kosong = tanpa akun

  RelawanModel({
    required this.id,
    required this.nama,
    required this.nik,
    required this.jenisKelamin,
    required this.noWhatsapp,
    required this.mataPelajaran,
    this.statusAktif = 'Aktif',
    this.statusVerifikasi = 'Terverifikasi',
    this.domisili = '',
    this.akun = '',
  });

  List<String> get mapelList => mataPelajaran
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  bool get terverifikasi => statusVerifikasi == 'Terverifikasi';

  /// Hanya relawan yang sudah terverifikasi DAN berstatus aktif
  /// yang boleh dijadwalkan mengajar.
  bool get bisaMengajar => terverifikasi && statusAktif == 'Aktif';

  String get inisial {
    final parts =
        nama.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

List<RelawanModel> seedRelawan() => [
      RelawanModel(
        id: 'REL-KOOR-01',
        nama: 'Dimas Pratama, S.Pd.',
        nik: '3273185204980003',
        jenisKelamin: 'Laki-laki',
        noWhatsapp: '+62 812-3456-7890',
        mataPelajaran: 'Matematika SD, IPA SMP',
        domisili: 'Babakan Ciparay, Bandung',
        akun: 'dimas.koordinator',
      ),
      RelawanModel(
        id: 'REL-AJR-02',
        nama: 'Fauzan Ramadhan',
        nik: '3273180101990004',
        jenisKelamin: 'Laki-laki',
        noWhatsapp: '+62 813-2211-0098',
        mataPelajaran: 'IPA Tematik SD',
        domisili: 'Cimahi Tengah',
        akun: 'fauzan.pengajar',
      ),
      RelawanModel(
        id: 'REL-AJR-03',
        nama: 'Nisa Ramadhani',
        nik: '3273189905970002',
        jenisKelamin: 'Perempuan',
        noWhatsapp: '+62 815-7788-2233',
        mataPelajaran: 'Bahasa Inggris Dasar',
        domisili: 'Coblong, Bandung',
        statusAktif: 'Nonaktif',
        statusVerifikasi: 'Menunggu',
      ),
      RelawanModel(
        id: 'REL-AJR-04',
        nama: 'Nurul Hidayah, S.Pd.',
        nik: '3273186502990001',
        jenisKelamin: 'Perempuan',
        noWhatsapp: '+62 857-1122-3344',
        mataPelajaran: 'Bahasa Inggris, Literasi Anak',
        domisili: 'Cimahi Tengah',
        akun: 'relawan_nurul',
      ),
      RelawanModel(
        id: 'REL-AJR-05',
        nama: 'Bagas Arya Nugroho',
        nik: '3273181208010005',
        jenisKelamin: 'Laki-laki',
        noWhatsapp: '+62 813-9876-5432',
        mataPelajaran: 'IPA Terpadu, Robotik Dasar',
        domisili: 'Buahbatu, Bandung',
        statusAktif: 'Nonaktif',
        statusVerifikasi: 'Menunggu',
      ),
      RelawanModel(
        id: 'REL-AJR-06',
        nama: 'Fajar Ilham Pratama',
        nik: '3273182003000006',
        jenisKelamin: 'Laki-laki',
        noWhatsapp: '+62 878-3322-1100',
        mataPelajaran: 'Bimbel Umum, Konseling Anak',
        domisili: 'Kiaracondong, Bandung',
        statusAktif: 'Cuti',
        akun: 'relawan_fajar',
      ),
    ];
