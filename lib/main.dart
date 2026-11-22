import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'data/app_data.dart';
import 'data/db_helper.dart';
import 'screens/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AppData.instance.init();
    runApp(const SirelaApp());
  } catch (e) {
    runApp(DbErrorApp(error: e.toString()));
  }
}

class SirelaApp extends StatelessWidget {
  const SirelaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIRELA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}

/// Ditampilkan kalau aplikasi gagal terhubung ke MySQL.
class DbErrorApp extends StatelessWidget {
  final String error;
  const DbErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tidak bisa terhubung ke MySQL',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(
                    'Pastikan MySQL di XAMPP sudah di-Start, lalu jalankan ulang aplikasi.\n\n'
                    'Setting koneksi sekarang: ${DbConfig.host}:${DbConfig.port}, '
                    'user "${DbConfig.user}", database "${DbConfig.dbName}" '
                    '(bisa diubah di lib/data/db_helper.dart).',
                  ),
                  const SizedBox(height: 12),
                  Text('Detail error:\n$error',
                      style: const TextStyle(fontSize: 12, color: Colors.red)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
