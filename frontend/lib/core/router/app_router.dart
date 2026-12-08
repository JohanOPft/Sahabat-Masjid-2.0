import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';


// Import semua halaman
import '../../views/auth/welcome_screen.dart';
import '../../views/auth/login_screen.dart';
import '../../views/pengurus/main_shell.dart'; // Ini wadah Dashboard Pengurus
import '../../views/publik/public_main_shell.dart'; // Ini wadah Jamaah
import '../../views/pengurus/donation_list_screen.dart';
import '../../views/pengurus/donation_form_screen.dart';
import '../../views/pengurus/activity_form_screen.dart';
import '../../views/publik/donation_method_screen.dart';
import '../../views/publik/donation_confirm_screen.dart';
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthProvider auth) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/',
      refreshListenable: auth,
      redirect: (context, state) {
        final isAuth = auth.isLoggedIn;
        final loc = state.matchedLocation;

        // 1. Jika sudah login tapi buka halaman login, lempar ke pengurus
        if (isAuth && loc == '/login') return '/pengurus';
        
        // 2. Jika BELUM login tapi mencoba buka halaman pengurus, lempar ke login
        if (!isAuth && loc.startsWith('/pengurus')) return '/login';
        
        return null; // Selain itu, izinkan akses
      },
      routes: [
        // Rute Halaman 01: Welcome
        GoRoute(
          path: '/',
          name: 'welcome',
          builder: (context, state) => const WelcomeScreen(),
        ),
        
        // Rute Halaman 02: Login Pengurus
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        
        // Rute Halaman 03: Dashboard Pengurus (Main Shell)
        GoRoute(
          path: '/pengurus',
          name: 'pengurusHome',
          builder: (context, state) => const MainShell(), 
        ),
        
        // Rute Halaman 12: Beranda Jamaah (Public Shell)
        GoRoute(
          path: '/public/home',
          name: 'publicHome',
          builder: (context, state) => const PublicMainShell(), 
        ),
        GoRoute(
          path: '/pengurus/donations',
          builder: (context, state) => const DonationListScreen(),
        ),
        GoRoute(
          path: '/pengurus/donations/create',
          builder: (context, state) => const DonationFormScreen(),
        ),
        GoRoute(
          path: '/pengurus/activities/create',
          builder: (context, state) => const ActivityFormScreen(),
        ),
        GoRoute(
          path: '/public/donation-method',
          builder: (context, state) => const DonationMethodScreen(),
        ),
        GoRoute(
          path: '/public/donation-confirm',
          builder: (context, state) => const DonationConfirmScreen(),
        ),
      ],
    );
  }
}