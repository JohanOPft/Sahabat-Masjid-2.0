import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button_56.dart';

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
                      const _LogoWidget(),
                      const SizedBox(height: AppSpacing.xl),

                      Text(
                        'SAHABAT MASJID',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.displayTitle,
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      Text(
                        'Transparan, Amanah, dan Memudahkan Jamaah',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subtitleGold,
                      ),
                      const SizedBox(height: AppSpacing.xxxl),

                      CustomButton56(
                        label: 'Masuk sebagai Pengurus Masjid',
                        backgroundColor: AppColors.white,
                        textColor: AppColors.primary,
                        onPressed: () => context.go('/login'),
                      ),
                      const SizedBox(height: AppSpacing.lg),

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
  const _LogoWidget();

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
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/logo_masjid.jpg.jpeg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Padding(
            padding: EdgeInsets.all(20),
            child: Icon(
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