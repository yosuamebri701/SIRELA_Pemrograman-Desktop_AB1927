import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../data/app_data.dart';
import '../../../models/relawan_model.dart';
import '../../../widgets/custom_text_field.dart';

class RelawanFormScreen extends StatefulWidget {
  final RelawanModel? existing;
  const RelawanFormScreen({super.key, this.existing});

  @override
  State<RelawanFormScreen> createState() => _RelawanFormScreenState();
}

class _RelawanFormScreenState extends State<RelawanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _nikController;
  late TextEditingController _waController;
  late TextEditingController _mapelController;
  String _jenisKelamin = 'Laki-laki';
  String _statusAktif = 'Aktif';

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _namaController = TextEditingController(text: e?.nama ?? '');
    _nikController = TextEditingController(text: e?.nik ?? '');
    _waController = TextEditingController(text: e?.noWhatsapp ?? '');
    _mapelController = TextEditingController(text: e?.mataPelajaran ?? '');
    _jenisKelamin = e?.jenisKelamin ?? 'Laki-laki';
    _statusAktif = e?.statusAktif ?? 'Aktif';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = AppData.instance;
    if (isEdit) {
      widget.existing!
        ..nama = _namaController.text.trim()
        ..nik = _nikController.text.trim()
        ..jenisKelamin = _jenisKelamin
        ..noWhatsapp = _waController.text.trim()
        ..mataPelajaran = _mapelController.text.trim()
        ..statusAktif = _statusAktif;
      data.updateRelawan(widget.existing!);
    } else {
      data.addRelawan(RelawanModel(
        id: 'REL-${data.relawanList.length + 1}'.padLeft(3, '0'),
        nama: _namaController.text.trim(),
        nik: _nikController.text.trim(),
        jenisKelamin: _jenisKelamin,
        noWhatsapp: _waController.text.trim(),
        mataPelajaran: _mapelController.text.trim(),
        statusAktif: _statusAktif,
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEdit ? 'Edit Data Relawan' : 'Tambah Relawan Baru'),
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
                  label: 'NIK',
                  controller: _nikController,
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                const Text('Jenis Kelamin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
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
                CustomTextField(
                  label: 'Nomor WhatsApp',
                  controller: _waController,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Mata Pelajaran Diampu',
                  controller: _mapelController,
                  hint: 'Contoh: Matematika SD',
                ),
                const SizedBox(height: 12),
                const Text('Status Keaktifan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _statusAktif,
                  items: const [
                    DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                    DropdownMenuItem(value: 'Nonaktif', child: Text('Nonaktif')),
                  ],
                  onChanged: (v) => setState(() => _statusAktif = v!),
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
