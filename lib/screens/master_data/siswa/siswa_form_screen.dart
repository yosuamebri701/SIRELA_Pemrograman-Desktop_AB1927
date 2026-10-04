import 'package:flutter/material.dart';
import '../../../data/app_data.dart';
import '../../../models/siswa_model.dart';
import '../../../widgets/custom_text_field.dart';

class SiswaFormScreen extends StatefulWidget {
  final SiswaModel? existing;
  const SiswaFormScreen({super.key, this.existing});

  @override
  State<SiswaFormScreen> createState() => _SiswaFormScreenState();
}

class _SiswaFormScreenState extends State<SiswaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _nisController;
  late TextEditingController _alamatController;
  late TextEditingController _ortuController;
  late TextEditingController _hpController;
  String _jenisKelamin = 'Laki-laki';
  String? _kelasId;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _namaController = TextEditingController(text: e?.nama ?? '');
    _nisController = TextEditingController(text: e?.nis ?? '');
    _alamatController = TextEditingController(text: e?.alamat ?? '');
    _ortuController = TextEditingController(text: e?.namaOrtu ?? '');
    _hpController = TextEditingController(text: e?.noHp ?? '');
    _jenisKelamin = e?.jenisKelamin ?? 'Laki-laki';
    _kelasId = e?.kelasId;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = AppData.instance;
    if (isEdit) {
      widget.existing!
        ..nama = _namaController.text.trim()
        ..nis = _nisController.text.trim()
        ..jenisKelamin = _jenisKelamin
        ..alamat = _alamatController.text.trim()
        ..namaOrtu = _ortuController.text.trim()
        ..noHp = _hpController.text.trim()
        ..kelasId = _kelasId ?? '';
      data.updateSiswa(widget.existing!);
    } else {
      data.addSiswa(SiswaModel(
        id: 'SIS-${(data.siswaList.length + 1).toString().padLeft(3, '0')}',
        nama: _namaController.text.trim(),
        nis: _nisController.text.trim(),
        jenisKelamin: _jenisKelamin,
        alamat: _alamatController.text.trim(),
        namaOrtu: _ortuController.text.trim(),
        noHp: _hpController.text.trim(),
        kelasId: _kelasId ?? '',
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final kelasList = AppData.instance.kelasList;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Data Siswa' : 'Tambah Siswa Baru'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  label: 'Nama Lengkap',
                  controller: _namaController,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'NIS',
                  controller: _nisController,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                const Text('Jenis Kelamin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('Laki-laki', style: TextStyle(fontSize: 13)),
                        value: 'Laki-laki',
                        groupValue: _jenisKelamin,
                        onChanged: (v) => setState(() => _jenisKelamin = v!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('Perempuan', style: TextStyle(fontSize: 13)),
                        value: 'Perempuan',
                        groupValue: _jenisKelamin,
                        onChanged: (v) => setState(() => _jenisKelamin = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('Kelas', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: kelasList.any((k) => k.id == _kelasId) ? _kelasId : null,
                  hint: const Text('Pilih kelas'),
                  items: kelasList
                      .map((k) => DropdownMenuItem(value: k.id, child: Text(k.namaKelas)))
                      .toList(),
                  onChanged: (v) => setState(() => _kelasId = v),
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Alamat', controller: _alamatController),
                const SizedBox(height: 12),
                CustomTextField(label: 'Nama Orang Tua / Wali', controller: _ortuController),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'No. HP Orang Tua',
                  controller: _hpController,
                  keyboardType: TextInputType.phone,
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
