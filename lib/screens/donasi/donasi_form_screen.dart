import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../models/donasi_model.dart';
import '../../widgets/custom_text_field.dart';

class DonasiFormScreen extends StatefulWidget {
  final DonasiModel? existing;
  const DonasiFormScreen({super.key, this.existing});

  @override
  State<DonasiFormScreen> createState() => _DonasiFormScreenState();
}

class _DonasiFormScreenState extends State<DonasiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _donaturController;
  late TextEditingController _nilaiController;
  late TextEditingController _keteranganController;
  late TextEditingController _tanggalController;
  String _jenis = 'Tunai';
  late DateTime _tanggal;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _jenis = e?.jenis ?? 'Tunai';
    _tanggal = e == null ? DateTime.now() : (DateTime.tryParse(e.tanggal) ?? DateTime.now());
    _donaturController = TextEditingController(text: e?.donatur ?? '');
    _nilaiController = TextEditingController(
      text: e == null ? '' : (e.isTunai ? e.nominal.toString() : e.jumlahBarang.toString()),
    );
    _keteranganController = TextEditingController(text: e?.keterangan ?? '');
    _tanggalController = TextEditingController(text: formatTanggal(tanggalIso(_tanggal)));
  }

  @override
  void dispose() {
    _donaturController.dispose();
    _nilaiController.dispose();
    _keteranganController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  /// Ambil angka saja dari input, jadi "2.500.000" tetap terbaca 2500000.
  int _parseNilai() =>
      int.tryParse(_nilaiController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _tanggal = picked;
        _tanggalController.text = formatTanggal(tanggalIso(picked));
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final data = AppData.instance;
    final nilai = _parseNilai();
    final isTunai = _jenis == 'Tunai';

    if (isEdit) {
      widget.existing!
        ..donatur = _donaturController.text.trim()
        ..jenis = _jenis
        ..nominal = isTunai ? nilai : 0
        ..jumlahBarang = isTunai ? 0 : nilai
        ..keterangan = _keteranganController.text.trim()
        ..tanggal = tanggalIso(_tanggal);
      data.updateDonasi(widget.existing!);
    } else {
      data.addDonasi(DonasiModel(
        id: data.nextId('DON-', data.donasiList.map((d) => d.id)),
        donatur: _donaturController.text.trim(),
        jenis: _jenis,
        nominal: isTunai ? nilai : 0,
        jumlahBarang: isTunai ? 0 : nilai,
        keterangan: _keteranganController.text.trim(),
        tanggal: tanggalIso(_tanggal),
        status: 'Menunggu',
        dicatatOleh: data.currentUser?.id ?? '',
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isTunai = _jenis == 'Tunai';
    return AlertDialog(
      title: Text(isEdit ? 'Edit Donasi' : 'Catat Donasi Baru'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  label: 'Nama Donatur',
                  controller: _donaturController,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                const Text('Jenis Donasi',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                        value: 'Tunai', label: Text('Tunai'), icon: Icon(Icons.payments_rounded)),
                    ButtonSegment(
                        value: 'Barang', label: Text('Barang'), icon: Icon(Icons.inventory_2_rounded)),
                  ],
                  selected: {_jenis},
                  onSelectionChanged: (s) => setState(() => _jenis = s.first),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: isTunai ? 'Nominal Donasi (Rp)' : 'Jumlah Barang (unit/paket)',
                  controller: _nilaiController,
                  keyboardType: TextInputType.number,
                  validator: (_) => _parseNilai() > 0 ? null : 'Isi angka lebih dari 0',
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: isTunai ? 'Metode / Referensi Transfer' : 'Deskripsi Barang',
                  controller: _keteranganController,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDate,
                  child: AbsorbPointer(
                    child: CustomTextField(
                      label: 'Tanggal Donasi',
                      controller: _tanggalController,
                      suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                  ),
                ),
                if (!isEdit) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Donasi baru berstatus "Menunggu" sampai diverifikasi. '
                      'Setelah diverifikasi atau ditolak, data dikunci dan tidak bisa diubah.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
        ElevatedButton(onPressed: _save, child: Text(isEdit ? 'Simpan Perubahan' : 'Catat Donasi')),
      ],
    );
  }
}