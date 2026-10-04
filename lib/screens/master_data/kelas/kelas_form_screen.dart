import 'package:flutter/material.dart';
import '../../../data/app_data.dart';
import '../../../models/kelas_model.dart';
import '../../../widgets/custom_text_field.dart';

class KelasFormScreen extends StatefulWidget {
  final KelasModel? existing;
  const KelasFormScreen({super.key, this.existing});

  @override
  State<KelasFormScreen> createState() => _KelasFormScreenState();
}

class _KelasFormScreenState extends State<KelasFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _mapelController;
  late TextEditingController _tingkatController;
  String? _relawanId;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _namaController = TextEditingController(text: e?.namaKelas ?? '');
    _mapelController = TextEditingController(text: e?.mapel ?? '');
    _tingkatController = TextEditingController(text: e?.tingkat ?? '');
    _relawanId = e?.relawanId;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = AppData.instance;
    if (isEdit) {
      widget.existing!
        ..namaKelas = _namaController.text.trim()
        ..mapel = _mapelController.text.trim()
        ..tingkat = _tingkatController.text.trim()
        ..relawanId = _relawanId ?? '';
      data.updateKelas(widget.existing!);
    } else {
      data.addKelas(KelasModel(
        id: 'KLS-${(data.kelasList.length + 1).toString().padLeft(2, '0')}',
        namaKelas: _namaController.text.trim(),
        mapel: _mapelController.text.trim(),
        tingkat: _tingkatController.text.trim(),
        relawanId: _relawanId ?? '',
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final relawanList = AppData.instance.relawanList;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Data Kelas' : 'Tambah Kelas Baru'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  label: 'Nama Kelas',
                  controller: _namaController,
                  hint: 'Contoh: Matematika Dasar A',
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Mata Pelajaran',
                  controller: _mapelController,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Tingkat / Jenjang',
                  controller: _tingkatController,
                  hint: 'Contoh: Kelas 3-4 SD',
                ),
                const SizedBox(height: 12),
                const Text('Relawan Pengajar', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: relawanList.any((r) => r.id == _relawanId) ? _relawanId : null,
                  hint: const Text('Pilih relawan'),
                  items: relawanList
                      .map((r) => DropdownMenuItem(value: r.id, child: Text(r.nama)))
                      .toList(),
                  onChanged: (v) => setState(() => _relawanId = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        ElevatedButton(onPressed: _save, child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah')),
      ],
    );
  }
}
