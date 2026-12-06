import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../data/app_data.dart';
import '../../../models/sesi_model.dart';
import '../../../widgets/custom_text_field.dart';

/// Dialog untuk membuat / mengedit sesi jadwal mengajar.
/// Hanya relawan yang SUDAH terverifikasi dan berstatus Aktif yang bisa dipilih.
class SesiFormScreen extends StatefulWidget {
  final SesiModel? existing;
  final String? relawanId;
  const SesiFormScreen({super.key, this.existing, this.relawanId});

  @override
  State<SesiFormScreen> createState() => _SesiFormScreenState();
}

class _SesiFormScreenState extends State<SesiFormScreen> {
  late TextEditingController _ruangC;
  String? _relawanId;
  String? _kelasId;
  String _hari = kHariKerja.first;
  String _mulai = '15:30';
  String _selesai = '17:00';
  String? _error;

  static final List<String> _slotJam = [
    for (var h = 6; h <= 21; h++)
      for (final m in ['00', '30']) '${h.toString().padLeft(2, '0')}:$m',
  ];

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _ruangC = TextEditingController(text: e?.ruang ?? '');
    _relawanId = e?.relawanId ?? widget.relawanId;
    _kelasId = e?.kelasId;
    if (e != null) {
      _hari = e.hari;
      _mulai = e.jamMulai;
      _selesai = e.jamSelesai;
    }
  }

  @override
  void dispose() {
    _ruangC.dispose();
    super.dispose();
  }

  void _fail(String msg) => setState(() => _error = msg);

  void _save() {
    final data = AppData.instance;
    if (_relawanId == null) {
      _fail('Pilih relawan pengajar terlebih dahulu.');
      return;
    }
    if (_kelasId == null) {
      _fail('Pilih kelas yang akan diajar.');
      return;
    }
    if (_ruangC.text.trim().isEmpty) {
      _fail('Ruang wajib diisi.');
      return;
    }

    final baru = SesiModel(
      id: widget.existing?.id ??
          AppData.instance.nextId('SES-', AppData.instance.sesiList.map((s) => s.id), pad: 2),
      relawanId: _relawanId!,
      kelasId: _kelasId!,
      hari: _hari,
      jamMulai: _mulai,
      jamSelesai: _selesai,
      ruang: _ruangC.text.trim(),
    );

    if (baru.menitSelesai <= baru.menitMulai) {
      _fail('Jam selesai harus lebih besar dari jam mulai.');
      return;
    }

    final bentrok = data.bentrokUntuk(baru, kecualiId: widget.existing?.id);
    if (bentrok.isNotEmpty) {
      _fail('Jadwal bentrok:\n${bentrok.join('\n')}');
      return;
    }

    if (isEdit) {
      data.updateSesi(baru);
    } else {
      data.addSesi(baru);
    }
    Navigator.of(context).pop();
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    final kandidat = data.relawanList
        .where((r) => r.bisaMengajar || r.id == _relawanId)
        .toList();
    final kelasList = data.kelasList;
    final slots = {..._slotJam, _mulai, _selesai}.toList()..sort();

    return AlertDialog(
      title: Text(isEdit ? 'Edit Sesi Mengajar' : 'Buat Jadwal Sesi'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Relawan Pengajar'),
              if (kandidat.isEmpty)
                const Text(
                  'Belum ada relawan yang terverifikasi dan aktif. Verifikasi KTP relawan terlebih dahulu.',
                  style: TextStyle(fontSize: 12, color: AppColors.accentRed),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: kandidat.any((r) => r.id == _relawanId) ? _relawanId : null,
                  isExpanded: true,
                  hint: const Text('Pilih relawan (terverifikasi & aktif)'),
                  items: kandidat
                      .map((r) => DropdownMenuItem(value: r.id, child: Text(r.nama)))
                      .toList(),
                  onChanged: (v) => setState(() => _relawanId = v),
                ),
              const SizedBox(height: 14),
              _label('Kelas'),
              if (kelasList.isEmpty)
                const Text(
                  'Belum ada data kelas. Tambahkan dulu di menu Data Siswa & Kelas.',
                  style: TextStyle(fontSize: 12, color: AppColors.accentRed),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: kelasList.any((k) => k.id == _kelasId) ? _kelasId : null,
                  isExpanded: true,
                  hint: const Text('Pilih kelas'),
                  items: kelasList
                      .map((k) => DropdownMenuItem(value: k.id, child: Text(k.namaKelas)))
                      .toList(),
                  onChanged: (v) => setState(() => _kelasId = v),
                ),
              const SizedBox(height: 14),
              _label('Hari'),
              DropdownButtonFormField<String>(
                initialValue: _hari,
                items: kHariKerja
                    .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                    .toList(),
                onChanged: (v) => setState(() => _hari = v!),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Jam Mulai'),
                        DropdownButtonFormField<String>(
                          initialValue: _mulai,
                          items: slots
                              .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                              .toList(),
                          onChanged: (v) => setState(() => _mulai = v!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Jam Selesai'),
                        DropdownButtonFormField<String>(
                          initialValue: _selesai,
                          items: slots
                              .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                              .toList(),
                          onChanged: (v) => setState(() => _selesai = v!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Ruang',
                controller: _ruangC,
                hint: 'Contoh: Ruang Melati',
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_error!,
                      style: const TextStyle(fontSize: 12, color: AppColors.accentRed)),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        ElevatedButton(onPressed: _save, child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Sesi')),
      ],
    );
  }
}
