import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../models/user_model.dart';

class _JadwalHariIni {
  final String jam;
  final String kelas;
  final String ruang;
  final String relawanId;
  final String relawanNama;
  final String jamRange;
  final int jumlahSiswa;
  final String status;
  const _JadwalHariIni({
    required this.jam,
    required this.kelas,
    required this.ruang,
    required this.relawanId,
    required this.relawanNama,
    required this.jamRange,
    required this.jumlahSiswa,
    required this.status,
  });
}

class _PresensiAktif {
  final String relawanId;
  final String kelas;
  final int persen;
  final int hadir;
  final int izinSakit;
  final int alfa;
  final String? catatan;
  const _PresensiAktif({
    required this.relawanId,
    required this.kelas,
    required this.persen,
    required this.hadir,
    required this.izinSakit,
    required this.alfa,
    this.catatan,
  });
}

class _DonasiMenunggu {
  final String nama;
  final String detail;
  final String jenis;
  const _DonasiMenunggu({required this.nama, required this.detail, required this.jenis});
}

final List<_JadwalHariIni> _mockJadwal = [
  _JadwalHariIni(
    jam: '09:00',
    kelas: 'Matematika Ceria (Kelas 4 SD)',
    ruang: 'Ruang Cempaka',
    relawanId: 'REL-KOOR-01',
    relawanNama: 'Siti Aisyah, S.Pd.',
    jamRange: '09:00 - 10:30 WIB',
    jumlahSiswa: 18,
    status: 'Selesai',
  ),
  _JadwalHariIni(
    jam: '13:30',
    kelas: 'Bahasa Inggris Dasar (Kelas 5 SD)',
    ruang: 'Ruang Melati',
    relawanId: 'BEN-01',
    relawanNama: 'Nisa Ramadhani',
    jamRange: '13:30 - 15:00 WIB',
    jumlahSiswa: 16,
    status: 'Berlangsung',
  ),
  _JadwalHariIni(
    jam: '15:30',
    kelas: 'IPA Eksplorasi (Kelas 7-8 SMP)',
    ruang: 'Ruang Teratai',
    relawanId: 'REL-AJR-02',
    relawanNama: 'Fauzan Ramadhan',
    jamRange: '15:30 - 17:00 WIB',
    jumlahSiswa: 22,
    status: 'Siap Dimulai',
  ),
];

const List<_PresensiAktif> _mockPresensi = [
  _PresensiAktif(
    relawanId: 'REL-KOOR-01',
    kelas: 'Matematika Ceria (Kelas 4 SD)',
    persen: 94,
    hadir: 17,
    izinSakit: 1,
    alfa: 0,
    catatan: 'Ananda Rizky izin sakit, tugas modul sudah dititipkan ke rekan sekelas.',
  ),
];

final List<_DonasiMenunggu> _mockDonasiAwal = [
  const _DonasiMenunggu(nama: 'H. Hendra Wijaya', detail: 'Rp 2.500.000 - BCA - Ref: TRF-88910', jenis: 'Tunai'),
  const _DonasiMenunggu(nama: 'Komunitas Buku Kita', detail: '50 Paket Modul Belajar SD', jenis: 'Barang'),
];

const List<String> _mitraList = ['PT Semen Bersama (CSR)', 'Yayasan Lentera Hati', 'Alumni Kampus 2018'];

const List<String> _trenBulan = ['Des 24', 'Jan 25', 'Feb 25', 'Mar 25', 'Apr 25', 'Mei 25'];
const List<double> _trenMasuk = [9.2, 11.4, 10.8, 14.1, 15.9, 18.4];
const List<double> _trenKeluar = [5.1, 6.0, 5.6, 7.2, 7.8, 8.0];

class DashboardHomeScreen extends StatefulWidget {
  const DashboardHomeScreen({super.key});

  @override
  State<DashboardHomeScreen> createState() => _DashboardHomeScreenState();
}

class _DashboardHomeScreenState extends State<DashboardHomeScreen> {
  late List<_DonasiMenunggu> _antrianDonasi = List.of(_mockDonasiAwal);

  void _verifikasiDonasi(_DonasiMenunggu d) {
    setState(() => _antrianDonasi.remove(d));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Donasi dari ${d.nama} berhasil diverifikasi (simulasi).')),
    );
  }

  void _tolakDonasi(_DonasiMenunggu d) {
    setState(() => _antrianDonasi.remove(d));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Donasi dari ${d.nama} ditolak (simulasi).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    final user = data.currentUser;
    final role = user?.role;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, user, role),
        const SizedBox(height: 18),
        _buildStatCards(data, role, user),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;
          final left = _buildLeftColumn(role, user);
          final right = _buildRightColumn(role, user);
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: left),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: right),
              ],
            );
          }
          return Column(children: [left, const SizedBox(height: 16), right]);
        }),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, UserModel? user, UserRole? role) {
    final actions = <Widget>[];
    if (role == UserRole.koordinator) {
      actions.add(_actionButton('Jadwalkan Kelas', Icons.event_available_rounded, () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Buka form jadwal baru (akan tersedia di modul Relawan & Jadwal).')),
        );
      }));
      actions.add(_actionButton('Ekspor Bulanan', Icons.ios_share_rounded, () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mengekspor ringkasan bulanan (simulasi).')),
        );
      }, outlined: true));
    } else if (role == UserRole.bendahara) {
      actions.add(_actionButton('Catat Donasi', Icons.volunteer_activism_rounded, () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Buka form donasi baru (akan tersedia di modul Donasi & Keuangan).')),
        );
      }));
      actions.add(_actionButton('Ekspor Laporan', Icons.ios_share_rounded, () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mengekspor laporan donasi (simulasi).')),
        );
      }, outlined: true));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Selamat Datang kembali, ${user?.namaLengkap ?? ''}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                role == UserRole.bendahara
                    ? 'Ringkasan arus donasi dan status verifikasi per hari ini.'
                    : role == UserRole.relawan
                        ? 'Ringkasan jadwal mengajar dan presensi Anda hari ini.'
                        : 'Ringkasan operasional bimbel gratis dan arus donasi terkini hari ini.',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              ),
            ],
          ),
        ),
        if (actions.isNotEmpty)
          Wrap(spacing: 8, children: actions),
      ],
    );
  }

  Widget _actionButton(String label, IconData icon, VoidCallback onTap, {bool outlined = false}) {
    if (outlined) {
      return OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label),
      );
    }
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentOrange),
    );
  }

  Widget _buildStatCards(AppData data, UserRole? role, UserModel? user) {
    List<_StatData> stats;

    if (role == UserRole.bendahara) {
      stats = [
        _StatData('Donasi Masuk (Bulan Ini)', 'Rp 18.450.000', Icons.payments_rounded, AppColors.accentGreen, '+12.4% vs Apr'),
        _StatData('Donasi Barang Fisik', '142 Paket', Icons.inventory_2_rounded, AppColors.accentOrange, '98% Disalurkan'),
        _StatData('Saldo Kas Bimbel', 'Rp 42.890.500', Icons.account_balance_wallet_rounded, AppColors.primary, '6.4 bln cukup'),
        _StatData('Menunggu Verifikasi', '${_antrianDonasi.length} Donasi', Icons.pending_actions_rounded, AppColors.accentRed, 'Perlu ditindak'),
      ];
    } else if (role == UserRole.relawan) {
      final jadwalSaya = _mockJadwal.where((j) => j.relawanId == user?.id).toList();
      final totalSiswa = jadwalSaya.fold<int>(0, (sum, j) => sum + j.jumlahSiswa);
      stats = [
        _StatData('Jadwal Saya Hari Ini', '${jadwalSaya.length} Sesi', Icons.event_note_rounded, AppColors.primary, 'Hari ini'),
        _StatData('Siswa Diampu', '$totalSiswa Anak', Icons.groups_2_rounded, AppColors.accentOrange, 'Semua sesi'),
        _StatData('Presensi Rata-rata', '94%', Icons.fact_check_rounded, AppColors.accentGreen, 'Sangat Disiplin'),
        _StatData('Status Akun', user?.terverifikasi == true ? 'Terverifikasi' : 'Menunggu',
            Icons.verified_user_rounded, user?.terverifikasi == true ? AppColors.accentGreen : AppColors.accentOrange, ''),
      ];
    } else {
      stats = [
        _StatData('Relawan Aktif', '${data.relawanList.length} Orang', Icons.groups_rounded, AppColors.primary, '+6 bulan ini'),
        _StatData('Total Siswa Binaan', '${data.siswaList.length} Anak', Icons.school_rounded, AppColors.accentOrange,
            '${data.kelasList.length} Rombel Aktif'),
        _StatData('Donasi Masuk (Bulan Ini)', 'Rp 18.450.000', Icons.payments_rounded, AppColors.accentGreen, '+12.4% vs Apr'),
        _StatData('Donasi Barang Fisik', '142 Paket', Icons.inventory_2_rounded, AppColors.accentOrange, '98% Disalurkan'),
      ];
    }

    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 760;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: stats
            .map((s) => SizedBox(
                  width: isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                  child: _statCard(s),
                ))
            .toList(),
      );
    });
  }

  Widget _statCard(_StatData s) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: s.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(s.icon, color: s.color, size: 18),
              ),
              const Spacer(),
              if (s.badge.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(color: s.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text(s.badge, style: TextStyle(fontSize: 9.5, color: s.color, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(s.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(s.label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildLeftColumn(UserRole? role, UserModel? user) {
    if (role == UserRole.bendahara) {
      return _card(
        title: 'Tren Arus Donasi & Biaya Operasional',
        subtitle: 'Perbandingan donasi terverifikasi vs pengeluaran operasional bulanan.',
        icon: Icons.show_chart_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                _LegendDot(color: AppColors.primary, label: 'Donasi Masuk'),
                SizedBox(width: 14),
                _LegendDot(color: AppColors.accentOrange, label: 'Pengeluaran Operasional'),
              ],
            ),
            const SizedBox(height: 16),
            _simpleBarChart(),
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Saldo Kas Bimbel Terkini: Rp 42.890.500', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Text('Rasio Kecukupan: 6.4 Bulan Operasional',
                    style: TextStyle(fontSize: 12, color: AppColors.accentGreen, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      );
    }

    if (role == UserRole.relawan) {
      final jadwalSaya = _mockJadwal.where((j) => j.relawanId == user?.id).toList();
      return _card(
        title: 'Jadwal Mengajar Saya Hari Ini',
        subtitle: 'Sesi yang ditugaskan kepada Anda pada hari ini.',
        icon: Icons.event_note_rounded,
        child: jadwalSaya.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Tidak ada jadwal mengajar untuk Anda hari ini.', style: TextStyle(color: AppColors.textMuted)),
              )
            : Column(children: jadwalSaya.map((j) => _jadwalTile(j)).toList()),
      );
    }

    return _card(
      title: 'Jadwal Mengajar Hari Ini & Status Ruang',
      subtitle: 'Seluruh sesi yang berjalan pada hari ini di semua rombel.',
      icon: Icons.event_note_rounded,
      child: Column(
        children: [
          ..._mockJadwal.map((j) => _jadwalTile(j)),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accentGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.verified_rounded, size: 16, color: AppColors.accentGreen),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Deteksi Sistem: Nihil Konflik - tidak ada bentrok jadwal pengajar maupun ruang kelas pada seluruh sesi hari ini.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _jadwalTile(_JadwalHariIni j) {
    Color statusColor;
    switch (j.status) {
      case 'Selesai':
        statusColor = AppColors.accentGreen;
        break;
      case 'Berlangsung':
        statusColor = AppColors.accentRed;
        break;
      default:
        statusColor = AppColors.accentOrange;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
            child: Text(j.jam, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(j.kelas, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(6)),
                      child: Text(j.ruang, style: const TextStyle(fontSize: 10)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${j.relawanNama}  -  ${j.jamRange}  -  ${j.jumlahSiswa} Siswa',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(j.status, style: TextStyle(fontSize: 10, color: statusColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _simpleBarChart() {
    final maxVal = 20.0;
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_trenBulan.length, (i) {
          final isLast = i == _trenBulan.length - 1;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isLast) Text('Rp ${_trenMasuk[i]}jt', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 10,
                      height: (_trenMasuk[i] / maxVal) * 110,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: isLast ? AppColors.primary : AppColors.primary.withValues(alpha: 0.7),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                    Container(
                      width: 10,
                      height: (_trenKeluar[i] / maxVal) * 110,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accentOrange.withValues(alpha: isLast ? 1 : 0.7),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_trenBulan[i], style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildRightColumn(UserRole? role, UserModel? user) {
    if (role == UserRole.bendahara) {
      return Column(
        children: [
          _card(
            title: 'Verifikasi Donasi',
            subtitle: '${_antrianDonasi.length} donasi menunggu tindak lanjut.',
            icon: Icons.fact_check_outlined,
            child: _antrianDonasi.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Semua donasi sudah diverifikasi.', style: TextStyle(color: AppColors.textMuted)),
                  )
                : Column(children: _antrianDonasi.map((d) => _donasiTile(d)).toList()),
          ),
          const SizedBox(height: 16),
          _mitraCard(canAdd: true),
        ],
      );
    }

    if (role == UserRole.relawan) {
      final presensiSaya = _mockPresensi.where((p) => p.relawanId == user?.id).toList();
      return _card(
        title: 'Presensi Sesi yang Saya Ampu',
        subtitle: 'Status kehadiran siswa pada sesi yang sedang/sudah berjalan.',
        icon: Icons.fact_check_outlined,
        child: presensiSaya.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(8),
                child: Text('Belum ada sesi yang dimulai hari ini.', style: TextStyle(color: AppColors.textMuted)),
              )
            : Column(children: presensiSaya.map((p) => _presensiTile(p)).toList()),
      );
    }

    return Column(
      children: [
        _card(
          title: 'Presensi Sesi Aktif',
          subtitle: 'Progres kehadiran siswa pada sesi yang sedang/sudah berjalan hari ini.',
          icon: Icons.fact_check_outlined,
          child: Column(children: _mockPresensi.map((p) => _presensiTile(p)).toList()),
        ),
        const SizedBox(height: 16),
        _card(
          title: 'Ringkasan Donasi Bulan Ini',
          subtitle: 'Khusus pemantauan - pengelolaan rinci ada di peran Bendahara.',
          icon: Icons.payments_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _KeyValueRow(label: 'Total Masuk', value: 'Rp 18.450.000'),
              _KeyValueRow(label: 'Donasi Barang', value: '142 Paket'),
              _KeyValueRow(label: 'Menunggu Verifikasi', value: '2 Donasi'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _donasiTile(_DonasiMenunggu d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(d.nama, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: (d.jenis == 'Tunai' ? AppColors.accentGreen : AppColors.accentOrange).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(d.jenis,
                    style: TextStyle(
                        fontSize: 10,
                        color: d.jenis == 'Tunai' ? AppColors.accentGreen : AppColors.accentOrange,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(d.detail, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _verifikasiDonasi(d),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
                  child: const Text('Verifikasi', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _tolakDonasi(d),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      foregroundColor: AppColors.accentRed,
                      side: const BorderSide(color: AppColors.accentRed)),
                  child: const Text('Tolak', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _presensiTile(_PresensiAktif p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(p.kelas, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
              Text('${p.persen}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.accentGreen)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: p.persen / 100,
              minHeight: 6,
              backgroundColor: AppColors.border,
              color: AppColors.accentGreen,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _miniStat('Hadir', '${p.hadir}'),
              _miniStat('Izin/Sakit', '${p.izinSakit}'),
              _miniStat('Alfa', '${p.alfa}'),
            ],
          ),
          if (p.catatan != null) ...[
            const SizedBox(height: 6),
            Text('*Catatan: ${p.catatan}', style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _mitraCard({bool canAdd = false}) {
    return _card(
      title: 'Mitra Kerja Sama',
      subtitle: 'Dukungan berkelanjutan untuk sarana belajar gratis adik-adik binaan SIRELA.',
      icon: Icons.handshake_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _mitraList
                .map((m) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20)),
                      child: Text(m, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Kemitraan Aktif: ${_mitraList.length} Lembaga', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
              if (canAdd)
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Buka form tambah MoU mitra (simulasi).')),
                    );
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah MoU', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required String subtitle, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String badge;
  const _StatData(this.label, this.value, this.icon, this.color, this.badge);
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  const _KeyValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}