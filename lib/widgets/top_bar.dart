import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/user_model.dart';
import '../screens/auth/login_screen.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String pageTitle;
  final VoidCallback? onProfileTap;

  const AppTopBar({super.key, required this.pageTitle, this.onProfileTap});

  @override
  Size get preferredSize => const Size.fromHeight(96);

  @override
  Widget build(BuildContext context) {
    final UserModel? user = AppData.instance.currentUser;
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.primaryDark,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, size: 13, color: Colors.white70),
              const SizedBox(width: 6),
              const Spacer(),
              const Text('SIRELA Desktop — v1.0.0',
                  style: TextStyle(color: Colors.white54, fontSize: 10.5)),
            ],
          ),
        ),
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            children: [
              Text(pageTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(width: 18),
              Expanded(
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, size: 18, color: AppColors.textMuted),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text('Cari relawan, siswa, atau data...',
                            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.check_circle, size: 13, color: AppColors.accentGreen),
                    SizedBox(width: 5),
                    Text('Tersimpan Lokal',
                        style: TextStyle(fontSize: 11, color: AppColors.accentGreen, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.notifications_none_rounded, color: AppColors.textSecondary),
              const SizedBox(width: 14),
              InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(10),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(Icons.person, color: AppColors.primary, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.namaLengkap ?? '-',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                        Text(user?.role.fullLabel ?? '-',
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textMuted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

void performLogout(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Keluar dari Akun'),
      content: const Text(
          'Data yang tersimpan di basis data lokal tidak akan hilang. Anda yakin ingin keluar?'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed),
          onPressed: () {
            AppData.instance.logout();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          },
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
}
