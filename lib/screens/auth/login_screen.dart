import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../widgets/custom_text_field.dart';
import '../dashboard/dashboard_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _rememberSession = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _quickFill(String username, String password) {
    _usernameController.text = username;
    _passwordController.text = password;
  }

  void _submitLogin() {
    final success = AppData.instance
        .login(_usernameController.text.trim(), _passwordController.text);
    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardShell()),
      );
    } else {
      setState(() {
        _errorMessage = 'Username atau kata sandi tidak sesuai.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 980),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 4, child: _buildLeftPanel()),
                      Expanded(flex: 6, child: _buildRightPanel()),
                    ],
                  ),
                ),
                _buildFooterBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeftPanel() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.menu_book_rounded,
                    color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SIRELA',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  Text('Sistem Manajemen Relawan & Donasi',
                      style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.accentOrange,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Bimbel Gratis Komunitas',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 14),
          const Text(
            'Membangun Harapan Pendidikan Anak Bangsa Melalui Pengabdian Bersama.',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                height: 1.3,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Perangkat lunak luring terpadu untuk pengarsipan jadwal, presensi tatap muka, dan tata kelola bantuan swadaya santri.',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              children: [
                const Icon(Icons.school_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Dampak Nyata Program',
                        style: TextStyle(color: Colors.white70, fontSize: 11)),
                    Text('215+ santri binaan & 54 relawan aktif',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightPanel() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                    color: AppColors.accentGreen, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              const Text('Sesi Siap',
                  style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Selamat Datang Pengurus & Relawan',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text(
            'Silakan verifikasi identitas Anda untuk mengelola operasional bimbingan belajar.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 18),
          const Text('PINTASAN CEPAT MASUK (TESTING / DEMO)',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  letterSpacing: 0.4)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _quickChip('Koordinator (Dimas)', AppColors.primary,
                  () => _quickFill('dimas.koordinator', 'koordinator123')),
              _quickChip('Bendahara (Nisa)', AppColors.accentOrange,
                  () => _quickFill('nisa.bendahara', 'bendahara123')),
              _quickChip('Pengajar (Fauzan)', AppColors.accentGreen,
                  () => _quickFill('fauzan.pengajar', 'pengajar123')),
            ],
          ),
          const SizedBox(height: 20),
          CustomTextField(
            label: 'Username / NIK / ID Relawan',
            controller: _usernameController,
            hint: 'dimas.koordinator',
            prefixIcon: const Icon(Icons.badge_outlined, size: 20),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Kata Sandi / Kunci Akses Lokal',
            controller: _passwordController,
            obscureText: _obscure,
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(_errorMessage!,
                style: const TextStyle(color: AppColors.accentRed, fontSize: 12)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Checkbox(
                value: _rememberSession,
                onChanged: (v) => setState(() => _rememberSession = v ?? false),
              ),
              const Expanded(
                child: Text('Ingat sesi di komputer desktop ini',
                    style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submitLogin,
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('Masuk ke Sistem SIRELA'),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                const Text('BELUM TERDAFTAR SEBAGAI RELAWAN?',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                  label: const Text('Registrasi Pengurus / Relawan Baru'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickChip(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(label,
            style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildFooterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text('Kompilasi Standalone Desktop  •  Enkripsi Kunci AES-256',
              style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
          Text('Mode Luring Penuh (Zero-Telemetry)',
              style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
