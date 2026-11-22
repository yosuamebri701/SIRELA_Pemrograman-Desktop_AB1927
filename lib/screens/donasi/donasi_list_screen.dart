import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../models/donasi_model.dart';
import 'donasi_form_screen.dart';

class DonasiListScreen extends StatefulWidget {
  const DonasiListScreen({super.key});

  @override
  State<DonasiListScreen> createState() => _DonasiListScreenState();
}

class _DonasiListScreenState extends State<DonasiListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filterStatus = 'Semua';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DonasiModel> get _filtered {
    final q = _query.trim().toLowerCase();
    final list = AppData.instance.donasiList.where((d) {
      final okStatus = _filterStatus == 'Semua' || d.status == _filterStatus;
      final okQuery = q.isEmpty ||
          d.donatur.toLowerCase().contains(q) ||
          d.keterangan.toLowerCase().contains(q);
      return okStatus && okQuery;
    }).toList();
    list.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return list;
  }

  void _openForm({DonasiModel? existing}) {
    showDialog(
      context: context,
      builder: (_) => DonasiFormScreen(existing: existing),
    ).then((_) => setState(() {}));
  }

  void _konfirmasiVerifikasi(DonasiModel d, bool setuju) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(setuju ? 'Setujui Donasi' : 'Tolak Donasi'),
        content: Text(
          '${setuju ? 'Verifikasi' : 'Tolak'} donasi dari "${d.donatur}" '
          '(${d.isTunai ? formatRupiah(d.nominal) : '${d.jumlahBarang} unit'})?\n\n'
          'Setelah ini data donasi dikunci dan tidak bisa diubah lagi.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: setuju ? AppColors.accentGreen : AppColors.accentRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(setuju ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    ).then((ok) {
      if (ok != true || !mounted) return;
      AppData.instance.verifikasiDonasi(d.id, setuju);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Donasi dari ${d.donatur} ${setuju ? 'diverifikasi' : 'ditolak'}.',
          ),
        ),
      );
    });
  }

  void _confirmDelete(DonasiModel d) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Donasi'),
        content: Text('Yakin ingin menghapus donasi dari "${d.donatur}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
            onPressed: () {
              AppData.instance.deleteDonasi(d.id);
              Navigator.of(ctx).pop();
              setState(() {});
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    final list = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, constraints) {
          final perRow = constraints.maxWidth >= 900 ? 4 : 2;
          final w = (constraints.maxWidth - 12 * (perRow - 1)) / perRow;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: w,
                child: _statCard('Donasi Tunai (Terverifikasi)', formatRupiah(data.totalDonasiTunai),
                    Icons.payments_rounded, AppColors.accentGreen),
              ),
              SizedBox(
                width: w,
                child: _statCard('Donasi Barang (Terverifikasi)', '${data.totalDonasiBarang} unit',
                    Icons.inventory_2_rounded, AppColors.accentOrange),
              ),
              SizedBox(
                width: w,
                child: _statCard('Menunggu Verifikasi', '${data.jumlahDonasiMenunggu} donasi',
                    Icons.pending_actions_rounded, AppColors.accentRed),
              ),
              SizedBox(
                width: w,
                child: _statCard('Total Transaksi', '${data.donasiList.length} catatan',
                    Icons.receipt_long_rounded, AppColors.primary),
              ),
            ],
          );
        }),
        const SizedBox(height: 16),
        Container(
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
                  SizedBox(
                    width: 260,
                    height: 40,
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(fontSize: 13),
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        hintText: 'Cari donatur atau keterangan...',
                        prefixIcon: Icon(Icons.search, size: 18),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Status:', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _filterStatus,
                    items: ['Semua', ...kStatusDonasi]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _filterStatus = v ?? 'Semua'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AppColors.background),
                  columns: const [
                    DataColumn(label: Text('Tanggal')),
                    DataColumn(label: Text('Donatur')),
                    DataColumn(label: Text('Jenis')),
                    DataColumn(label: Text('Nilai')),
                    DataColumn(label: Text('Keterangan')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Aksi')),
                  ],
                  rows: list.map(_row).toList(),
                ),
              ),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Tidak ada data donasi.',
                      style: TextStyle(color: AppColors.textMuted)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  DataRow _row(DonasiModel d) {
    return DataRow(cells: [
      DataCell(Text(formatTanggal(d.tanggal))),
      DataCell(Text(d.donatur)),
      DataCell(Text(d.jenis)),
      DataCell(Text(d.isTunai ? formatRupiah(d.nominal) : '${d.jumlahBarang} unit')),
      DataCell(ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: Text(d.keterangan, overflow: TextOverflow.ellipsis),
      )),
      DataCell(_statusPill(d.status)),
      DataCell(d.menunggu
          ? Row(
              children: [
                IconButton(
                  tooltip: 'Setujui',
                  icon: const Icon(Icons.check_circle_outline, size: 20, color: AppColors.accentGreen),
                  onPressed: () => _konfirmasiVerifikasi(d, true),
                ),
                IconButton(
                  tooltip: 'Tolak',
                  icon: const Icon(Icons.cancel_outlined, size: 20, color: AppColors.accentOrange),
                  onPressed: () => _konfirmasiVerifikasi(d, false),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                  onPressed: () => _openForm(existing: d),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.accentRed),
                  onPressed: () => _confirmDelete(d),
                ),
              ],
            )
          : const Tooltip(
              message: 'Sudah final, tidak dapat diubah',
              child: Icon(Icons.lock_outline, size: 18, color: AppColors.textMuted),
            )),
    ]);
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.volunteer_activism_rounded, color: AppColors.primary),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Donasi & Kas',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 2),
                Text(
                  'Catat donasi masuk, lalu verifikasi sebelum dihitung ke kas.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Catat Donasi'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                const SizedBox(height: 3),
                Text(value,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String status) {
    final Color c;
    switch (status) {
      case 'Terverifikasi':
        c = AppColors.accentGreen;
        break;
      case 'Ditolak':
        c = AppColors.accentRed;
        break;
      default:
        c = AppColors.accentOrange;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c)),
    );
  }
}