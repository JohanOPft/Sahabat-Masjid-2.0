import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button_56.dart';

class DonationConfirmScreen extends StatefulWidget {
  const DonationConfirmScreen({super.key});

  @override
  State<DonationConfirmScreen> createState() => _DonationConfirmScreenState();
}

class _DonationConfirmScreenState extends State<DonationConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  bool _hasFile = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        title: const Text('Konfirmasi Donasi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nama Donatur', style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(controller: _nameController, decoration: _inputDecoration('Contoh: Hamba Allah')),
              const SizedBox(height: AppSpacing.lg),

              Text('Nominal Transfer (Rp) *', style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _amountController, keyboardType: TextInputType.number,
                decoration: _inputDecoration('Rp 100.000'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: AppSpacing.lg),

              Text('Upload Bukti Transfer *', style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.sm),
              InkWell(
                onTap: () {
                  setState(() => _hasFile = true);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto berhasil dipilih (Mock)')));
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _hasFile ? AppColors.primary : AppColors.divider),
                  ),
                  child: Row(
                    children: [
                      Icon(_hasFile ? Icons.check_circle : Icons.camera_alt, color: _hasFile ? AppColors.primary : AppColors.textHint),
                      const SizedBox(width: 12),
                      Text(_hasFile ? 'bukti_transfer.jpg' : 'Pilih Foto / Kamera', style: AppTextStyles.body.copyWith(color: _hasFile ? AppColors.textPrimary : AppColors.textHint)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              CustomButton56(
                label: 'Kirim Konfirmasi',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    if (!_hasFile) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mohon upload bukti transfer')));
                      return;
                    }
                    // Nanti POST ke API /confirmations/ di sini
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Berhasil'),
                        content: const Text('Konfirmasi donasi Anda telah dikirim. Mohon tunggu verifikasi pengurus.\n\nKode Ref: SM-0001'),
                        actions: [TextButton(onPressed: () => context.go('/public/home'), child: const Text('OK'))],
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint, filled: true, fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.divider)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.divider)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
    );
  }
}