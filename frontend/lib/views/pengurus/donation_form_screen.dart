import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button_56.dart';

class DonationFormScreen extends StatefulWidget {
  const DonationFormScreen({super.key});

  @override
  State<DonationFormScreen> createState() => _DonationFormScreenState();
}

class _DonationFormScreenState extends State<DonationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  final _portionController = TextEditingController();
  
  String _donationType = 'MONEY'; // Default
  String _paymentMethod = 'CASH'; // Default

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        title: const Text('Catat Donasi Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pilihan Tipe Donasi
              Text('Tipe Donasi', style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                children: ['MONEY', 'GOODS', 'SERVICE', 'FOOD'].map((type) {
                  final labels = {'MONEY': 'Uang', 'GOODS': 'Barang', 'SERVICE': 'Jasa', 'FOOD': 'Makanan'};
                  return ChoiceChip(
                    label: Text(labels[type]!),
                    selected: _donationType == type,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: _donationType == type ? AppColors.white : AppColors.textPrimary),
                    onSelected: (val) => setState(() => _donationType = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Nama Donatur
              Text('Nama Donatur (Opsional)', style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration('Contoh: Hamba Allah / Ahmad'),
              ),
              const SizedBox(height: AppSpacing.lg),

              // === FIELD DINAMIS BERDASARKAN TIPE ===
              
              // Jika Uang: Tampilkan Nominal & Metode
              if (_donationType == 'MONEY') ...[
                Text('Nominal Donasi (Rp) *', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Rp 100.000'),
                  validator: (val) => (val == null || val.isEmpty) ? 'Wajib diisi untuk donasi uang' : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Metode Pembayaran', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  value: _paymentMethod,
                  decoration: _inputDecoration(''),
                  items: const [
                    DropdownMenuItem(value: 'CASH', child: Text('Tunai')),
                    DropdownMenuItem(value: 'TRANSFER', child: Text('Transfer')),
                    DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                  ],
                  onChanged: (val) => setState(() => _paymentMethod = val!),
                ),
              ],

              // Jika Barang/Jasa: Tampilkan Deskripsi & Estimasi Nilai
              if (_donationType == 'GOODS' || _donationType == 'SERVICE') ...[
                Text('Deskripsi Barang/Jasa *', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _descController,
                  decoration: _inputDecoration('Contoh: 1 Karton Air Mineral'),
                  validator: (val) => (val == null || val.isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Estimasi Nilai (Rp) *', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _amountController, // Pakai controller yg sama untuk estimated_value
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Rp 150.000'),
                  validator: (val) => (val == null || val.isEmpty) ? 'Wajib diisi' : null,
                ),
              ],

              // Jika Makanan: Tampilkan Deskripsi & Porsi
              if (_donationType == 'FOOD') ...[
                Text('Deskripsi Makanan *', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _descController,
                  decoration: _inputDecoration('Contoh: Nasi Kotak'),
                  validator: (val) => (val == null || val.isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Jumlah Porsi *', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _portionController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Contoh: 50'),
                  validator: (val) => (val == null || val.isEmpty) ? 'Wajib diisi' : null,
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),

              CustomButton56(
                label: 'Simpan Donasi',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Logika kirim ke API (POST) nanti di sini
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Donasi berhasil dicatat! (Mock)')),
                    );
                    context.pop();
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
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.divider)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.divider)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
    );
  }
}