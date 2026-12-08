import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button_56.dart';

class DonationMethodScreen extends StatelessWidget {
  const DonationMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        title: const Text('Pilih Metode Donasi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // QRIS Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pindai QRIS', style: AppTextStyles.h3.copyWith(fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('(BCA, Mandiri, GoPay, OVO, dll)', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.qr_code, size: 40, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Bank Transfer Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bank Syariah Indonesia (BSI)', style: AppTextStyles.h3.copyWith(fontSize: 16, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text('7123-4567-89', style: AppTextStyles.h2),
                  const SizedBox(height: 4),
                  Text('a.n. DKM Masjid Al-Ikhlas', style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Tombol Konfirmasi
            CustomButton56(
              label: 'Konfirmasi Bukti Transfer',
              onPressed: () => context.push('/public/donation-confirm'),
            ),
          ],
        ),
      ),
    );
  }
}