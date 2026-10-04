class KelasModel {
  String id;
  String namaKelas;
  String mapel;
  String tingkat;
  String relawanId; // relasi ke RelawanModel.id (opsional)

  KelasModel({
    required this.id,
    required this.namaKelas,
    required this.mapel,
    required this.tingkat,
    this.relawanId = '',
  });
}

List<KelasModel> seedKelas() => [
      KelasModel(
        id: 'KLS-01',
        namaKelas: 'Matematika Dasar A',
        mapel: 'Matematika SD',
        tingkat: 'Kelas 3-4 SD',
        relawanId: 'REL-KOOR-01',
      ),
      KelasModel(
        id: 'KLS-02',
        namaKelas: 'Calistung Pagi',
        mapel: 'Calistung Usia Dini',
        tingkat: 'PAUD - Kelas 1 SD',
        relawanId: 'REL-KOOR-01',
      ),
      KelasModel(
        id: 'KLS-03',
        namaKelas: 'IPA Tematik B',
        mapel: 'IPA Tematik SD',
        tingkat: 'Kelas 5-6 SD',
        relawanId: 'REL-AJR-02',
      ),
    ];
