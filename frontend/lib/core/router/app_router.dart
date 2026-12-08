import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../views/auth/welcome_screen.dart';
import '../views/auth/login_screen_placeholder.dart';// <-- Update ini
import '../views/pengurus/main_shell.dart'; // <-- Update ini
import '../views/publik/public_home_placeholder.dart';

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

        if (isAuth && loc == '/login') return '/pengurus';
        if (!isAuth && loc.startsWith('/pengurus')) return '/login';
        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          name: 'welcome',
          builder: (context, state) => const WelcomeScreen(),
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreenPlaceholder(), // <-- Gunakan ini
        ),
        GoRoute(
          path: '/pengurus',
          name: 'pengurusHome',
          builder: (context, state) => const MainShell(), // <-- Gunakan ini
        ),
        GoRoute(
          path: '/public/home',
          name: 'publicHome',
          builder: (context, state) => const PublicHomePlaceholder(),
        ),
      ],
    );
  }
}