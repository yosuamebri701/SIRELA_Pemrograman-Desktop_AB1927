import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../data/app_data.dart';
import '../../../models/kelas_model.dart';
import 'kelas_form_screen.dart';

class KelasListScreen extends StatefulWidget {
  const KelasListScreen({super.key});

  @override
  State<KelasListScreen> createState() => _KelasListScreenState();
}

class _KelasListScreenState extends State<KelasListScreen> {
  void _openForm({KelasModel? existing}) {
    showDialog(
      context: context,
      builder: (_) => KelasFormScreen(existing: existing),
    ).then((_) => setState(() {}));
  }

  void _confirmDelete(KelasModel k) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Data Kelas'),
        content: Text('Yakin ingin menghapus "${k.namaKelas}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
            onPressed: () {
              AppData.instance.deleteKelas(k.id);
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
    final list = data.kelasList;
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
                child: Text('Master Data Kelas',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Kelas'),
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
                    DataColumn(label: Text('Nama Kelas')),
                    DataColumn(label: Text('Mapel')),
                    DataColumn(label: Text('Tingkat')),
                    DataColumn(label: Text('Wali Kelas')),
                    DataColumn(label: Text('Aksi')),
                  ],
                  rows: list.map((k) {
                    return DataRow(cells: [
                      DataCell(Text(k.id)),
                      DataCell(Text(k.namaKelas)),
                      DataCell(Text(k.mapel)),
                      DataCell(Text(k.tingkat)),
                      DataCell(Text(data.relawanNamaById(k.relawanId))),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                            onPressed: () => _openForm(existing: k),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.accentRed),
                            onPressed: () => _confirmDelete(k),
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
              child: Text('Belum ada data kelas.', style: TextStyle(color: AppColors.textMuted)),
            ),
        ],
      ),
    );
  }
}