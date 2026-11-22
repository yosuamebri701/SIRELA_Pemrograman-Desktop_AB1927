import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../models/donasi_model.dart';
import '../../widgets/donasi_charts.dart';

class DonasiLaporanScreen extends StatefulWidget {
  const DonasiLaporanScreen({super.key});

  @override
  State<DonasiLaporanScreen> createState() => _DonasiLaporanScreenState();
}

class _DonasiLaporanScreenState extends State<DonasiLaporanScreen> {
  // Filter
  int _jumlahBulan = 6;
  String _jenis = 'Tunai';

  // Status pemuatan
  bool _loading = true;
  String? _error;
  int _permintaan = 0; // penanda permintaan terbaru, supaya hasil lama diabaikan

  // Hasil query
  String _jenisHasil = 'Tunai';
  List<TotalBulanan> _seriTotal = [];
  List<TotalBulanan> _seriJumlah = [];
  Map<String, int> _perStatus = {};
  Map<String, int> _perJenis = {};

  @override
  void initState() {
    super.initState();
    _muat();
  }

  /// Mengambil data laporan dari MySQL sesuai filter yang dipilih.
  Future<void> _muat() async {
    final id = ++_permintaan;
    final n = _jumlahBulan;
    final jenis = _jenis;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final now = DateTime.now();
      final awal = DateTime(now.year, now.month - (n - 1), 1);
      final dari = tanggalIso(awal); // yyyy-MM-01
      final sampai = '${tanggalIso(DateTime(now.year, now.month, 1)).substring(0, 7)}-31';
      final data = AppData.instance;

      final rekap = await data.rekapDonasiPerBulan(jenis: jenis, dari: dari, sampai: sampai);
      final perStatus = await data.rekapDonasiPerStatus(dari: dari, sampai: sampai);
      final perJenis = await data.rekapDonasiPerJenis(dari: dari, sampai: sampai);

      if (!mounted || id != _permintaan) return;

      // Bulan tanpa donasi tidak muncul di hasil query, jadi diisi 0 agar grafik utuh.
      final peta = {for (final r in rekap) r.bulan: r};
      final seriTotal = <TotalBulanan>[];
      final seriJumlah = <TotalBulanan>[];
      for (var i = 0; i < n; i++) {
        final dt = DateTime(awal.year, awal.month + i, 1);
        final key = tanggalIso(dt).substring(0, 7);
        final label = '${kNamaBulanSingkat[dt.month - 1]} ${dt.year % 100}';
        final r = peta[key];
        seriTotal.add(TotalBulanan(label, r?.total ?? 0));
        seriJumlah.add(TotalBulanan(label, r?.jumlah ?? 0));
      }

      setState(() {
        _jenisHasil = jenis;
        _seriTotal = seriTotal;
        _seriJumlah = seriJumlah;
        _perStatus = perStatus;
        _perJenis = perJenis;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || id != _permintaan) return;
      setState(() {
        _error = 'Gagal mengambil data laporan: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tunai = _jenisHasil == 'Tunai';
    String fmt(int v) => tunai ? formatRupiah(v) : '$v unit';
    String ringkas(int v) => tunai ? ringkasRupiah(v) : '$v';

    final total = _seriTotal.fold<int>(0, (a, e) => a + e.total);
    final jumlah = _seriJumlah.fold<int>(0, (a, e) => a + e.total);
    final rata = jumlah == 0 ? 0 : total ~/ jumlah;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          title: 'Laporan Donasi',
          subtitle: 'Data diambil dari MySQL (query SUM/COUNT dengan GROUP BY). '
              'Yang dihitung pada grafik batang dan garis hanya donasi Terverifikasi.',
          icon: Icons.insert_chart_outlined_rounded,
          trailing: IconButton(
            tooltip: 'Muat ulang data',
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: _muat,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 24,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Periode:', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: _jumlahBulan,
                        items: const [3, 6, 12]
                            .map((n) => DropdownMenuItem(value: n, child: Text('$n bulan terakhir')))
                            .toList(),
                        onChanged: (v) {
                          setState(() => _jumlahBulan = v ?? 6);
                          _muat();
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Jenis donasi:', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _jenis,
                        items: const [
                          DropdownMenuItem(value: 'Tunai', child: Text('Tunai (Rupiah)')),
                          DropdownMenuItem(value: 'Barang', child: Text('Barang (unit)')),
                        ],
                        onChanged: (v) {
                          setState(() => _jenis = v ?? 'Tunai');
                          _muat();
                        },
                      ),
                    ],
                  ),
                ],
              ),
              if (_loading) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: AppColors.accentRed, fontSize: 12)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final perRow = c.maxWidth >= 800 ? 3 : 1;
          final w = (c.maxWidth - 12 * (perRow - 1)) / perRow;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: w,
                child: _mini(tunai ? 'Total Donasi Tunai' : 'Total Donasi Barang', fmt(total),
                    AppColors.accentGreen),
              ),
              SizedBox(
                width: w,
                child: _mini('Jumlah Transaksi', '$jumlah transaksi', AppColors.primary),
              ),
              SizedBox(
                width: w,
                child: _mini('Rata-rata per Transaksi', fmt(rata), AppColors.accentOrange),
              ),
            ],
          );
        }),
        const SizedBox(height: 16),
        _card(
          title: tunai ? 'Bar Chart: Donasi Tunai per Bulan' : 'Bar Chart: Donasi Barang per Bulan',
          subtitle: 'Dikelompokkan per bulan, bulan terbaru di sebelah kanan.',
          icon: Icons.bar_chart_rounded,
          child: DonasiBarChart(data: _seriTotal, formatNilai: ringkas),
        ),
        const SizedBox(height: 16),
        _card(
          title: 'Line Chart: Jumlah Transaksi per Bulan',
          subtitle: 'Banyaknya donasi terverifikasi setiap bulan (jenis donasi sesuai filter).',
          icon: Icons.show_chart_rounded,
          child: DonasiLineChart(data: _seriJumlah),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final statusCard = _card(
            title: 'Pie Chart: Status Transaksi',
            subtitle: 'Jumlah donasi menurut status pada periode terpilih.',
            icon: Icons.donut_large_rounded,
            child: DonasiPieChart(
              centerLabel: 'transaksi',
              slices: [
                PieSlice('Terverifikasi', _perStatus['Terverifikasi'] ?? 0, AppColors.accentGreen),
                PieSlice('Menunggu', _perStatus['Menunggu'] ?? 0, AppColors.accentOrange),
                PieSlice('Ditolak', _perStatus['Ditolak'] ?? 0, AppColors.accentRed),
              ],
            ),
          );
          final jenisCard = _card(
            title: 'Pie Chart: Komposisi Jenis Donasi',
            subtitle: 'Transaksi terverifikasi pada periode terpilih: tunai vs barang.',
            icon: Icons.pie_chart_outline_rounded,
            child: DonasiPieChart(
              centerLabel: 'terverifikasi',
              slices: [
                PieSlice('Tunai', _perJenis['Tunai'] ?? 0, AppColors.primary),
                PieSlice('Barang', _perJenis['Barang'] ?? 0, AppColors.accentOrange),
              ],
            ),
          );
          if (c.maxWidth >= 900) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: statusCard),
                const SizedBox(width: 16),
                Expanded(child: jenisCard),
              ],
            );
          }
          return Column(children: [statusCard, const SizedBox(height: 16), jenisCard]);
        }),
        const SizedBox(height: 16),
        _card(
          title: 'Rekap per Bulan',
          subtitle: 'Hasil pengelompokan (GROUP BY bulan) yang menjadi sumber grafik di atas.',
          icon: Icons.table_chart_outlined,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.background),
              columns: const [
                DataColumn(label: Text('Bulan')),
                DataColumn(label: Text('Jumlah Transaksi')),
                DataColumn(label: Text('Total')),
              ],
              rows: [
                for (var i = 0; i < _seriTotal.length; i++)
                  DataRow(cells: [
                    DataCell(Text(_seriTotal[i].label)),
                    DataCell(Text('${_seriJumlah[i].total}')),
                    DataCell(Text(fmt(_seriTotal[i].total))),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _mini(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _card({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text(subtitle,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}