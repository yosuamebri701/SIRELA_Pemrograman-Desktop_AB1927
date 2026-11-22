import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../data/app_data.dart';
import '../../../models/relawan_model.dart';
import '../../../models/sesi_model.dart';
import 'relawan_form_screen.dart';
import 'sesi_form_screen.dart';

class RelawanListScreen extends StatefulWidget {
  const RelawanListScreen({super.key});

  @override
  State<RelawanListScreen> createState() => _RelawanListScreenState();
}

class _RelawanListScreenState extends State<RelawanListScreen> {
  static const int _perPage = 5;
  static const List<int> _flex = [22, 19, 19, 14, 10, 15, 22];

  int _tab = 0;
  int _page = 0;
  String _fAktif = 'Semua';
  String _fVerif = 'Semua';
  String _fMapel = 'Semua';
  String? _selectedId;
  final TextEditingController _searchC = TextEditingController();

  AppData get _data => AppData.instance;

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- data
  List<RelawanModel> get _filtered {
    final q = _searchC.text.trim().toLowerCase();
    return _data.relawanList.where((r) {
      if (q.isNotEmpty) {
        final hay = '${r.nama} ${r.mataPelajaran} ${r.noWhatsapp} ${r.domisili} ${r.akun}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      if (_fAktif != 'Semua' && r.statusAktif != _fAktif) return false;
      if (_fVerif != 'Semua' && r.statusVerifikasi != _fVerif) return false;
      if (_fMapel != 'Semua' && !r.mapelList.contains(_fMapel)) return false;
      return true;
    }).toList();
  }

  List<String> get _mapelOptions {
    final set = <String>{};
    for (final r in _data.relawanList) {
      set.addAll(r.mapelList);
    }
    final list = set.toList()..sort();
    return ['Semua', ...list];
  }

  RelawanModel? _resolveSelected() {
    final all = _data.relawanList;
    if (all.isEmpty) return null;
    final match = all.where((r) => r.id == _selectedId);
    if (match.isNotEmpty) return match.first;
    _selectedId = all.first.id;
    return all.first;
  }

  String _fmtJam(double j) =>
      j == j.roundToDouble() ? '${j.toInt()}' : j.toStringAsFixed(1);

  // ---------------------------------------------------------------- aksi
  void _openRelawanForm({RelawanModel? existing}) {
    showDialog(
      context: context,
      builder: (_) => RelawanFormScreen(existing: existing),
    ).then((_) => setState(() {}));
  }

  void _openSesiForm({String? relawanId, SesiModel? existing}) {
    showDialog(
      context: context,
      builder: (_) => SesiFormScreen(relawanId: relawanId, existing: existing),
    ).then((_) => setState(() {}));
  }

  void _confirmDeleteRelawan(RelawanModel r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Data Relawan'),
        content: Text('Yakin ingin menghapus "${r.nama}"? Semua jadwal sesi milik relawan ini ikut terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
            onPressed: () {
              _data.deleteRelawan(r.id);
              Navigator.of(context).pop();
              setState(() {});
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSesi(SesiModel s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Sesi'),
        content: Text('Hapus sesi ${s.hari} ${s.jamMulai}-${s.jamSelesai} (${_data.kelasNamaById(s.kelasId)})?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
            onPressed: () {
              _data.deleteSesi(s.id);
              Navigator.of(context).pop();
              setState(() {});
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showDetail(RelawanModel r) {
    final sesi = _data.sesiByRelawan(r.id);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(r.nama),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _kv('ID Relawan', r.id),
              _kv('NIK', r.nik),
              _kv('Jenis Kelamin', r.jenisKelamin),
              _kv('WhatsApp', r.noWhatsapp),
              _kv('Domisili', r.domisili.isEmpty ? '-' : r.domisili),
              _kv('Akun Login', r.akun.isEmpty ? 'Tanpa akun (offline only)' : r.akun),
              _kv('Bidang Mapel', r.mataPelajaran.isEmpty ? '-' : r.mataPelajaran),
              _kv('Verifikasi', _verifText(r.statusVerifikasi)),
              _kv('Status', r.statusAktif),
              _kv('Beban Mengajar',
                  '${sesi.length} sesi / minggu (${_fmtJam(_data.totalJamRelawan(r.id))} jam)'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _showVerifikasi(RelawanModel r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Verifikasi Berkas KTP'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.nama, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _kv('NIK', r.nik),
              _kv('Domisili', r.domisili.isEmpty ? '-' : r.domisili),
              _kv('WhatsApp', r.noWhatsapp),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.picture_as_pdf_rounded, color: AppColors.accentRed),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Berkas KTP relawan', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          Text('Diunggah saat registrasi (tampilan berkas masih simulasi)',
                              style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Jika disetujui, relawan berstatus Aktif dan bisa dijadwalkan mengajar. '
                'Jika ditolak, relawan tidak bisa dijadwalkan.',
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          OutlinedButton(
            onPressed: () => _putuskanVerifikasi(r, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accentRed,
              side: const BorderSide(color: AppColors.accentRed),
            ),
            child: const Text('Tolak'),
          ),
          ElevatedButton(
            onPressed: () => _putuskanVerifikasi(r, true),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
  }

  void _putuskanVerifikasi(RelawanModel r, bool setuju) {
    r.statusVerifikasi = setuju ? 'Terverifikasi' : 'Ditolak';
    r.statusAktif = setuju ? 'Aktif' : 'Nonaktif';
    _data.updateRelawan(r);
    _data.setUserVerified(r.id, setuju);
    Navigator.of(context).pop();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(setuju
            ? '${r.nama} terverifikasi dan kini bisa dijadwalkan mengajar.'
            : 'Verifikasi ${r.nama} ditolak.'),
      ),
    );
  }

  void _showBentrok() {
    final hasil = _data.cariBentrok();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Deteksi Bentrok Jadwal'),
        content: SizedBox(
          width: 460,
          child: hasil.isEmpty
              ? const Row(
                  children: [
                    Icon(Icons.verified_rounded, color: AppColors.accentGreen),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text('Tidak ada bentrok jadwal pengajar maupun ruang pada seluruh sesi.'),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${hasil.length} bentrok ditemukan:',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentRed)),
                    const SizedBox(height: 8),
                    ...hasil.map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('• $m', style: const TextStyle(fontSize: 12.5)),
                        )),
                  ],
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final selected = _resolveSelected();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildStats(),
        const SizedBox(height: 16),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTabs(),
              const SizedBox(height: 14),
              if (_tab == 0) _buildDataTab(),
              if (_tab == 1) _buildJadwalMingguan(),
              if (_tab == 2) _buildRiwayat(),
            ],
          ),
        ),
        if (_tab == 0) ...[
          const SizedBox(height: 16),
          _buildPreview(selected),
        ],
      ],
    );
  }

  Widget _buildHeader() {
    return _card(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.groups_rounded, color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text('Manajemen Relawan & Penjadwalan Mengajar',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Kelola data ${_data.relawanList.length} relawan terdaftar, status verifikasi berkas, '
                  'dan susun jadwal mengajar bebas bentrok.',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => _openRelawanForm(),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                label: const Text('Daftarkan Relawan Baru'),
              ),
              ElevatedButton.icon(
                onPressed: () => _openSesiForm(relawanId: _selectedId),
                icon: const Icon(Icons.event_available_rounded, size: 16),
                label: const Text('Buat Jadwal Sesi'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentOrange),
              ),
              OutlinedButton.icon(
                onPressed: _showBentrok,
                icon: const Icon(Icons.manage_search_rounded, size: 16),
                label: const Text('Deteksi Bentrok Jadwal'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final all = _data.relawanList;
    final total = all.length;
    final aktif = all.where((r) => r.bisaMengajar).length;
    final menunggu = all.where((r) => r.statusVerifikasi == 'Menunggu').length;
    final nonAktif = all.where((r) => r.statusAktif != 'Aktif').length;
    final rasio = total == 0 ? 0.0 : aktif / total * 100;

    final items = [
      ('TOTAL RELAWAN', '$total', 'Relawan Resmi', Icons.groups_rounded, AppColors.primary),
      ('AKTIF MENGAJAR', '$aktif', '${rasio.toStringAsFixed(1)}% Rasio', Icons.how_to_reg_rounded, AppColors.accentGreen),
      ('MENUNGGU VERIFIKASI', '$menunggu', 'Butuh Audit', Icons.pending_actions_rounded, AppColors.accentOrange),
      ('CUTI / NON-AKTIF', '$nonAktif', 'Tidak Bertugas', Icons.event_busy_rounded, AppColors.accentRed),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 760;
      final w = isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: items.map((it) {
          final (label, value, note, icon, color) = it;
          return SizedBox(
            width: w,
            child: Container(
              padding: const EdgeInsets.all(14),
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
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(note,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildTabs() {
    final labels = ['Data Relawan Pengajar', 'Jadwal Mingguan Terpadu', 'Riwayat Sesi & Jam Terbang'];
    final icons = [Icons.badge_outlined, Icons.calendar_view_week_rounded, Icons.history_rounded];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...List.generate(3, (i) {
          final active = _tab == i;
          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _tab = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: active ? AppColors.primaryLight : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icons[i], size: 16, color: active ? AppColors.primary : AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(labels[i],
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active ? AppColors.primary : AppColors.textSecondary)),
                  if (i == 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${_data.relawanList.length}',
                          style: const TextStyle(fontSize: 10.5, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 12),
            Icon(Icons.check_circle_outline, size: 14, color: AppColors.accentGreen),
            SizedBox(width: 5),
            Text('Tersimpan otomatis ke database',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- tab 0
  Widget _buildDataTab() {
    final list = _filtered;
    final totalPages = math.max(1, (list.length / _perPage).ceil());
    if (_page >= totalPages) _page = totalPages - 1;
    final start = _page * _perPage;
    final items = list.skip(start).take(_perPage).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilters(),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, c) {
          final w = math.max(c.maxWidth, 1040.0);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: w,
              child: Column(
                children: [
                  _headerRow(),
                  const Divider(height: 1, color: AppColors.border),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Tidak ada relawan yang cocok dengan pencarian/filter.',
                          style: TextStyle(color: AppColors.textMuted)),
                    )
                  else
                    ...items.map(_relawanRow),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 14),
        _buildPagination(list.length, totalPages, start, items.length),
      ],
    );
  }

  Widget _buildFilters() {
    final mapelOpts = _mapelOptions;
    final mapelValue = mapelOpts.contains(_fMapel) ? _fMapel : 'Semua';
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        Container(
          width: 240,
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _boxDeco(),
          child: TextField(
            controller: _searchC,
            onChanged: (_) => setState(() => _page = 0),
            style: const TextStyle(fontSize: 12.5),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
              prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textMuted),
              prefixIconConstraints: BoxConstraints(minWidth: 28),
              hintText: 'Cari nama, mapel, no. HP...',
            ),
          ),
        ),
        _filterDropdown('Status Keaktifan', _fAktif, const ['Semua', 'Aktif', 'Cuti', 'Nonaktif'],
            (v) => setState(() {
                  _fAktif = v;
                  _page = 0;
                })),
        _filterDropdown('Status Verifikasi', _fVerif, const ['Semua', 'Terverifikasi', 'Menunggu', 'Ditolak'],
            (v) => setState(() {
                  _fVerif = v;
                  _page = 0;
                })),
        _filterDropdown('Mata Pelajaran', mapelValue, mapelOpts,
            (v) => setState(() {
                  _fMapel = v;
                  _page = 0;
                })),
        OutlinedButton.icon(
          onPressed: () => _snack('Ekspor Excel/PDF belum diimplementasikan (simulasi).'),
          icon: const Icon(Icons.description_outlined, size: 16),
          label: const Text('Cetak Data (Excel / PDF)'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
        ),
      ],
    );
  }

  BoxDecoration _boxDeco() => BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      );

  Widget _filterDropdown(String label, String value, List<String> options, ValueChanged<String> onChanged) {
    return Container(
      width: 215,
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _boxDeco(),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
        selectedItemBuilder: (_) => options
            .map((o) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text('$label: $o', overflow: TextOverflow.ellipsis),
                ))
            .toList(),
        items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }

  Widget _headerRow() {
    const labels = [
      'PROFIL & NAMA',
      'BIDANG MAPEL & MINAT',
      'KONTAK & DOMISILI',
      'VERIFIKASI',
      'STATUS',
      'BEBAN MENGAJAR',
      'AKSI',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        children: List.generate(labels.length, (i) {
          return Expanded(
            flex: _flex[i],
            child: Text(labels[i],
                style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w700)),
          );
        }),
      ),
    );
  }

  Widget _relawanRow(RelawanModel r) {
    final selected = r.id == _selectedId;
    return InkWell(
      onTap: () => setState(() => _selectedId = r.id),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight.withValues(alpha: 0.6) : null,
          border: const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(flex: _flex[0], child: _profilCell(r)),
            Expanded(flex: _flex[1], child: _mapelCell(r)),
            Expanded(flex: _flex[2], child: _kontakCell(r)),
            Expanded(flex: _flex[3], child: Align(alignment: Alignment.centerLeft, child: _verifBadge(r))),
            Expanded(flex: _flex[4], child: Align(alignment: Alignment.centerLeft, child: _statusBadge(r))),
            Expanded(flex: _flex[5], child: _bebanCell(r)),
            Expanded(flex: _flex[6], child: _aksiCell(r)),
          ],
        ),
      ),
    );
  }

  Widget _profilCell(RelawanModel r) {
    return Row(
      children: [
        CircleAvatar(
          radius: 19,
          backgroundColor: AppColors.primaryLight,
          child: Text(r.inisial,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.nama, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              Text(
                r.akun.isEmpty ? 'Tanpa Akun (Offline Only)' : 'Akun: ${r.akun}',
                style: TextStyle(
                    fontSize: 10.5, color: r.akun.isEmpty ? AppColors.textMuted : AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const List<(Color, Color)> _chipColors = [
    (Color(0xFFFDE8F1), Color(0xFFD6336C)),
    (Color(0xFFE6F6EE), Color(0xFF1FA971)),
    (Color(0xFFEDEBFC), Color(0xFF4F3FE0)),
    (Color(0xFFFFF3DC), Color(0xFFC27C0E)),
  ];

  Widget _mapelCell(RelawanModel r) {
    final mapel = r.mapelList;
    if (mapel.isEmpty) {
      return const Text('-', style: TextStyle(color: AppColors.textMuted));
    }
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(mapel.length, (i) {
        final (bg, fg) = _chipColors[i % _chipColors.length];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
          child: Text(mapel[i], style: TextStyle(fontSize: 10.5, color: fg, fontWeight: FontWeight.w600)),
        );
      }),
    );
  }

  Widget _kontakCell(RelawanModel r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.noWhatsapp, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        Text(r.domisili.isEmpty ? '-' : r.domisili,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  String _verifText(String s) => s == 'Menunggu' ? 'Menunggu Berkas KTP' : s;

  Widget _pill(String text, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(text,
                style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _verifBadge(RelawanModel r) {
    switch (r.statusVerifikasi) {
      case 'Terverifikasi':
        return _pill('Terverifikasi', AppColors.accentGreen, icon: Icons.check_circle_outline);
      case 'Ditolak':
        return _pill('Ditolak', AppColors.accentRed, icon: Icons.cancel_outlined);
      default:
        return _pill('Menunggu Berkas KTP', AppColors.accentOrange, icon: Icons.hourglass_bottom_rounded);
    }
  }

  Widget _statusBadge(RelawanModel r) {
    switch (r.statusAktif) {
      case 'Aktif':
        return _pill('Aktif', AppColors.accentGreen);
      case 'Cuti':
        return _pill('Cuti', AppColors.accentRed);
      default:
        return _pill('Non-Aktif', AppColors.textMuted);
    }
  }

  Widget _bebanCell(RelawanModel r) {
    final sesi = _data.sesiByRelawan(r.id);
    if (sesi.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('0 Sesi / Minggu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          Text(
            r.bisaMengajar ? 'Belum ada jadwal' : 'Belum Ditugaskan',
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${sesi.length} Sesi / Minggu', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        Text('Total: ${_fmtJam(_data.totalJamRelawan(r.id))} Jam Sesi',
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
      ],
    );
  }

  Widget _aksiCell(RelawanModel r) {
    final smallOutlined = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final smallElevated = ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton(
          onPressed: () => _showDetail(r),
          style: smallOutlined,
          child: const Text('Detail', style: TextStyle(fontSize: 11.5)),
        ),
        if (r.terverifikasi)
          ElevatedButton(
            onPressed: r.bisaMengajar ? () => _openSesiForm(relawanId: r.id) : null,
            style: smallElevated,
            child: const Text('Atur Jadwal', style: TextStyle(fontSize: 11.5)),
          )
        else
          ElevatedButton(
            onPressed: () => _showVerifikasi(r),
            style: smallElevated.copyWith(
              backgroundColor: WidgetStateProperty.all(AppColors.accentOrange),
            ),
            child: Text(r.statusVerifikasi == 'Ditolak' ? 'Tinjau Ulang' : 'Verifikasi KTP',
                style: const TextStyle(fontSize: 11.5)),
          ),
        PopupMenuButton<String>(
          tooltip: 'Aksi lain',
          icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textSecondary),
          onSelected: (v) {
            if (v == 'edit') _openRelawanForm(existing: r);
            if (v == 'hapus') _confirmDeleteRelawan(r);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit Data')),
            PopupMenuItem(value: 'hapus', child: Text('Hapus')),
          ],
        ),
      ],
    );
  }

  Widget _buildPagination(int total, int totalPages, int start, int shown) {
    final from = total == 0 ? 0 : start + 1;
    final to = start + shown;
    final first = math.max(0, _page - 2);
    final last = math.min(totalPages - 1, _page + 2);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      children: [
        Text('Menampilkan $from - $to dari $total Relawan',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pageBtn(icon: Icons.chevron_left, enabled: _page > 0, onTap: () => setState(() => _page--)),
            for (var i = first; i <= last; i++)
              _pageBtn(label: '${i + 1}', active: i == _page, onTap: () => setState(() => _page = i)),
            _pageBtn(
                icon: Icons.chevron_right,
                enabled: _page < totalPages - 1,
                onTap: () => setState(() => _page++)),
          ],
        ),
      ],
    );
  }

  Widget _pageBtn({String? label, IconData? icon, bool active = false, bool enabled = true, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: icon != null
              ? Icon(icon, size: 18, color: enabled ? AppColors.textPrimary : AppColors.textMuted)
              : Text(label ?? '',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: active ? Colors.white : AppColors.textPrimary)),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- pratinjau
  static const Map<String, Color> _hariColor = {
    'Senin': Color(0xFF4F3FE0),
    'Selasa': Color(0xFF0EA5A5),
    'Rabu': Color(0xFFC27C0E),
    'Kamis': Color(0xFF2F80ED),
    'Jumat': Color(0xFF8E44AD),
    'Sabtu': Color(0xFFD6336C),
  };

  Widget _hariBadge(String hari) {
    final c = _hariColor[hari] ?? AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
      child: Text(hari.toUpperCase(),
          style: TextStyle(fontSize: 10, color: c, fontWeight: FontWeight.w800)),
    );
  }

  Widget _buildPreview(RelawanModel? r) {
    if (r == null) {
      return _card(child: const Text('Belum ada relawan.', style: TextStyle(color: AppColors.textMuted)));
    }
    final sesi = _data.sesiByRelawan(r.id);
    final bentrok = _data.bentrokRelawan(r.id);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(Icons.event_note_rounded, color: AppColors.primary),
              const Text('Pratinjau Jadwal Mengajar Relawan Terpilih:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              _pill(r.nama, AppColors.primary),
              if (r.bisaMengajar)
                bentrok.isEmpty
                    ? _pill('Tidak ada bentrok dengan relawan lain di ruang yang sama',
                        AppColors.accentGreen, icon: Icons.check_circle_outline)
                    : _pill('${bentrok.length} bentrok jadwal terdeteksi', AppColors.accentRed,
                        icon: Icons.warning_amber_rounded),
            ],
          ),
          const SizedBox(height: 14),
          if (!r.terverifikasi)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_clock_rounded, color: AppColors.accentOrange, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      r.statusVerifikasi == 'Ditolak'
                          ? 'Verifikasi relawan ini ditolak, sehingga belum bisa dijadwalkan mengajar.'
                          : 'Relawan ini masih menunggu verifikasi berkas KTP. Jadwal mengajar baru bisa disusun setelah diverifikasi.',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => _showVerifikasi(r),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentOrange),
                    child: const Text('Verifikasi KTP'),
                  ),
                ],
              ),
            )
          else if (sesi.isEmpty)
            Row(
              children: [
                Expanded(
                  child: Text(
                    r.bisaMengajar
                        ? 'Relawan ini belum punya jadwal mengajar.'
                        : 'Relawan sedang ${r.statusAktif.toLowerCase()}, tidak ada jadwal.',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
                if (r.bisaMengajar)
                  ElevatedButton.icon(
                    onPressed: () => _openSesiForm(relawanId: r.id),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Atur Jadwal'),
                  ),
              ],
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: sesi.map(_sesiCard).toList(),
            ),
        ],
      ),
    );
  }

  Widget _sesiCard(SesiModel s) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _hariBadge(s.hari),
              const Spacer(),
              const Icon(Icons.schedule_rounded, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text('${s.jamMulai} - ${s.jamSelesai} WIB',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(_data.kelasNamaById(s.kelasId),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(s.ruang, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.circle, size: 8, color: AppColors.accentGreen),
              const SizedBox(width: 6),
              const Text('Terjadwal Rutin',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
              const Spacer(),
              InkWell(
                onTap: () => _openSesiForm(existing: s),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text('Edit Sesi',
                      style: TextStyle(fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.w700)),
                ),
              ),
              InkWell(
                onTap: () => _confirmDeleteSesi(s),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.delete_outline, size: 16, color: AppColors.accentRed),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- tab 1
  Widget _buildJadwalMingguan() {
    final bentrokIds = _data.idSesiBentrok();
    return LayoutBuilder(builder: (context, c) {
      final colW = math.max(170.0, (c.maxWidth - 5 * 10) / 6);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: kHariKerja.map((h) {
            final items = _data.sesiList.where((s) => s.hari == h).toList()
              ..sort((a, b) => a.menitMulai.compareTo(b.menitMulai));
            return Container(
              width: colW,
              margin: const EdgeInsets.only(right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _hariBadge(h),
                      const SizedBox(width: 6),
                      Text('${items.length} sesi',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (items.isEmpty)
                    const Text('Kosong', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  ...items.map((s) {
                    final bentrok = bentrokIds.contains(s.id);
                    return InkWell(
                      onTap: () => _openSesiForm(existing: s),
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: bentrok ? AppColors.accentRed.withValues(alpha: 0.06) : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: bentrok ? AppColors.accentRed : AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${s.jamMulai} - ${s.jamSelesai}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const SizedBox(height: 2),
                            Text(_data.kelasNamaById(s.kelasId),
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                            Text(_data.relawanNamaById(s.relawanId),
                                style: const TextStyle(fontSize: 11, color: AppColors.primary)),
                            Text(s.ruang, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                            if (bentrok)
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text('Bentrok jadwal',
                                    style: TextStyle(fontSize: 10.5, color: AppColors.accentRed, fontWeight: FontWeight.bold)),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  // ---------------------------------------------------------------- tab 2
  Widget _buildRiwayat() {
    final list = _data.relawanList;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'Rekap di bawah dihitung dari jadwal sesi mingguan. Riwayat kehadiran per tanggal '
            'baru tersedia setelah modul Presensi Kelas dibuat.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 12),
        ...list.map((r) {
          final sesi = _data.sesiByRelawan(r.id);
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(flex: 4, child: _profilCell(r)),
                Expanded(
                  flex: 2,
                  child: Text('${sesi.length} sesi / minggu', style: const TextStyle(fontSize: 12)),
                ),
                Expanded(
                  flex: 2,
                  child: Text('${_fmtJam(_data.totalJamRelawan(r.id))} jam / minggu',
                      style: const TextStyle(fontSize: 12)),
                ),
                Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: _statusBadge(r))),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ---------------------------------------------------------------- util
  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(k, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
