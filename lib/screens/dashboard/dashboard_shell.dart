import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../../models/user_model.dart';
import '../../widgets/sidebar.dart';
import '../../widgets/top_bar.dart';
import 'dashboard_home_screen.dart';
import '../master_data/relawan/relawan_list_screen.dart';
import '../master_data/siswa/siswa_list_screen.dart';
import '../master_data/kelas/kelas_list_screen.dart';
import '../profile/profile_screen.dart';
import '../donasi/donasi_list_screen.dart';
import '../donasi/donasi_laporan_screen.dart';

class _MenuEntry {
  final IconData icon;
  final String label;
  final List<UserRole> allowedRoles;
  final WidgetBuilder builder;

  const _MenuEntry({
    required this.icon,
    required this.label,
    required this.allowedRoles,
    required this.builder,
  });
}

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _selectedIndex = 0;

  static final List<_MenuEntry> _allMenus = [
    _MenuEntry(
      icon: Icons.dashboard_rounded,
      label: 'Dashboard Utama',
      allowedRoles: const [UserRole.koordinator, UserRole.bendahara, UserRole.relawan],
      builder: (_) => const DashboardHomeScreen(),
    ),
    _MenuEntry(
      icon: Icons.groups_rounded,
      label: 'Relawan & Jadwal',
      allowedRoles: const [UserRole.koordinator],
      builder: (_) => const RelawanListScreen(),
    ),
    _MenuEntry(
      icon: Icons.event_note_rounded,
      label: 'Data Siswa & Kelas',
      allowedRoles: const [UserRole.koordinator],
      builder: (_) => const SiswaKelasTabScreen(),
    ),
    _MenuEntry(
      icon: Icons.volunteer_activism_rounded,
      label: 'Donasi & Kas',
      allowedRoles: const [UserRole.koordinator, UserRole.bendahara],
      builder: (_) => const DonasiListScreen(),
    ),
    _MenuEntry(
      icon: Icons.insert_chart_outlined_rounded,
      label: 'Laporan Donasi',
      allowedRoles: const [UserRole.koordinator, UserRole.bendahara],
      builder: (_) => const DonasiLaporanScreen(),
    ),
    _MenuEntry(
      icon: Icons.person_rounded,
      label: 'Profil & Akun',
      allowedRoles: const [UserRole.koordinator, UserRole.bendahara, UserRole.relawan],
      builder: (_) => const ProfileScreen(),
    ),
  ];

  List<_MenuEntry> get _visibleMenus {
    final role = AppData.instance.currentUser?.role;
    if (role == null) return [];
    return _allMenus.where((m) => m.allowedRoles.contains(role)).toList();
  }

  void _goToProfile() {
    final menus = _visibleMenus;
    final idx = menus.indexWhere((m) => m.label == 'Profil & Akun');
    if (idx != -1) setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final menus = _visibleMenus;

    if (_selectedIndex >= menus.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          AppSidebar(
            items: menus.map((m) => SidebarItem(m.icon, m.label)).toList(),
            selectedIndex: _selectedIndex,
            onSelect: (i) => setState(() => _selectedIndex = i),
          ),
          Expanded(
            child: Column(
              children: [
                AppTopBar(
                  pageTitle: menus.isEmpty ? '-' : menus[_selectedIndex].label,
                  onProfileTap: _goToProfile,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: menus.isEmpty
                        ? const Text('Tidak ada menu yang bisa diakses.')
                        : menus[_selectedIndex].builder(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SiswaKelasTabScreen extends StatefulWidget {
  const SiswaKelasTabScreen({super.key});

  @override
  State<SiswaKelasTabScreen> createState() => _SiswaKelasTabScreenState();
}

class _SiswaKelasTabScreenState extends State<SiswaKelasTabScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 2, vsync: this);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: 'Data Siswa'),
              Tab(text: 'Data Kelas'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 650,
          child: TabBarView(
            controller: _tabController,
            children: const [
              SiswaListScreen(),
              KelasListScreen(),
            ],
          ),
        ),
      ],
    );
  }
}