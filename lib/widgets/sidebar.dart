import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SidebarItem {
  final IconData icon;
  final String label;
  const SidebarItem(this.icon, this.label);
}

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<SidebarItem> items;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: AppColors.primaryDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.menu_book_rounded,
                      color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SIRELA',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                      Text('Bimbel Peduli Sesama',
                          style: TextStyle(color: Colors.white60, fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: Text('MENU UTAMA',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6)),
          ),
          ...List.generate(items.length, (i) {
            final selected = i == selectedIndex;
            return InkWell(
              onTap: () => onSelect(i),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? Colors.white.withValues(alpha: 0.12) : null,
                  borderRadius: BorderRadius.circular(10),
                  border: selected
                      ? Border.all(color: Colors.white24)
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(items[i].icon,
                        size: 18,
                        color: selected ? Colors.white : Colors.white60),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        items[i].label,
                        style: TextStyle(
                            fontSize: 13,
                            color: selected ? Colors.white : Colors.white60,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.normal),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          // const Spacer(),
          // Container(
          //   margin: const EdgeInsets.all(14),
          //   padding: const EdgeInsets.all(12),
          //   decoration: BoxDecoration(
          //     color: Colors.white.withValues(alpha: 0.06),
          //     borderRadius: BorderRadius.circular(12),
          //     border: Border.all(color: Colors.white24),
          //   ),
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: const [
          //       Row(
          //         children: [
          //           Icon(Icons.storage_rounded, size: 14, color: AppColors.accentGreen),
          //           SizedBox(width: 6),
          //           Text('PENYIMPANAN LOKAL',
          //               style: TextStyle(
          //                   fontSize: 10.5,
          //                   color: AppColors.accentGreen,
          //                   fontWeight: FontWeight.w600)),
          //         ],
          //       ),
          //       SizedBox(height: 6),
          //       Text('Backup Otomatis: Hari ini 08:00 WIB',
          //           style: TextStyle(color: Colors.white54, fontSize: 10.5)),
          //       SizedBox(height: 2),
          //       Text('SQLite Internal · v1.0.0',
          //           style: TextStyle(color: Colors.white54, fontSize: 10.5)),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}
