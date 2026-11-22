import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../data/app_data.dart';
import '../../../models/siswa_model.dart';
import 'siswa_form_screen.dart';

class SiswaListScreen extends StatefulWidget {
  const SiswaListScreen({super.key});

  @override
  State<SiswaListScreen> createState() => _SiswaListScreenState();
}

class _SiswaListScreenState extends State<SiswaListScreen> {
  void _openForm({SiswaModel? existing}) {
    showDialog(
      context: context,
      builder: (_) => SiswaFormScreen(existing: existing),
    ).then((_) => setState(() {}));
  }

  void _confirmDelete(SiswaModel s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Data Siswa'),
        content: Text('Yakin ingin menghapus data "${s.nama}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
            onPressed: () {
              AppData.instance.deleteSiswa(s.id);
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
    final data = AppData.instance;
    final list = data.siswaList;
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
                child: Text('Master Data Siswa',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Siswa'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AppColors.background),
                  columns: const [
                    DataColumn(label: Text('ID')),
                    DataColumn(label: Text('Nama')),
                    DataColumn(label: Text('NIS')),
                    DataColumn(label: Text('Kelas')),
                    DataColumn(label: Text('Orang Tua')),
                    DataColumn(label: Text('No. HP')),
                    DataColumn(label: Text('Aksi')),
                  ],
                  rows: list.map((s) {
                    final kelasMatch = data.kelasList.where((k) => k.id == s.kelasId);
                    final kelasNama = kelasMatch.isEmpty ? '-' : kelasMatch.first.namaKelas;
                    return DataRow(cells: [
                      DataCell(Text(s.id)),
                      DataCell(Text(s.nama)),
                      DataCell(Text(s.nis)),
                      DataCell(Text(kelasNama)),
                      DataCell(Text(s.namaOrtu)),
                      DataCell(Text(s.noHp)),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                            onPressed: () => _openForm(existing: s),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.accentRed),
                            onPressed: () => _confirmDelete(s),
                          ),
                        ],
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Belum ada data siswa.', style: TextStyle(color: AppColors.textMuted)),
            ),
        ],
      ),
    );
  }
}