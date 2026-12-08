import 'public_home_screen.dart'; 
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';


class PublicMainShell extends StatefulWidget {
  const PublicMainShell({super.key});

  @override
  State<PublicMainShell> createState() => _PublicMainShellState();
}

class _PublicMainShellState extends State<PublicMainShell> {
  int _currentIndex = 0;

  // Daftar tab untuk Jamaah (4 tab, tanpa Kas)
  final List<Widget> _screens = [
    const PublicHomeScreen(), // Beranda (sudah kita buat)
    const Center(child: Text('Halaman Kegiatan Publik (Segera Hadir)')), // Nanti kita isi
    const Center(child: Text('Halaman Donasi Publik (Segera Hadir)')), // Nanti kita isi
    const Center(child: Text('Halaman Laporan Publik (Segera Hadir)')), // Nanti kita isi
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textHint,
            selectedLabelStyle: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary),
            unselectedLabelStyle: AppTextStyles.caption,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
              BottomNavigationBarItem(icon: Icon(Icons.event_note_outlined), activeIcon: Icon(Icons.event_note), label: 'Kegiatan'),
              BottomNavigationBarItem(icon: Icon(Icons.volunteer_activism_outlined), activeIcon: Icon(Icons.volunteer_activism), label: 'Donasi'),
              BottomNavigationBarItem(icon: Icon(Icons.description_outlined), activeIcon: Icon(Icons.description), label: 'Laporan'),
            ],
          ),
        ),
      ),
    );
  }
}