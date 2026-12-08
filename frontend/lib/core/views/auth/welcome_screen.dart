import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/custom_button_56.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.welcomeGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.xxl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppSpacing.xxl * 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      _LogoWidget(),
                      const SizedBox(height: AppSpacing.xl),

                      // Judul
                      Text(
                        'SAHABAT MASJID',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.displayTitle,
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Subjudul
                      Text(
                        'Transparan, Amanah, dan Memudahkan Jamaah',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subtitleGold,
                      ),
                      const SizedBox(height: AppSpacing.xxxl),

                      // Tombol 1 — Masuk Pengurus
                      CustomButton56(
                        label: 'Masuk sebagai Pengurus Masjid',
                        backgroundColor: AppColors.white,
                        textColor: AppColors.primary,
                        onPressed: () => context.go('/login'),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Tombol 2 — Lanjut Jamaah/Donatur
                      CustomButton56(
                        label: 'Lanjut sebagai Jamaah / Donatur',
                        backgroundColor: AppColors.white,
                        textColor: AppColors.primary,
                        onPressed: () => context.go('/public/home'),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Logo bulat — fallback Icons.mosque kalau asset belum ada
class _LogoWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Image.asset(
            'assets/images/logo_masjid.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.mosque,
              size: 56,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}