import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../data/app_data.dart';
import '../../../models/relawan_model.dart';
import 'relawan_form_screen.dart';

class RelawanListScreen extends StatefulWidget {
  const RelawanListScreen({super.key});

  @override
  State<RelawanListScreen> createState() => _RelawanListScreenState();
}

class _RelawanListScreenState extends State<RelawanListScreen> {
  void _openForm({RelawanModel? existing}) {
    showDialog(
      context: context,
      builder: (_) => RelawanFormScreen(existing: existing),
    ).then((_) => setState(() {}));
  }

  void _confirmDelete(RelawanModel r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Data Relawan'),
        content: Text('Yakin ingin menghapus data "${r.nama}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
            onPressed: () {
              AppData.instance.deleteRelawan(r.id);
              Navigator.of(context).pop();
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
    final list = AppData.instance.relawanList;
    return Container(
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
              const Expanded(
                child: Text('Master Data Relawan',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Relawan'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.background),
              columns: const [
                DataColumn(label: Text('ID')),
                DataColumn(label: Text('Nama')),
                DataColumn(label: Text('NIK')),
                DataColumn(label: Text('WhatsApp')),
                DataColumn(label: Text('Mapel')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: list.map((r) {
                return DataRow(cells: [
                  DataCell(Text(r.id)),
                  DataCell(Text(r.nama)),
                  DataCell(Text(r.nik)),
                  DataCell(Text(r.noWhatsapp)),
                  DataCell(Text(r.mataPelajaran, overflow: TextOverflow.ellipsis)),
                  DataCell(_statusBadge(r.statusAktif)),
                  DataCell(Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                        onPressed: () => _openForm(existing: r),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.accentRed),
                        onPressed: () => _confirmDelete(r),
                      ),
                    ],
                  )),
                ]);
              }).toList(),
            ),
          ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Belum ada data relawan.', style: TextStyle(color: AppColors.textMuted)),
            ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final isAktif = status == 'Aktif';
    final color = isAktif ? AppColors.accentGreen : AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
    );
  }
}
