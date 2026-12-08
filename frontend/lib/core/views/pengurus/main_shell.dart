import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../../providers/auth_provider.dart';
import 'dashboard_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // Placeholder untuk tab lainnya
  final List<Widget> _screens = [
    const DashboardScreen(),
    const Center(child: Text('Halaman Kegiatan (Segera Hadir)')),
    const Center(child: Text('Halaman Donasi (Segera Hadir)')),
    const Center(child: Text('Halaman Kas (Segera Hadir)')),
    const Center(child: Text('Halaman Laporan (Segera Hadir)')),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isTakmir = user?.isTakmir ?? false;

    // Karena jika MARBOT tidak punya halaman Kas,
    // kita perlu menyesuaikan list screen agar sesuai index tab
    final actualScreens = isTakmir 
        ? _screens 
        : [_screens[0], _screens[1], _screens[2], _screens[4]];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: actualScreens,
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        isTakmir: isTakmir,
      ),
    );
  }
}