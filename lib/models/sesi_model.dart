/// Hari yang dipakai untuk jadwal mengajar.
const List<String> kHariKerja = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
];

class SesiModel {
  String id;
  String relawanId; // relasi ke RelawanModel.id
  String kelasId; // relasi ke KelasModel.id
  String hari;
  String jamMulai; // format HH:mm
  String jamSelesai; // format HH:mm
  String ruang;

  SesiModel({
    required this.id,
    required this.relawanId,
    required this.kelasId,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.ruang,
  });

  static int _menit(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  int get menitMulai => _menit(jamMulai);
  int get menitSelesai => _menit(jamSelesai);
  double get durasiJam => (menitSelesai - menitMulai) / 60.0;

  /// Dua sesi beririsan kalau harinya sama dan rentang jamnya saling tumpang tindih.
  bool beririsanDengan(SesiModel o) =>
      hari == o.hari && menitMulai < o.menitSelesai && o.menitMulai < menitSelesai;
}

List<SesiModel> seedSesi() => [
      SesiModel(
        id: 'SES-01',
        relawanId: 'REL-KOOR-01',
        kelasId: 'KLS-01',
        hari: 'Senin',
        jamMulai: '15:30',
        jamSelesai: '17:00',
        ruang: 'Ruang Melati',
      ),
      SesiModel(
        id: 'SES-02',
        relawanId: 'REL-KOOR-01',
        kelasId: 'KLS-02',
        hari: 'Sabtu',
        jamMulai: '09:00',
        jamSelesai: '10:30',
        ruang: 'Ruang Serbaguna Utama',
      ),
      SesiModel(
        id: 'SES-03',
        relawanId: 'REL-AJR-02',
        kelasId: 'KLS-03',
        hari: 'Rabu',
        jamMulai: '15:30',
        jamSelesai: '17:00',
        ruang: 'Ruang Anggrek',
      ),
      SesiModel(
        id: 'SES-04',
        relawanId: 'REL-AJR-02',
        kelasId: 'KLS-01',
        hari: 'Senin',
        jamMulai: '13:30',
        jamSelesai: '15:00',
        ruang: 'Ruang Cempaka',
      ),
      SesiModel(
        id: 'SES-05',
        relawanId: 'REL-AJR-04',
        kelasId: 'KLS-02',
        hari: 'Selasa',
        jamMulai: '15:30',
        jamSelesai: '17:00',
        ruang: 'Ruang Anggrek',
      ),
    ];
