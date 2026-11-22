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
  late TextEditingController _domisiliController;
  late TextEditingController _mapelController;
  late TextEditingController _akunController;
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
    _domisiliController = TextEditingController(text: e?.domisili ?? '');
    _mapelController = TextEditingController(text: e?.mataPelajaran ?? '');
    _akunController = TextEditingController(text: e?.akun ?? '');
    _jenisKelamin = e?.jenisKelamin ?? 'Laki-laki';
    _statusAktif = e?.statusAktif ?? 'Nonaktif';
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _waController.dispose();
    _domisiliController.dispose();
    _mapelController.dispose();
    _akunController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = AppData.instance;

    final nikBaru = _nikController.text.trim();
    if (!isEdit && data.relawanList.any((r) => r.nik == nikBaru)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIK sudah terdaftar.')),
      );
      return;
    }

    if (isEdit) {
      final r = widget.existing!;
      r
        ..nama = _namaController.text.trim()
        ..nik = _nikController.text.trim()
        ..jenisKelamin = _jenisKelamin
        ..noWhatsapp = _waController.text.trim()
        ..domisili = _domisiliController.text.trim()
        ..mataPelajaran = _mapelController.text.trim()
        ..akun = _akunController.text.trim();
      // Status keaktifan hanya bisa diubah kalau relawan sudah terverifikasi.
      if (r.terverifikasi) r.statusAktif = _statusAktif;
      data.updateRelawan(r);
    } else {
      // Relawan baru selalu mulai dari "Menunggu verifikasi KTP" dan belum aktif.
      data.addRelawan(RelawanModel(
        id: 'REL-${DateTime.now().millisecondsSinceEpoch}',
        nama: _namaController.text.trim(),
        nik: _nikController.text.trim(),
        jenisKelamin: _jenisKelamin,
        noWhatsapp: _waController.text.trim(),
        domisili: _domisiliController.text.trim(),
        mataPelajaran: _mapelController.text.trim(),
        akun: _akunController.text.trim(),
        statusAktif: 'Nonaktif',
        statusVerifikasi: 'Menunggu',
      ));
    }
    Navigator.of(context).pop();
  }

  String? _wajib(String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final bisaUbahStatus = isEdit && widget.existing!.terverifikasi;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Data Relawan' : 'Daftarkan Relawan Baru'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isEdit)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accentOrange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Relawan baru berstatus "Menunggu Berkas KTP" dan baru bisa '
                      'dijadwalkan mengajar setelah KTP-nya diverifikasi.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                CustomTextField(label: 'Nama Lengkap', controller: _namaController, validator: _wajib),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'NIK',
                  controller: _nikController,
                  keyboardType: TextInputType.number,
                  validator: _wajib,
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
                  validator: _wajib,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Domisili',
                  controller: _domisiliController,
                  hint: 'Contoh: Babakan Ciparay, Bandung',
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Bidang Mapel & Minat',
                  controller: _mapelController,
                  hint: 'Pisahkan dengan koma. Contoh: Matematika SD, IPA SMP',
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Username Akun (opsional)',
                  controller: _akunController,
                  hint: 'Kosongkan jika tanpa akun login',
                ),
                if (isEdit) ...[
                  const SizedBox(height: 12),
                  const Text('Status Keaktifan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _statusAktif,
                    items: const [
                      DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                      DropdownMenuItem(value: 'Cuti', child: Text('Cuti')),
                      DropdownMenuItem(value: 'Nonaktif', child: Text('Nonaktif')),
                    ],
                    onChanged: bisaUbahStatus ? (v) => setState(() => _statusAktif = v!) : null,
                  ),
                  if (!bisaUbahStatus)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Status keaktifan diatur otomatis setelah KTP diverifikasi.',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        ElevatedButton(onPressed: _save, child: Text(isEdit ? 'Simpan Perubahan' : 'Daftarkan')),
      ],
    );
  }
}
