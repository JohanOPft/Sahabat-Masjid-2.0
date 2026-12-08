import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart'; // <-- KUNCI: Jangan sampai lupa import ini
import 'package:provider/provider.dart';

import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          DioClient.onForceLogout = () {
            authProvider.forceLogout();
            // Pindah ke login pakai GoRouter bawaan context
            if (rootNavigatorKey.currentContext != null) {
              GoRouter.of(rootNavigatorKey.currentContext!).go('/login');
            }
          };

          final router = AppRouter.create(authProvider);

          return MaterialApp.router(
            title: 'Sahabat Masjid',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              scaffoldBackgroundColor: const Color(0xFFF6F8F7),
              colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F5C4A)),
            ),
            routerConfig: router, // <-- Jangan pakai home: lagi
          );
        },
      ),
    );
  }
}