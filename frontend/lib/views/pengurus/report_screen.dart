import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String _selectedPeriod = 'Bulan ini';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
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
                    Text('Laporan Keuangan', style: AppTextStyles.h2.copyWith(color: AppColors.white)),
                    const SizedBox(height: 4),
                    Text('Pengurus Masjid Al-Ikhlas', style: AppTextStyles.body.copyWith(color: AppColors.warmGold)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Filter Periode
              Row(
                children: ['Bulan ini', '3 bulan', 'Pilih tanggal'].map((period) {
                  final isSelected = _selectedPeriod == period;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(period),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.white : AppColors.textPrimary,
                        fontSize: 12,
                      ),
                      onSelected: (val) => setState(() => _selectedPeriod = period),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Ringkasan Cards
              Row(
                children: [
                  _buildSummaryCard('Donasi Uang', 'Rp 6.8jt'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildSummaryCard('Kas', 'Rp 2.4jt'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildSummaryCard('Pengeluaran', 'Rp 7.4jt'),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Komposisi Donasi
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Komposisi Donasi', style: AppTextStyles.h3.copyWith(fontSize: 16)),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        // Donut Chart
                        SizedBox(
                          height: 100,
                          width: 100,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 30,
                              sections: [
                                PieChartSectionData(
                                  color: AppColors.primary,
                                  value: 85,
                                  radius: 15,
                                  showTitle: false,
                                ),
                                PieChartSectionData(
                                  color: AppColors.amber,
                                  value: 15,
                                  radius: 15,
                                  showTitle: false,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        // Legend
                        Expanded(
                          child: Column(
                            children: [
                              _buildLegendItem('Uang', '85%', AppColors.primary),
                              const SizedBox(height: AppSpacing.sm),
                              _buildLegendItem('Barang+Jasa', '15%', AppColors.amber),
                              const SizedBox(height: AppSpacing.sm),
                              Text('Berdasarkan nilai donasi', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Bar Chart Donasi vs Pengeluaran
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Donasi vs Pengeluaran', style: AppTextStyles.h3.copyWith(fontSize: 16)),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      height: 150,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 10,
                          barGroups: [
                            BarChartGroupData(
                              x: 0,
                              barRods: [
                                BarChartRodData(toY: 6.8, color: AppColors.primary, width: 30),
                              ],
                            ),
                            BarChartGroupData(
                              x: 1,
                              barRods: [
                                BarChartRodData(toY: 7.4, color: AppColors.primary.withValues(alpha: 0.4), width: 30),
                              ],
                            ),
                          ],
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final text = value == 0 ? 'Donasi' : 'Pengeluaran';
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(text, style: AppTextStyles.caption),
                                  );
                                },
                              ),
                            ),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.caption),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.h3.copyWith(fontSize: 14, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, String value, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.caption),
        const Spacer(),
        Text(value, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}