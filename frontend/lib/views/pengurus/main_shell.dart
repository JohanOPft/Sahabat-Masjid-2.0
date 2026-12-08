import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/custom_bottom_nav.dart';
import '../../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'activity_list_screen.dart';
import 'report_screen.dart';
import 'donation_list_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // 5 Tab untuk Pengurus (Termasuk Kas)
  final List<Widget> _screens = [
    const DashboardScreen(), // Tab 0
    const ActivityListScreen(), // Tab 1
    const DonationListScreen(), //
    const Center(child: Text('Halaman Kas (Segera Hadir)')), // Tab 3
    const ReportScreen(), // Tab 4
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isTakmir = user?.isTakmir ?? false;

    // Logika: Jika MARBOT, tab Kas (index 3) dihilangkan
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