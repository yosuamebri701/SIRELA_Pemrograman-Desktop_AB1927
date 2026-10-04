class RelawanModel {
  String id;
  String nama;
  String nik;
  String jenisKelamin;
  String noWhatsapp;
  String mataPelajaran;
  String statusAktif; // Aktif / Nonaktif
  String statusVerifikasi; // Terverifikasi / Menunggu

  RelawanModel({
    required this.id,
    required this.nama,
    required this.nik,
    required this.jenisKelamin,
    required this.noWhatsapp,
    required this.mataPelajaran,
    this.statusAktif = 'Aktif',
    this.statusVerifikasi = 'Terverifikasi',
  });
}

/// Data awal (dummy) supaya tampilan list tidak kosong saat aplikasi dibuka.
List<RelawanModel> seedRelawan() => [
      RelawanModel(
        id: 'REL-KOOR-01',
        nama: 'Siti Aisyah, S.Pd.',
        nik: '3273185204980003',
        jenisKelamin: 'Perempuan',
        noWhatsapp: '+62 812-3456-7890',
        mataPelajaran: 'Matematika SD, Calistung Usia Dini',
      ),
      RelawanModel(
        id: 'REL-AJR-02',
        nama: 'Fauzan Ramadhan',
        nik: '3273180101990004',
        jenisKelamin: 'Laki-laki',
        noWhatsapp: '+62 813-2211-0098',
        mataPelajaran: 'IPA Tematik SD',
      ),
      RelawanModel(
        id: 'REL-AJR-03',
        nama: 'Nisa Ramadhani',
        nik: '3273189905970002',
        jenisKelamin: 'Perempuan',
        noWhatsapp: '+62 815-7788-2233',
        mataPelajaran: 'Bahasa Inggris Dasar',
        statusVerifikasi: 'Menunggu',
      ),
    ];
