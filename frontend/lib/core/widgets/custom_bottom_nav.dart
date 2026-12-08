import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final bool isTakmir; // Menentukan apakah tab Kas muncul

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isTakmir,
  });

  @override
  Widget build(BuildContext context) {
    // Daftar tab dasar (4 tab publik + 1 tab Kas khusus Takmir)
    final items = [
      const _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Beranda'),
      const _NavItem(icon: Icons.event_note_outlined, activeIcon: Icons.event_note, label: 'Kegiatan'),
      const _NavItem(icon: Icons.volunteer_activism_outlined, activeIcon: Icons.volunteer_activism, label: 'Donasi'),
      if (isTakmir) 
        const _NavItem(icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet, label: 'Kas'),
      const _NavItem(icon: Icons.description_outlined, activeIcon: Icons.description, label: 'Laporan'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textHint,
          selectedLabelStyle: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary),
          unselectedLabelStyle: AppTextStyles.caption,
          items: items.map((item) => BottomNavigationBarItem(
            icon: Icon(item.icon),
            activeIcon: Icon(item.activeIcon),
            label: item.label,
          )).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}