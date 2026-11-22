/// Satu transaksi donasi masuk (tunai atau barang).
///
/// Alur status: Menunggu -> Terverifikasi / Ditolak.
/// Setelah Terverifikasi atau Ditolak, donasi dikunci (tidak bisa diubah/dihapus)
/// supaya riwayat kas tetap utuh.
class DonasiModel {
  String id;
  String donatur;
  String jenis; // 'Tunai' | 'Barang'
  int nominal; // Rupiah, dipakai kalau jenis Tunai
  int jumlahBarang; // unit/paket, dipakai kalau jenis Barang
  String keterangan; // metode/referensi transfer, atau deskripsi barang
  String tanggal; // format yyyy-MM-dd
  String status; // 'Menunggu' | 'Terverifikasi' | 'Ditolak'
  String dicatatOleh; // UserModel.id pencatat
  String diverifikasiOleh; // UserModel.id pemverifikasi (kosong kalau belum)

  DonasiModel({
    required this.id,
    required this.donatur,
    required this.jenis,
    this.nominal = 0,
    this.jumlahBarang = 0,
    this.keterangan = '',
    required this.tanggal,
    this.status = 'Menunggu',
    this.dicatatOleh = '',
    this.diverifikasiOleh = '',
  });

  bool get isTunai => jenis == 'Tunai';
  bool get menunggu => status == 'Menunggu';
  bool get terverifikasi => status == 'Terverifikasi';
}

const List<String> kStatusDonasi = ['Menunggu', 'Terverifikasi', 'Ditolak'];


const List<String> kNamaBulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Total donasi untuk satu bulan (dipakai grafik batang).
class TotalBulanan {
  final String label; // contoh: "Nov 26"
  final int total; // Rupiah
  const TotalBulanan(this.label, this.total);
}

/// Hasil query rekap donasi per bulan (GROUP BY bulan).
class RekapBulanan {
  final String bulan; // format yyyy-MM
  final int total; // SUM nominal (Tunai) atau SUM jumlahBarang (Barang)
  final int jumlah; // COUNT transaksi
  const RekapBulanan(this.bulan, this.total, this.jumlah);
}

/// 10500000 -> "10,5 jt", 3000000 -> "3 jt", 750000 -> "750 rb"
String ringkasRupiah(int n) {
  if (n >= 1000000) {
    final v = (n / 1000000).toStringAsFixed(1).replaceAll('.', ',');
    return '${v.endsWith(',0') ? v.substring(0, v.length - 2) : v} jt';
  }
  if (n >= 1000) return '${(n / 1000).round()} rb';
  return '$n';
}

/// 2500000 -> "Rp 2.500.000"
String formatRupiah(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp ${n < 0 ? '-' : ''}$b';
}

/// DateTime -> "2026-11-21"
String tanggalIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// "2026-11-21" -> "21/11/2026"
String formatTanggal(String iso) {
  final p = iso.split('-');
  if (p.length != 3) return iso;
  return '${p[2]}/${p[1]}/${p[0]}';
}

/// Data contoh supaya layar donasi tidak kosong saat pertama dijalankan.
List<DonasiModel> seedDonasi() => [
      DonasiModel(
        id: 'DON-001',
        donatur: 'Yayasan Cahaya Ilmu',
        jenis: 'Tunai',
        nominal: 5000000,
        keterangan: 'Transfer BCA - Ref TRF-77120',
        tanggal: '2026-08-12',
        status: 'Terverifikasi',
        dicatatOleh: 'BEN-01',
        diverifikasiOleh: 'BEN-01',
      ),
      DonasiModel(
        id: 'DON-002',
        donatur: 'Ibu Ratna Dewi',
        jenis: 'Tunai',
        nominal: 1500000,
        keterangan: 'Diserahkan langsung',
        tanggal: '2026-09-03',
        status: 'Terverifikasi',
        dicatatOleh: 'BEN-01',
        diverifikasiOleh: 'BEN-01',
      ),
      DonasiModel(
        id: 'DON-003',
        donatur: 'Komunitas Buku Kita',
        jenis: 'Barang',
        jumlahBarang: 80,
        keterangan: 'Paket modul belajar SD',
        tanggal: '2026-09-20',
        status: 'Terverifikasi',
        dicatatOleh: 'BEN-01',
        diverifikasiOleh: 'BEN-01',
      ),
      DonasiModel(
        id: 'DON-004',
        donatur: 'PT Maju Bersama',
        jenis: 'Tunai',
        nominal: 7500000,
        keterangan: 'Transfer Mandiri - program CSR',
        tanggal: '2026-10-05',
        status: 'Terverifikasi',
        dicatatOleh: 'BEN-01',
        diverifikasiOleh: 'BEN-01',
      ),
      DonasiModel(
        id: 'DON-005',
        donatur: 'Alumni SMAN 3',
        jenis: 'Tunai',
        nominal: 3000000,
        keterangan: 'Transfer BNI - patungan alumni',
        tanggal: '2026-10-22',
        status: 'Terverifikasi',
        dicatatOleh: 'BEN-01',
        diverifikasiOleh: 'BEN-01',
      ),
      DonasiModel(
        id: 'DON-006',
        donatur: 'Anonim',
        jenis: 'Tunai',
        nominal: 500000,
        keterangan: 'Bukti transfer tidak sesuai',
        tanggal: '2026-11-02',
        status: 'Ditolak',
        dicatatOleh: 'BEN-01',
        diverifikasiOleh: 'BEN-01',
      ),
      DonasiModel(
        id: 'DON-007',
        donatur: 'H. Hendra Wijaya',
        jenis: 'Tunai',
        nominal: 2500000,
        keterangan: 'Transfer BCA - Ref TRF-88910',
        tanggal: '2026-11-18',
        dicatatOleh: 'BEN-01',
      ),
      DonasiModel(
        id: 'DON-008',
        donatur: 'Komunitas Buku Kita',
        jenis: 'Barang',
        jumlahBarang: 50,
        keterangan: 'Paket modul belajar SD',
        tanggal: '2026-11-19',
        dicatatOleh: 'BEN-01',
      ),
    ];
