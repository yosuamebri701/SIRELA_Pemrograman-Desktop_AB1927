import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/top_bar.dart';
import '../../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 4, vsync: this);

  late TextEditingController _namaController;
  late TextEditingController _alamatController;
  late TextEditingController _waController;
  late TextEditingController _emailController;

  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = AppData.instance.currentUser;
    _namaController = TextEditingController(text: user?.namaLengkap ?? '');
    _alamatController = TextEditingController(text: user?.alamat ?? '');
    _waController = TextEditingController(text: user?.noWhatsapp ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final user = AppData.instance.currentUser;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Profil Pengguna & Keamanan Akun',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text(
          'Kelola informasi biodata relawan, preferensi penugasan mengajar, dan sesi masuk perangkat desktop ini.',
          style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: [
            _badge('AKUN TERVERIFIKASI (KTP VALID)', AppColors.accentGreen, Icons.verified_rounded),
            // _badge('SESI AKTIF OFFLINE (LOKAL)', AppColors.primary, Icons.wifi_off_rounded),
          ],
        ),
        const SizedBox(height: 16),
        _buildProfileHeaderCard(user),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: 'Informasi Pribadi & Kontak'),
              // Tab(text: 'Hak Akses & Penugasan'),
              Tab(text: 'Kredensial & Keamanan Sandi'),
              Tab(text: 'Riwayat Sesi & Log Aktivitas'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 720,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildInfoTab(),
              // _buildAccessTab(),
              _buildSecurityTab(),
              _buildLogTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _badge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildProfileHeaderCard(UserModel? user) {
    return _card(
      child: LayoutBuilder(builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        final identityBlock = Row(
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.person, size: 32, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.namaLengkap ?? '-',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(user?.role.fullLabel ?? '-',
                      style: const TextStyle(fontSize: 10.5, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                Text('NIK: ${user?.nik ?? '-'}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                Text('ID: ${user?.id ?? '-'}  •  Bergabung: ${user?.tanggalBergabung ?? '-'}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              ],
            ),
          ],
        );

        final stats = Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _statBox('Jam Ajar', '84 Jam'),
            _statBox('Rombel Binaan', '12 Kelas'),
            _statBox('Presensi', '98%'),
            _statBox('Status SMT', 'Aktif Penuh'),
          ],
        );

        if (isWide) {
          return Row(
            children: [
              Expanded(flex: 2, child: identityBlock),
              Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: stats)),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [identityBlock, const SizedBox(height: 14), stats],
        );
      }),
    );
  }

  Widget _statBox(String label, String value) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      child: LayoutBuilder(builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        final identityCard = _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(Icons.badge_outlined, 'Identitas Diri & Dokumen',
                  'Data primer relawan yang tersimpan dalam tabel lokal SQLite.'),
              const SizedBox(height: 14),
              CustomTextField(label: 'Nama Lengkap & Gelar', controller: _namaController),
              const SizedBox(height: 12),
              CustomTextField(label: 'Alamat Domisili', controller: _alamatController),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded, color: AppColors.accentRed),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ktp_scan.pdf', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          Text('Ukuran: 1.4 MB • Enkripsi SHA-256', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Disetujui', style: TextStyle(fontSize: 10, color: AppColors.accentGreen)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(onPressed: () => setState(() {}), child: const Text('Reset Formulir')),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Perubahan biodata disimpan (simulasi).')),
                      );
                    },
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Simpan Perubahan'),
                  ),
                ],
              ),
            ],
          ),
        );

        final contactCard = _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(Icons.contact_phone_outlined, 'Kontak Koordinasi & Notifikasi',
                  'Saluran penghubung jadwal bimbel darurat dan koordinasi presensi.'),
              const SizedBox(height: 14),
              CustomTextField(label: 'Nomor WhatsApp Aktif', controller: _waController),
              const SizedBox(height: 12),
              CustomTextField(label: 'Email Pemulihan Kredensial', controller: _emailController),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(radius: 14, child: Icon(Icons.person, size: 14)),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Bpk. Rahmat Fauzi (Kontak Darurat)', style: TextStyle(fontSize: 12)),
                    ),
                    TextButton(onPressed: () {}, child: const Text('Ubah')),
                  ],
                ),
              ),
            ],
          ),
        );

        if (isWide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: identityCard),
                const SizedBox(width: 16),
                Expanded(child: contactCard),
              ],
            ),
          );
        }
        return Column(children: [identityCard, const SizedBox(height: 16), contactCard]);
      }),
    );
  }

  // Widget _buildAccessTab() {
  //   final permissions = [
  //     'Akses Penuh Modul Relawan & Penjadwalan',
  //     'Input, Koreksi, & Validasi Presensi Kelas',
  //     'Kelola Master Siswa & Pembagian Rombel',
  //     'Ekspor Laporan PDF/Excel & Cadangan SQLite',
  //   ];
  //   return SingleChildScrollView(
  //     child: _card(
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           _sectionTitle(Icons.admin_panel_settings_outlined, 'Hak Akses & Wewenang',
  //               'Tingkatan otorisasi sistem offline SIRELA untuk peran Anda saat ini.'),
  //           const SizedBox(height: 14),
  //           Container(
  //             padding: const EdgeInsets.all(12),
  //             decoration: BoxDecoration(
  //               color: AppColors.background,
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //             child: Row(
  //               children: [
  //                 const Expanded(
  //                   child: Text('Peran Akses Utama', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
  //                 ),
  //                 Container(
  //                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  //                   decoration: BoxDecoration(
  //                     color: AppColors.accentGreen.withValues(alpha: 0.12),
  //                     borderRadius: BorderRadius.circular(20),
  //                   ),
  //                   child: const Text('Level 2 (Penuh)',
  //                       style: TextStyle(fontSize: 11, color: AppColors.accentGreen, fontWeight: FontWeight.w600)),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           const SizedBox(height: 14),
  //           const Text('IZIN SISTEM YANG DIBERIKAN:',
  //               style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
  //           const SizedBox(height: 8),
  //           ...permissions.map((p) => Padding(
  //                 padding: const EdgeInsets.only(bottom: 10),
  //                 child: Row(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     const Icon(Icons.check_circle, size: 16, color: AppColors.accentGreen),
  //                     const SizedBox(width: 8),
  //                     Expanded(child: Text(p, style: const TextStyle(fontSize: 12.5))),
  //                   ],
  //                 ),
  //               )),
  //           const SizedBox(height: 10),
  //           Container(
  //             padding: const EdgeInsets.all(12),
  //             decoration: BoxDecoration(
  //               color: AppColors.accentOrange.withValues(alpha: 0.08),
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //             child: const Row(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Icon(Icons.info_outline_rounded, size: 16, color: AppColors.accentOrange),
  //                 SizedBox(width: 8),
  //                 Expanded(
  //                   child: Text(
  //                     'Batasan Otoritas: Memerlukan validasi dan konfirmasi PIN Bendahara untuk menyetujui mutasi pengeluaran dana > Rp 500.000.',
  //                     style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSecurityTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.password_rounded, 'Ubah Kata Sandi',
                    'Silahkan lengkapi form di bawah ini untuk mengubah kata sandi.'),
                const SizedBox(height: 14),
                CustomTextField(label: 'Kata Sandi Lama', controller: _oldPassController, obscureText: true),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                          label: 'Kata Sandi Baru', controller: _newPassController, obscureText: true, hint: 'Min. 8 karakter'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                          label: 'Ulangi Sandi', controller: _confirmPassController, obscureText: true),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final error = AppData.instance.changePassword(
                        lama: _oldPassController.text,
                        baru: _newPassController.text,
                        ulangi: _confirmPassController.text,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error ?? 'Kata sandi berhasil diperbarui.')),
                      );
                      if (error == null) {
                        _oldPassController.clear();
                        _newPassController.clear();
                        _confirmPassController.clear();
                      }
                    },
                    icon: const Icon(Icons.lock_reset_rounded, size: 18),
                    label: const Text('Perbarui Kata Sandi'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.logout_rounded, 'Keluar Akun & Sesi Desktop',
                    'Kontrol keamanan perangkat luring bersama.'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Sesi aktif terhubung di: Komputer Ruang Pengurus (Desktop Posko)',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
                    onPressed: () => performLogout(context),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Keluar dari Akun (Log Out)'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogTab() {
    final logs = [
      ('Hari ini, 08:15 WIB', 'Login berhasil dari Komputer Ruang Pengurus'),
      ('Kemarin, 16:40 WIB', 'Perubahan data presensi kelas Matematika Dasar A'),
      ('2 hari lalu, 09:02 WIB', 'Login berhasil dari Komputer Ruang Pengurus'),
      ('3 hari lalu, 14:21 WIB', 'Ekspor laporan donasi bulanan (PDF)'),
    ];
    return SingleChildScrollView(
      child: _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(Icons.history_rounded, 'Riwayat Sesi & Log Aktivitas',
                'Catatan aktivitas akun pada aplikasi desktop ini.'),
            const SizedBox(height: 14),
            ...logs.map((l) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 3),
                        child: Icon(Icons.circle, size: 8, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.$2, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                            Text(l.$1, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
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
