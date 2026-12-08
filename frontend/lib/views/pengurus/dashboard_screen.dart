import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button_56.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ambil nama user dari AuthProvider
    final user = context.watch<AuthProvider>().user;
    final String displayName = user?.fullName.split(' ').first ?? 'Pengurus';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Sapaan
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assalamu\'alaikum, $displayName',
                      style: AppTextStyles.h2.copyWith(color: AppColors.white),
                    ),
                    // Di dalam file dashboard_screen.dart
// Cari kode ini di dalam widget Column:
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row( // <-- Ubah Column jadi Row
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Assalamu\'alaikum, $displayName',
                          style: AppTextStyles.h2.copyWith(color: AppColors.white),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Pengurus Masjid Al-Ikhlas',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.warmGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    // TOMBOL LOGOUT
                    IconButton(
                      icon: const Icon(Icons.logout, color: AppColors.white),
                      tooltip: 'Logout',
                      onPressed: () async {
                        await context.read<AuthProvider>().logout();
                        if (context.mounted) context.go('/'); // Balik ke Welcome
                      },
                    ),
                  ],
                ),
              ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Pengurus Masjid Al-Ikhlas',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.warmGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Kartu Saldo Kas
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Saldo Kas', style: AppTextStyles.bodySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Rp 4.250.000',
                      style: AppTextStyles.h1.copyWith(color: AppColors.primary),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Donasi Masuk: +6,8 Jt',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Alert Konfirmasi Pending
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.textPrimary, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '3 Konfirmasi Donasi Menunggu Persetujuan',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textPrimary),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Tombol Catat Donasi Baru
              CustomButton56(
              label: '+ Catat Donasi Baru',
              onPressed: () => context.go('/pengurus/donations/create'), // <-- Arahkan ke Form
            ),
            ],
          ),
        ),
      ),
    );
  }
}