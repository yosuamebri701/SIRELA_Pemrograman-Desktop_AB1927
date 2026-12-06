import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_text_field.dart';
import '../../models/relawan_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _currentStep = 0;
  UserRole _selectedRole = UserRole.relawan;

  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _tglLahirController = TextEditingController();
  final _alamatController = TextEditingController();
  String _jenisKelamin = 'Laki-laki';
  final Set<String> _peminatan = {};

  final _whatsappController = TextEditingController();
  final _emailController = TextEditingController();
  bool _fileUploaded = false;

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _pakta = false;
  String? _errorText;

  final List<String> _stepLabels = const [
    'Identitas & Peran Akses',
    'Kontak & Berkas KTP/ID',
    'Kredensial & Keamanan',
  ];

  final List<String> _mapelOptions = const [
    'Matematika SD',
    'Calistung Usia Dini',
    'Bahasa Inggris Dasar',
    'IPA Tematik SD',
    'Matematika SMP',
    'Pendidikan Karakter & Agama',
    'Kesenian & Motorik',
    'Bimbingan Membaca Qur\'an',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _tglLahirController.dispose();
    _alamatController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _goNext() {
    setState(() => _errorText = null);
    if (_currentStep == 0) {
      if (_namaController.text.trim().isEmpty ||
          _nikController.text.trim().isEmpty) {
        setState(() => _errorText = 'Nama lengkap dan NIK wajib diisi.');
        return;
      }

    if (AppData.instance.nikTerpakai(_nikController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIK sudah terdaftar.')),
      );
      return;
    }

    }
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _submitRegister();
    }
  }

  void _goBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _submitRegister() {
    if (_usernameController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _errorText = 'Username dan kata sandi wajib diisi.');
      return;
    }
    if (AppData.instance.usernameTerpakai(_usernameController.text.trim())) {
      setState(() => _errorText = 'Username sudah dipakai.');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _errorText = 'Konfirmasi kata sandi tidak sesuai.');
      return;
    }
    if (!_pakta) {
      setState(() => _errorText = 'Pakta komitmen wajib disetujui.');
      return;
    }

    final newId = AppData.instance.generateUserId(_selectedRole);

    AppData.instance.registerAccount(
      UserModel(
        id: newId,
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        namaLengkap: _namaController.text.trim(),
        role: _selectedRole,
        nik: _nikController.text.trim(),
        jenisKelamin: _jenisKelamin,
        tanggalLahir: _tglLahirController.text.trim(),
        alamat: _alamatController.text.trim(),
        noWhatsapp: _whatsappController.text.trim(),
        email: _emailController.text.trim(),
        tanggalBergabung: 'Baru saja',
        terverifikasi: false,
      ),
    );

    // Pendaftar dengan peran Pengajar otomatis masuk ke daftar relawan
    // dengan status "Menunggu Berkas KTP" sampai Koordinator memverifikasi.
    if (_selectedRole == UserRole.relawan) {
      AppData.instance.addRelawan(
        RelawanModel(
          id: newId,
          nama: _namaController.text.trim(),
          nik: _nikController.text.trim(),
          jenisKelamin: _jenisKelamin,
          noWhatsapp: _whatsappController.text.trim(),
          mataPelajaran: _peminatan.join(', '),
          domisili: _alamatController.text.trim(),
          akun: _usernameController.text.trim(),
          statusAktif: 'Nonaktif',
          statusVerifikasi: 'Menunggu',
        ),
      );
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pendaftaran Berhasil'),
        content: const Text(
            'Akun Anda telah dibuat dan berstatus "Menunggu Verifikasi KTP". '
            'Anda sudah bisa login untuk melengkapi profil.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Kembali ke Login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: 16),
                  _buildStepIndicator(),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildStepContent()),
                      const SizedBox(width: 16),
                      Expanded(flex: 3, child: _buildInfoCard()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return _card(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.badge_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pendaftaran Pengurus & Relawan Baru',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                SizedBox(height: 2),
                Text(
                  'Lengkapi data terstruktur untuk membuat akun akses lokal sistem bimbingan belajar gratis SIRELA.',
                  style:
                      TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: List.generate(_stepLabels.length, (i) {
        final active = i == _currentStep;
        final done = i < _currentStep;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: active ? AppColors.primaryLight : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor:
                      active || done ? AppColors.primary : AppColors.border,
                  child: done
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : Text('${i + 1}',
                          style: TextStyle(
                              fontSize: 12,
                              color: active
                                  ? Colors.white
                                  : AppColors.textSecondary)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('LANGKAH ${i + 1}${active ? ' • AKTIF' : ''}',
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted)),
                      Text(_stepLabels[i],
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return Column(children: [
          _buildRoleSection(),
          const SizedBox(height: 16),
          _buildIdentitySection()
        ]);
      case 1:
        return _buildContactSection();
      default:
        return _buildCredentialSection();
    }
  }

  Widget _buildRoleSection() {
    final roles = [
      (
        UserRole.relawan,
        Icons.school_rounded,
        'Relawan Pengajar',
        'Hak akses presensi kelas, pencatatan capaian siswa, jadwal mengajar pribadi & modul ajar.',
        'Akses Lapangan'
      ),
      (
        UserRole.koordinator,
        Icons.groups_rounded,
        'Koordinator Bimbel',
        'Kelola master relawan, jadwal rombel, deteksi bentrok mengajar & validasi KTP relawan baru.',
        'Akses Manajerial'
      ),
      (
        UserRole.bendahara,
        Icons.badge_rounded,
        'Bendahara Program',
        'Pencatatan kas donasi tunai, log bantuan sembako/buku, laporan audit berkala & transparansi.',
        'Akses Kas & Donasi'
      ),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.assignment_ind_outlined,
                  size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text('1. Pilihan Peran & Hak Akses',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
              'Pilih satu penugasan operasional utama pada program bimbel komunitas.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth > 560;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: roles.map((r) {
                final selected = _selectedRole == r.$1;
                return SizedBox(
                  width: isWide
                      ? (constraints.maxWidth - 24) / 3
                      : constraints.maxWidth,
                  child: InkWell(
                    onTap: () => setState(() => _selectedRole = r.$1),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryLight
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color:
                                selected ? AppColors.primary : AppColors.border,
                            width: selected ? 1.5 : 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(r.$2, color: AppColors.primary),
                          const SizedBox(height: 8),
                          Text(r.$3,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(r.$4,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  height: 1.3)),
                          const SizedBox(height: 8),
                          Text('• ${r.$5}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildIdentitySection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.badge_outlined, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                  _selectedRole == UserRole.relawan
                      ? '2. Identitas Diri & Peminatan Mengajar'
                      : '2. Identitas Diri',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: CustomTextField(
                      label: 'Nama Lengkap *',
                      controller: _namaController,
                      hint: 'Contoh: Rahmadaniar Fauzi, S.Pd.')),
              const SizedBox(width: 12),
              Expanded(
                  child: CustomTextField(
                      label: 'NIK / No. KTP Relawan *',
                      controller: _nikController,
                      hint: '3201xxxxxxxxxxxx',
                      keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Jenis Kelamin *',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _genderChip('Laki-laki', Icons.male_rounded),
                        const SizedBox(width: 8),
                        _genderChip('Perempuan', Icons.female_rounded),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  label: 'Tanggal Lahir *',
                  controller: _tglLahirController,
                  hint: '01/01/2000',
                  prefixIcon:
                      const Icon(Icons.calendar_today_outlined, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CustomTextField(
              label: 'Alamat Domisili / Kecamatan Saat Ini *',
              controller: _alamatController,
              hint:
                  'Contoh: Jl. Sukamaju No. 14, RT 03/RW 05, Kec. Babakan Ciparay, Bandung'),
          // Peminatan mapel hanya relevan untuk Relawan Pengajar.
          if (_selectedRole == UserRole.relawan) ...[
            const SizedBox(height: 14),
            const Text(
                'Peminatan Mata Pelajaran Bimbel (Bisa pilih lebih dari satu)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _mapelOptions.map((m) {
                final selected = _peminatan.contains(m);
                return FilterChip(
                  label: Text(m, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  onSelected: (v) => setState(
                      () => v ? _peminatan.add(m) : _peminatan.remove(m)),
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primary,
                  backgroundColor: AppColors.background,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _genderChip(String label, IconData icon) {
    final selected = _jenisKelamin == label;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _jenisKelamin = label),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color:
                      selected ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 12.5,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.contact_mail_outlined,
                  size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text('3. Kontak WhatsApp & Berkas Identitas',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
              'Diperlukan untuk koordinasi rombongan belajar dan arsip pengurus offline.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: CustomTextField(
                      label: 'Nomor WhatsApp Aktif *',
                      controller: _whatsappController,
                      hint: 'Contoh: 081234567890',
                      keyboardType: TextInputType.phone)),
              const SizedBox(width: 12),
              Expanded(
                  child: CustomTextField(
                      label: 'Email Pemulihan Akun (Opsional)',
                      controller: _emailController,
                      hint: 'nama@email.com')),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Unggah Berkas Scan / Foto KTP / Kartu Mahasiswa *',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => setState(() => _fileUploaded = true),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: _fileUploaded
                        ? AppColors.accentGreen
                        : AppColors.border,
                    style: BorderStyle.solid),
              ),
              child: Column(
                children: [
                  Icon(
                      _fileUploaded
                          ? Icons.check_circle_rounded
                          : Icons.upload_file_rounded,
                      color: _fileUploaded
                          ? AppColors.accentGreen
                          : AppColors.primary,
                      size: 28),
                  const SizedBox(height: 8),
                  Text(
                      _fileUploaded
                          ? 'Berkas berhasil dipilih (simulasi)'
                          : 'Klik untuk pilih berkas KTP dari komputer lokal',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text(
                      'Berkas disimpan secara lokal, tidak dikirim ke internet.',
                      style:
                          TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCredentialSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lock_outline_rounded,
                  size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text('4. Kredensial Masuk SIRELA Desktop',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
              'Gunakan username dan kata sandi ini untuk login pada komputer cabang bimbel.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          CustomTextField(
              label: 'Username Pengguna *',
              controller: _usernameController,
              hint: 'relawan.fauzi',
              prefixIcon: const Icon(Icons.alternate_email, size: 18)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Kata Sandi Baru *',
                  controller: _passwordController,
                  obscureText: true,
                  hint: 'Minimal 8 karakter',
                  prefixIcon: const Icon(Icons.key_outlined, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  label: 'Konfirmasi Kata Sandi *',
                  controller: _confirmPasswordController,
                  obscureText: true,
                  hint: 'Ulangi kata sandi',
                  prefixIcon: const Icon(Icons.key_outlined, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                  value: _pakta,
                  onChanged: (v) => setState(() => _pakta = v ?? false)),
              const Expanded(
                child: Text(
                  'Pakta Komitmen Pengabdian dan Perlindungan Anak Dhuafa — saya menyatakan data yang '
                  'saya masukkan benar, dan bersedia menjaga etika mengajar ramah anak sesuai ketentuan SIRELA.',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4),
                ),
              ),
            ],
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 8),
            Text(_errorText!,
                style:
                    const TextStyle(color: AppColors.accentRed, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.verified_user_outlined,
                  size: 18, color: AppColors.accentOrange),
              SizedBox(width: 8),
              Expanded(
                child: Text('Alur Verifikasi Akun',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Sesuai SOP perlindungan anak, data relawan yang didaftarkan akan berstatus:',
            style: TextStyle(
                fontSize: 12, color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.accentOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('STATUS AWAL: Menunggu Verifikasi KTP',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentOrange)),
          ),
          const SizedBox(height: 14),
          _infoPoint(
              'Akun dapat langsung login ke SIRELA untuk melengkapi profil & modul ajar.'),
          _infoPoint(
              'Koordinator Wilayah memeriksa keabsahan KTP relawan dalam waktu maksimal 1x24 jam kerja.'),
          _infoPoint(
              'Setelah disetujui, jadwal mengajar di kelas bimbingan gratis dapat dialokasikan.'),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _goBack,
                child: Text(_currentStep == 0 ? 'Kembali ke Login' : 'Kembali'),
              ),
              ElevatedButton(
                onPressed: _goNext,
                child: Text(_currentStep < 2 ? 'Lanjut' : 'Daftarkan Akun'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.check_circle,
                size: 14, color: AppColors.accentGreen),
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                      height: 1.4))),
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
