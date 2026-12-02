import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'core/app_state.dart';
import 'core/api_client.dart';

void main() {
  final api = ApiClient();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(api)..initialize(),
      child: const SahabatMasjidApp(),
    ),
  );
}

class SahabatMasjidApp extends StatelessWidget {
  const SahabatMasjidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sahabat Masjid',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8F7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D7A5F),
          primary: const Color(0xFF0D7A5F),
          surface: Colors.white,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color(0xFF26342F)),
        ),
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIndex = 0;

  final navItems = const [
    (Icons.grid_view_rounded, 'Ringkasan'),
    (Icons.calendar_month_rounded, 'Kegiatan'),
    (Icons.volunteer_activism_rounded, 'Donasi'),
    (Icons.receipt_long_rounded, 'Pengeluaran'),
    (Icons.account_balance_rounded, 'Kas'),
    (Icons.bar_chart_rounded, 'Laporan'),
    (Icons.fact_check_rounded, 'Konfirmasi'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pageIndex =
        !state.isAuthenticated && selectedIndex > 5 ? 0 : selectedIndex;
    final isMobile = MediaQuery.sizeOf(context).width < 760;
    final isTablet = MediaQuery.sizeOf(context).width < 1100;

    return Scaffold(
      drawer: isMobile
          ? Drawer(
              child: AppSidebar(
              selectedIndex: pageIndex,
              onSelect: _select,
              isAuthenticated: state.isAuthenticated,
              role: state.role,
            ))
          : null,
      body: Row(
        children: [
          if (!isMobile)
            AppSidebar(
              selectedIndex: pageIndex,
              onSelect: _select,
              compact: isTablet,
              isAuthenticated: state.isAuthenticated,
              role: state.role,
            ),
          Expanded(
            child: Column(
              children: [
                TopHeader(
                  isMobile: isMobile,
                  title: navItems[pageIndex].$2,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                      key: ValueKey(pageIndex),
                      child: _buildPage(pageIndex),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _select(int index) {
    if (!context.read<AppState>().isAuthenticated && index > 5) return;
    setState(() => selectedIndex = index);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 1:
        return const ActivityPage();
      case 2:
        return const DonationPage();
      case 3:
        return const ExpensePage();
      case 4:
        return const CashPage();
      case 5:
        return const ReportPage();
      case 6:
        return const ConfirmationPage();
      default:
        return const SummaryPage();
    }
  }
}

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.compact = false,
    required this.isAuthenticated,
    required this.role,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool compact;
  final bool isAuthenticated;
  final String? role;

  @override
  Widget build(BuildContext context) {
    final isTakmir = role == 'TAKMIR';
    final avatarLabel = !isAuthenticated ? 'JM' : (isTakmir ? 'TA' : 'AD');
    final accountLabel =
        !isAuthenticated ? 'Jamaah' : (isTakmir ? 'Takmir' : 'Admin');
    const allItems = [
      (Icons.grid_view_rounded, 'Ringkasan'),
      (Icons.calendar_month_rounded, 'Kegiatan'),
      (Icons.volunteer_activism_rounded, 'Donasi'),
      (Icons.receipt_long_rounded, 'Pengeluaran'),
      (Icons.account_balance_rounded, 'Kas'),
      (Icons.bar_chart_rounded, 'Laporan'),
      (Icons.fact_check_rounded, 'Konfirmasi'),
    ];
    final items = isAuthenticated ? allItems : allItems.take(6).toList();

    return Container(
      width: compact ? 88 : 252,
      color: const Color(0xFF123E34),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 86,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24),
                child: Row(
                  mainAxisAlignment: compact
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8C873),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.mosque_rounded,
                          color: Color(0xFF123E34), size: 25),
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SAHABAT',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2)),
                            Text('MASJID',
                                style: TextStyle(
                                    color: Color(0xFFE8C873),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFF285549)),
            const SizedBox(height: 18),
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: EdgeInsets.fromLTRB(
                    compact ? 12 : 16, 3, compact ? 12 : 16, 3),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 48,
                    decoration: BoxDecoration(
                      color: selectedIndex == i
                          ? const Color(0xFF0D7A5F)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: compact
                        ? Center(
                            child: Icon(items[i].$1,
                                color: selectedIndex == i
                                    ? Colors.white
                                    : const Color(0xFFAFC3BC),
                                size: 21),
                          )
                        : Row(
                            children: [
                              const SizedBox(width: 14),
                              Icon(items[i].$1,
                                  color: selectedIndex == i
                                      ? Colors.white
                                      : const Color(0xFFAFC3BC),
                                  size: 20),
                              const SizedBox(width: 13),
                              Text(items[i].$2,
                                  style: TextStyle(
                                    color: selectedIndex == i
                                        ? Colors.white
                                        : const Color(0xFFD2DED9),
                                    fontWeight: selectedIndex == i
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 14,
                                  )),
                            ],
                          ),
                  ),
                ),
              ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: compact
                  ? CircleAvatar(
                      radius: 20,
                      backgroundColor: Color(0xFFE8C873),
                      child: Text(avatarLabel,
                          style: const TextStyle(
                              color: Color(0xFF123E34),
                              fontWeight: FontWeight.w800)),
                    )
                  : Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A4A3E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Color(0xFFE8C873),
                            child: Text(avatarLabel,
                                style: const TextStyle(
                                    color: Color(0xFF123E34),
                                    fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(accountLabel,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                                const Text('Masjid Al-Ikhlas',
                                    style: TextStyle(
                                        color: Color(0xFFADC2BA),
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                          const Icon(Icons.more_horiz,
                              color: Color(0xFFADC2BA), size: 18),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class TopHeader extends StatelessWidget {
  const TopHeader({super.key, required this.isMobile, required this.title});

  final bool isMobile;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5EBE8))),
      ),
      child: Row(
        children: [
          if (isMobile)
            IconButton(
              tooltip: 'Menu',
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu_rounded),
            ),
          Text(title,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF18352D))),
          const Spacer(),
          Container(
            height: 38,
            constraints: const BoxConstraints(minWidth: 210),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7F6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5EBE8)),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, size: 18, color: Color(0xFF7F918A)),
                const SizedBox(width: 8),
                if (!isMobile)
                  const Text('Cari data...',
                      style: TextStyle(color: Color(0xFF94A29D), fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Consumer<AppState>(
            builder: (context, state, _) => InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => const ApiConnectionDialog(),
              ),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: state.isConnected
                      ? const Color(0xFFEAF5F0)
                      : const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  state.isAuthenticated
                      ? Icons.verified_user_rounded
                      : Icons.cloud_rounded,
                  size: 19,
                  color: state.isConnected
                      ? const Color(0xFF0D7A5F)
                      : const Color(0xFFC66E32),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 760;
    final liveData = state.isAuthenticated && state.isConnected;
    final totalIncome = state.donations
        .where(
          (item) =>
              item['status'] == 'ACTIVE' && item['donation_type'] == 'MONEY',
        )
        .fold<num>(
          0,
          (sum, item) =>
              sum + (num.tryParse(item['amount']?.toString() ?? '') ?? 0),
        );
    final totalExpense = state.expenses
        .where((item) => !state.isAuthenticated || item['status'] == 'ACTIVE')
        .fold<num>(
          0,
          (sum, item) =>
              sum + (num.tryParse(item['amount']?.toString() ?? '') ?? 0),
        );
    final activities = state.activities
        .take(5)
        .map((item) => (
              item['name']?.toString() ?? 'Kegiatan',
              item['start_at']?.toString() ?? '',
              item['responsible_person']?.toString() ?? '',
            ))
        .toList();
    final expenses = state.expenses
        .where((item) => !state.isAuthenticated || item['status'] == 'ACTIVE')
        .take(5)
        .map((item) => (
              item['description']?.toString() ?? 'Pengeluaran',
              '${item['category'] ?? 'Operasional'} · ${item['spent_at'] ?? ''}',
              _formatRupiah(
                  num.tryParse(item['amount']?.toString() ?? '') ?? 0),
            ))
        .toList();
    final reports = state.reports.take(5).map((item) {
      final net = (num.tryParse(item['total_income']?.toString() ?? '') ?? 0) -
          (num.tryParse(item['total_expense']?.toString() ?? '') ?? 0);
      return (
        item['title']?.toString() ?? 'Laporan',
        '${item['period_start'] ?? ''} – ${item['period_end'] ?? ''}',
        _formatRupiah(net),
      );
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isNarrow ? 16 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        state.isAuthenticated
                            ? 'Selamat datang kembali'
                            : 'Informasi untuk jamaah',
                        style: TextStyle(
                            color: Color(0xFF7A8C85),
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text('Ringkasan Masjid',
                        style: TextStyle(
                            color: const Color(0xFF18352D),
                            fontSize: isNarrow ? 22 : 26,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          LayoutBuilder(builder: (context, constraints) {
            final cardWidth = isNarrow
                ? (constraints.maxWidth - 12) / 2
                : (constraints.maxWidth - 36) / 4;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (state.isAuthenticated) ...[
                  SizedBox(
                      width: cardWidth,
                      child: StatCard(
                          title: 'Saldo Kas',
                          value: liveData
                              ? _formatRupiah(
                                  num.tryParse(
                                        state.cashAccount?['balance']
                                                ?.toString() ??
                                            '',
                                      ) ??
                                      0,
                                )
                              : '—',
                          icon: Icons.account_balance_wallet_rounded,
                          tone: const Color(0xFF0D7A5F),
                          change: liveData ? 'LIVE' : '—')),
                  SizedBox(
                      width: cardWidth,
                      child: StatCard(
                          title: 'Total Donasi',
                          value: liveData ? _formatRupiah(totalIncome) : '—',
                          icon: Icons.favorite_rounded,
                          tone: const Color(0xFF287DAB),
                          change: liveData ? 'LIVE' : '—')),
                  SizedBox(
                      width: cardWidth,
                      child: StatCard(
                          title: 'Pengeluaran',
                          value: liveData
                              ? _formatRupiah(totalExpense)
                              : (state.isConnected
                                  ? _formatRupiah(totalExpense)
                                  : '—'),
                          icon: Icons.payments_rounded,
                          tone: const Color(0xFFE18A42),
                          change: state.isConnected ? 'LIVE' : '—')),
                  SizedBox(
                      width: cardWidth,
                      child: StatCard(
                          title: 'Donasi Masuk',
                          value: liveData
                              ? state.donations
                                  .where((item) => item['status'] == 'ACTIVE')
                                  .length
                                  .toString()
                              : '—',
                          icon: Icons.people_alt_rounded,
                          tone: const Color(0xFF7C69B7),
                          change: liveData ? 'LIVE' : '—',
                          suffix: 'transaksi')),
                ] else ...[
                  SizedBox(
                    width: cardWidth,
                    child: StatCard(
                      title: 'Kegiatan',
                      value: state.isConnected
                          ? '${state.activities.length}'
                          : '—',
                      icon: Icons.event_note_rounded,
                      tone: const Color(0xFF0D7A5F),
                      change: state.isConnected ? 'LIVE' : '—',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: StatCard(
                      title: 'Laporan tersedia',
                      value:
                          state.isConnected ? '${state.reports.length}' : '—',
                      icon: Icons.description_rounded,
                      tone: const Color(0xFF287DAB),
                      change: state.isConnected ? 'LIVE' : '—',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: StatCard(
                      title: 'Pengeluaran aktif',
                      value:
                          state.isConnected ? _formatRupiah(totalExpense) : '—',
                      icon: Icons.payments_rounded,
                      tone: const Color(0xFFE18A42),
                      change: state.isConnected ? 'LIVE' : '—',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: StatCard(
                      title: 'Saldo kas',
                      value: state.isConnected
                          ? _formatRupiah(
                              num.tryParse(
                                    state.cashAccount?['balance']?.toString() ??
                                        '',
                                  ) ??
                                  0,
                            )
                          : '—',
                      icon: Icons.account_balance_wallet_rounded,
                      tone: const Color(0xFF7C69B7),
                      change: state.isConnected ? 'LIVE' : '—',
                    ),
                  ),
                ],
              ],
            );
          }),
          const SizedBox(height: 20),
          _SummarySection(
            title: 'Daftar Kegiatan',
            icon: Icons.event_note_rounded,
            rows: activities,
            emptyMessage: _emptyMessage(state.isConnected, 'kegiatan'),
          ),
          const SizedBox(height: 16),
          _SummarySection(
            title: 'Daftar Laporan',
            icon: Icons.description_rounded,
            rows: reports,
            emptyMessage: _emptyMessage(state.isConnected, 'laporan terbit'),
          ),
          const SizedBox(height: 16),
          _SummarySection(
            title: 'Daftar Pengeluaran',
            icon: Icons.receipt_long_rounded,
            rows: expenses,
            emptyMessage: _emptyMessage(state.isConnected, 'pengeluaran'),
          ),
        ],
      ),
    );
  }

  String _emptyMessage(bool connected, String item) =>
      connected ? 'Belum ada $item.' : 'Backend belum terhubung.';
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({
    required this.title,
    required this.icon,
    required this.rows,
    required this.emptyMessage,
  });

  final String title;
  final IconData icon;
  final List<(String, String, String)> rows;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF0D7A5F), size: 20),
              const SizedBox(width: 9),
              Text(title,
                  style: const TextStyle(
                      color: Color(0xFF18352D),
                      fontWeight: FontWeight.w800,
                      fontSize: 15)),
            ],
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(emptyMessage,
                  style: const TextStyle(color: Color(0xFF71847D))),
            )
          else
            for (final row in rows)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(row.$1,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(row.$2),
                trailing: Text(row.$3,
                    style: const TextStyle(
                        color: Color(0xFF0D7A5F), fontWeight: FontWeight.w700)),
              ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.tone,
    required this.change,
    this.suffix,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color tone;
  final String change;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: tone.withOpacity(.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: tone, size: 20),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(change,
                    style: const TextStyle(
                        color: Color(0xFF0D7A5F),
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(title,
              style: const TextStyle(
                  color: Color(0xFF7A8C85),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: const TextStyle(
                    color: Color(0xFF18352D),
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class FinancialChart extends StatelessWidget {
  const FinancialChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 330,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE8)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text('Arus Keuangan',
                    style: TextStyle(
                        color: Color(0xFF18352D),
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ),
              _Legend(color: Color(0xFF0D7A5F), label: 'Pemasukan'),
              SizedBox(width: 14),
              _Legend(color: Color(0xFFE18A42), label: 'Pengeluaran'),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: CustomPaint(
              painter: ChartPainter(),
              size: Size.infinite,
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                color: Color(0xFF71847D),
                fontSize: 10,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0;
    const bottom = 28.0;
    final chartW = size.width - left - 8;
    final chartH = size.height - bottom - 8;

    final gridPaint = Paint()
      ..color = const Color(0xFFEAF0ED)
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final y = 8 + chartH * i / 4;
      canvas.drawLine(Offset(left, y), Offset(left + chartW, y), gridPaint);
    }

    const textStyle = TextStyle(
        color: Color(0xFF91A099), fontSize: 9, fontWeight: FontWeight.w600);
    for (var i = 0; i < 5; i++) {
      final value = (20 - i * 5).toString();
      final tp = TextPainter(
        text: TextSpan(text: '${value}jt', style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, 3 + chartH * i / 4));
    }

    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun'];
    for (var i = 0; i < months.length; i++) {
      final x = left + chartW * i / (months.length - 1);
      final tp = TextPainter(
        text: TextSpan(text: months[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, size.height - 18));
    }

    final income = [0.34, 0.48, 0.43, 0.63, 0.72, 0.82];
    final expense = [0.23, 0.31, 0.27, 0.39, 0.46, 0.40];
    _drawLine(
        canvas, size, left, chartW, chartH, income, const Color(0xFF0D7A5F));
    _drawLine(
        canvas, size, left, chartW, chartH, expense, const Color(0xFFE18A42));
  }

  void _drawLine(Canvas canvas, Size size, double left, double chartW,
      double chartH, List<double> values, Color color) {
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = left + chartW * i / (values.length - 1);
      final y = 8 + chartH * (1 - values[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);

    for (var i = 0; i < values.length; i++) {
      final x = left + chartW * i / (values.length - 1);
      final y = 8 + chartH * (1 - values[i]);
      canvas.drawCircle(
          Offset(x, y),
          3.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.fill);
      canvas.drawCircle(
          Offset(x, y),
          3.5,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RecentActivities extends StatelessWidget {
  const RecentActivities({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = [
      ('Kajian Jumat', 'Jumat, 14:00', Icons.auto_stories_rounded),
      ('Gotong Royong', 'Sabtu, 07:00', Icons.cleaning_services_rounded),
      ('Pengajian Ibu', 'Ahad, 08:30', Icons.groups_rounded),
    ];

    return Container(
      height: 330,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text('Kegiatan Terdekat',
                    style: TextStyle(
                        color: Color(0xFF18352D),
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ),
              Text('Lihat semua',
                  style: TextStyle(
                      color: Color(0xFF0D7A5F),
                      fontWeight: FontWeight.w700,
                      fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < activities.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFF0F3F1))),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F6F4),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(activities[i].$3,
                        color: const Color(0xFF0D7A5F), size: 20),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(activities[i].$1,
                            style: const TextStyle(
                                color: Color(0xFF26342F),
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(activities[i].$2,
                            style: const TextStyle(
                                color: Color(0xFF90A099), fontSize: 10)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      size: 18, color: Color(0xFFABB7B2)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Hamba Allah', 'Donasi Jumat', '27 Nov 2026', 'Rp 500.000', true),
      ('Pak Ahmad', 'Donasi pembangunan', '26 Nov 2026', 'Rp 2.000.000', true),
      ('Tokopedia', 'Pembelian karpet', '25 Nov 2026', 'Rp 1.250.000', false),
      ('Bu Siti', 'Donasi makanan', '24 Nov 2026', 'Rp 750.000', true),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text('Transaksi Terbaru',
                    style: TextStyle(
                        color: Color(0xFF18352D),
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ),
              Text('Lihat semua',
                  style: TextStyle(
                      color: Color(0xFF0D7A5F),
                      fontWeight: FontWeight.w700,
                      fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 620,
              child: Column(
                children: [
                  const _TableHeader(),
                  for (final row in rows) _TransactionRow(row: row),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
          color: Color(0xFFF7F9F8),
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(7), topRight: Radius.circular(7))),
      child: const Row(
        children: [
          Expanded(flex: 4, child: Text('Nama', style: _headerStyle)),
          Expanded(flex: 4, child: Text('Keterangan', style: _headerStyle)),
          Expanded(flex: 3, child: Text('Tanggal', style: _headerStyle)),
          Expanded(flex: 3, child: Text('Jumlah', style: _headerStyle)),
          Expanded(flex: 2, child: Text('Jenis', style: _headerStyle)),
        ],
      ),
    );
  }
}

const _headerStyle = TextStyle(
    color: Color(0xFF81928B), fontSize: 10, fontWeight: FontWeight.w800);

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.row});
  final (String, String, String, String, bool) row;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF0F3F1)))),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(row.$1,
                style: const TextStyle(
                    color: Color(0xFF26342F),
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ),
          Expanded(
              flex: 4,
              child: Text(row.$2,
                  style:
                      const TextStyle(color: Color(0xFF71847D), fontSize: 11))),
          Expanded(
              flex: 3,
              child: Text(row.$3,
                  style:
                      const TextStyle(color: Color(0xFF71847D), fontSize: 11))),
          Expanded(
              flex: 3,
              child: Text(row.$4,
                  style: TextStyle(
                      color: row.$5
                          ? const Color(0xFF0D7A5F)
                          : const Color(0xFFD17A3A),
                      fontSize: 12,
                      fontWeight: FontWeight.w800))),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: row.$5
                      ? const Color(0xFFEAF5F0)
                      : const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(row.$5 ? 'Masuk' : 'Keluar',
                    style: TextStyle(
                        color: row.$5
                            ? const Color(0xFF0D7A5F)
                            : const Color(0xFFC66E32),
                        fontSize: 9,
                        fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activities = state.isConnected
        ? state.activities
            .map(
              (item) => (
                item['name']?.toString() ?? 'Kegiatan',
                item['start_at']?.toString() ?? '',
                item['responsible_person']?.toString() ?? 'Belum ada PJ',
                'Kegiatan',
                item['is_published'] == true,
              ),
            )
            .toList()
        : <(String, String, String, String, bool)>[];
    return _ModulePage(
      title: 'Kegiatan & Jadwal',
      addLabel: 'Tambah Kegiatan',
      onAdd: state.isAuthenticated
          ? () => showDialog<void>(
                context: context,
                builder: (_) => const _SimpleEntryDialog(
                    title: 'Tambah Kegiatan',
                    fields: ['Nama kegiatan', 'Tanggal', 'Penanggung jawab']),
              )
          : null,
      children: [
        for (final item in activities)
          _DataCard(
            icon: Icons.event_note_rounded,
            title: item.$1,
            subtitle: item.$2,
            meta: item.$3,
            category: item.$4,
            status: item.$5 ? 'Terlaksana' : 'Belum ada PJ',
            statusPositive: item.$5,
          ),
      ],
    );
  }
}

class DonationPage extends StatelessWidget {
  const DonationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final donations = state.isConnected
        ? state.donations
            .map(
              (item) => (
                item['donor_label']?.toString() ??
                    (item['is_anonymous'] == true
                        ? 'Hamba Allah'
                        : item['donor_name']?.toString() ?? 'Donatur'),
                _donationDescription(item),
                _donationTypeLabel(item['donation_type']?.toString()),
                _donationValue(item),
                item['id'] as int,
                item['status']?.toString() ?? 'ACTIVE',
              ),
            )
            .toList()
        : <(String, String, String, String, int, String)>[];
    return _ModulePage(
      title: 'Donasi',
      addLabel: state.isAuthenticated ? 'Catat Donasi' : 'Donasi',
      onAdd: () => showDialog<void>(
        context: context,
        builder: (_) => state.isAuthenticated
            ? const _DonationEntryDialog()
            : const _DonationEntryDialog(isPublic: true),
      ),
      children: [
        for (final item in donations)
          _DataCard(
            icon: Icons.volunteer_activism_rounded,
            title: item.$1,
            subtitle: item.$2,
            meta: item.$4,
            category: item.$3,
            status: item.$6 == 'ACTIVE' ? 'Terverifikasi' : 'Dibatalkan',
            statusPositive: item.$6 == 'ACTIVE',
            actions: state.isConnected &&
                    state.role == 'TAKMIR' &&
                    item.$5 > 0 &&
                    item.$6 == 'ACTIVE'
                ? [
                    IconButton(
                      tooltip: 'Batalkan donasi',
                      onPressed: () => _cancelTransaction(
                        context,
                        state,
                        'donations',
                        item.$5,
                      ),
                      icon: const Icon(Icons.cancel_outlined),
                      color: const Color(0xFFC66E32),
                    ),
                  ]
                : const [],
          ),
      ],
    );
  }
}

String _donationDescription(Map<String, dynamic> donation) {
  final description = donation['description']?.toString() ?? 'Donasi';
  final method = donation['payment_method']?.toString();
  if (method == null || method.isEmpty) return description;
  return '$description · ${_paymentMethodLabel(method)}';
}

String _donationTypeLabel(String? type) => switch (type) {
      'MONEY' => 'Uang',
      'GOODS' => 'Barang',
      'SERVICE' => 'Jasa',
      'FOOD' => 'Makanan',
      _ => 'Donasi',
    };

String _paymentMethodLabel(String method) => switch (method) {
      'CASH' => 'Tunai',
      'TRANSFER' => 'Transfer',
      'QRIS' => 'QRIS',
      _ => method,
    };

String _donationValue(Map<String, dynamic> donation) {
  if (donation['donation_type'] == 'FOOD') {
    return '${donation['portion_count'] ?? 0} porsi';
  }
  final rawAmount = donation['donation_type'] == 'MONEY'
      ? donation['amount']
      : donation['estimated_value'];
  return _formatRupiah(num.tryParse(rawAmount?.toString() ?? '') ?? 0);
}

class _DonationEntryDialog extends StatefulWidget {
  const _DonationEntryDialog({this.isPublic = false});

  final bool isPublic;

  @override
  State<_DonationEntryDialog> createState() => _DonationEntryDialogState();
}

class _DonationEntryDialogState extends State<_DonationEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _donorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _estimatedValueController = TextEditingController();
  final _portionCountController = TextEditingController();
  String _donationType = 'MONEY';
  String _paymentMethod = 'CASH';
  int? _activityId;
  DateTime _donatedAt = DateTime.now();
  bool _saving = false;
  Uint8List? _proofBytes;
  String? _proofName;
  final _picker = ImagePicker();

  @override
  void dispose() {
    _donorController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    _estimatedValueController.dispose();
    _portionCountController.dispose();
    super.dispose();
  }

  String _dateText() => '${_donatedAt.year.toString().padLeft(4, '0')}-'
      '${_donatedAt.month.toString().padLeft(2, '0')}-'
      '${_donatedAt.day.toString().padLeft(2, '0')}';

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _donatedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _donatedAt = date);
  }

  Future<void> _pickImage({required bool qris}) async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final bytes = await image.readAsBytes();
    if (qris) {
      final state = context.read<AppState>();
      setState(() => _saving = true);
      final saved = await state.updateQrisImage(bytes, image.name);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(saved ? 'QRIS diperbarui.' : 'QRIS gagal diperbarui.')),
      );
    } else {
      setState(() {
        _proofBytes = bytes;
        _proofName = image.name;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    if (widget.isPublic && _donationType == 'MONEY') {
      if (state.mosqueProfile?['qris_image'] == null ||
          state.mosqueProfile?['qris_image'].toString().isEmpty == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QRIS masjid belum tersedia.')),
        );
        return;
      }
      if (_proofBytes == null || _proofName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unggah gambar bukti pembayaran.')),
        );
        return;
      }
    }
    final donorName = _donorController.text.trim();
    final isMoney = _donationType == 'MONEY';
    final isValuableItem =
        _donationType == 'GOODS' || _donationType == 'SERVICE';
    final data = <String, dynamic>{
      'donor_name': donorName,
      'is_anonymous': donorName.isEmpty,
      'donation_type': _donationType,
      'amount': isMoney ? int.parse(_amountController.text.trim()) : 0,
      'estimated_value':
          isValuableItem ? int.parse(_estimatedValueController.text.trim()) : 0,
      'description': _descriptionController.text.trim(),
      'payment_method':
          isMoney ? (widget.isPublic ? 'QRIS' : _paymentMethod) : '',
      'portion_count': _donationType == 'FOOD'
          ? int.parse(_portionCountController.text.trim())
          : null,
      'activity': _activityId,
      'donated_at': _dateText(),
    };

    setState(() => _saving = true);
    final confirmationData = {
      'sender_name': donorName,
      'reference_code': '',
      'amount': data['amount'],
      'donation_type': data['donation_type'],
      'estimated_value': data['estimated_value'],
      'description': data['description'],
      'payment_method': data['payment_method'],
      'portion_count': data['portion_count'],
      'activity': data['activity'],
      'transfer_date': data['donated_at'],
    };
    final saved = widget.isPublic && isMoney
        ? await state.submitPublicMoneyDonation(
            confirmationData,
            _proofBytes ?? Uint8List(0),
            _proofName ?? '',
          )
        : widget.isPublic
            ? await state.createConfirmation(confirmationData)
            : await state.createDonation(data);
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isPublic
              ? 'Donasi terkirim dan menunggu peninjauan Takmir.'
              : 'Donasi terverifikasi dan tersimpan.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'Donasi gagal disimpan.')),
      );
    }
  }

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi.';
    return null;
  }

  String? _positiveNumber(String? value, String label) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number <= 0) return '$label harus lebih dari nol.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final activities = appState.activities;
    final profile = appState.mosqueProfile;
    final rawQris = profile?['qris_image']?.toString() ?? '';
    final qrisUrl = rawQris.isEmpty
        ? null
        : Uri.parse(appState.api.baseUrl).resolve(rawQris).toString();
    return AlertDialog(
      title: Text(widget.isPublic ? 'Kirim Donasi' : 'Catat Donasi'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _donationType,
                  decoration: const InputDecoration(
                    labelText: 'Jenis donasi',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'MONEY', child: Text('Uang')),
                    DropdownMenuItem(value: 'GOODS', child: Text('Barang')),
                    DropdownMenuItem(value: 'SERVICE', child: Text('Jasa')),
                    DropdownMenuItem(value: 'FOOD', child: Text('Makanan')),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _donationType = value);
                          }
                        },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _donorController,
                  decoration: const InputDecoration(
                    labelText: 'Nama donatur (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _activityId ?? -1,
                  decoration: const InputDecoration(
                    labelText: 'Kegiatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: -1,
                      child: Text('Tanpa kegiatan'),
                    ),
                    for (final activity in activities)
                      DropdownMenuItem<int>(
                        value: activity['id'] as int,
                        child: Text(activity['name']?.toString() ?? 'Kegiatan'),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(
                          () => _activityId = value == -1 ? null : value),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _saving ? null : _chooseDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal donasi',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_month_rounded),
                    ),
                    child: Text(_dateText()),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => _requiredText(value, 'Keterangan'),
                ),
                if (_donationType == 'MONEY') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal (Rp)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _positiveNumber(value, 'Nominal'),
                  ),
                  const SizedBox(height: 12),
                  if (widget.isPublic) ...[
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Metode pembayaran',
                        border: OutlineInputBorder(),
                      ),
                      child: const Text('QRIS'),
                    ),
                    const SizedBox(height: 12),
                    if (qrisUrl != null)
                      Container(
                        constraints: const BoxConstraints(maxHeight: 220),
                        alignment: Alignment.center,
                        child: Image.network(qrisUrl, fit: BoxFit.contain),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('QRIS masjid belum diunggah oleh Takmir.'),
                      ),
                    if (_proofBytes != null) ...[
                      const SizedBox(height: 10),
                      Image.memory(_proofBytes!, height: 120),
                      Text(_proofName ?? 'Bukti pembayaran'),
                    ],
                    OutlinedButton.icon(
                      onPressed: _saving ? null : () => _pickImage(qris: false),
                      icon: const Icon(Icons.upload_file_rounded),
                      label: Text(_proofName ?? 'Unggah bukti pembayaran *'),
                    ),
                    if (!appState.isAuthenticated && qrisUrl == null)
                      const Text(
                          'Pembayaran uang belum dapat dikirim tanpa QRIS.'),
                  ] else ...[
                    DropdownButtonFormField<String>(
                      value: _paymentMethod,
                      decoration: const InputDecoration(
                        labelText: 'Metode pembayaran',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'CASH', child: Text('Tunai')),
                        DropdownMenuItem(
                            value: 'TRANSFER', child: Text('Transfer')),
                        DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _paymentMethod = value);
                              }
                            },
                    ),
                    if (appState.role == 'TAKMIR')
                      TextButton.icon(
                        onPressed:
                            _saving ? null : () => _pickImage(qris: true),
                        icon: const Icon(Icons.qr_code_2),
                        label: const Text('Atur gambar QRIS publik'),
                      ),
                  ],
                  if (widget.isPublic &&
                      _donationType == 'MONEY' &&
                      _proofBytes == null)
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text('Bukti pembayaran wajib berupa gambar.'),
                      ),
                    ),
                ] else if (_donationType == 'GOODS' ||
                    _donationType == 'SERVICE') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _estimatedValueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nilai taksiran (Rp)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _positiveNumber(value, 'Nilai taksiran'),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _portionCountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah porsi',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _positiveNumber(value, 'Jumlah porsi'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.isPublic ? 'Kirim' : 'Simpan'),
        ),
      ],
    );
  }
}

class ExpensePage extends StatelessWidget {
  const ExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final expenses = state.isConnected
        ? state.expenses
            .map(
              (item) => (
                item['description']?.toString() ?? 'Pengeluaran',
                item['category']?.toString() ?? 'Operasional',
                item['spent_at']?.toString() ?? '',
                _formatRupiah(
                  num.tryParse(item['amount']?.toString() ?? '') ?? 0,
                ),
                item['id'] as int,
                item['status']?.toString() ?? 'ACTIVE',
              ),
            )
            .toList()
        : <(String, String, String, String, int, String)>[];
    return _ModulePage(
      title: 'Pengeluaran',
      addLabel: 'Catat Pengeluaran',
      onAdd: null,
      children: [
        for (final item in expenses)
          _DataCard(
            icon: Icons.receipt_long_rounded,
            title: item.$1,
            subtitle: item.$3,
            meta: item.$2,
            category: item.$2,
            status: item.$6 == 'ACTIVE' ? 'Aktif' : 'Dibatalkan',
            statusPositive: item.$6 == 'ACTIVE',
            actions: state.isConnected &&
                    state.role == 'TAKMIR' &&
                    item.$5 > 0 &&
                    item.$6 == 'ACTIVE'
                ? [
                    IconButton(
                      tooltip: 'Batalkan pengeluaran',
                      onPressed: () => _cancelTransaction(
                        context,
                        state,
                        'expenses',
                        item.$5,
                      ),
                      icon: const Icon(Icons.cancel_outlined),
                      color: const Color(0xFFC66E32),
                    ),
                  ]
                : const [],
          ),
      ],
    );
  }
}

class CashPage extends StatelessWidget {
  const CashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final balance = num.tryParse(
          state.cashAccount?['balance']?.toString() ?? '',
        ) ??
        0;
    return _ModulePage(
      title: 'Kas Masjid',
      addLabel: '',
      onAdd: null,
      children: [
        if (state.isConnected)
          _DataCard(
            icon: Icons.account_balance_wallet_rounded,
            title: state.cashAccount?['name']?.toString() ?? 'Kas Utama',
            subtitle: 'Saldo saat ini',
            meta: _formatRupiah(balance),
            category: 'Saldo',
            status: 'Aktif',
            statusPositive: true,
          )
        else
          const ListTile(title: Text('Backend belum terhubung.')),
        const SizedBox(height: 12),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Mutasi kas terbaru',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        for (final movement in state.cashMovements)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              movement['direction'] == 'IN'
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded,
              color: movement['direction'] == 'IN'
                  ? const Color(0xFF0D7A5F)
                  : const Color(0xFFE18A42),
            ),
            title: Text(
                movement['direction'] == 'IN' ? 'Kas masuk' : 'Kas keluar'),
            subtitle: Text(movement['created_at']?.toString() ?? ''),
            trailing: Text(
              _formatRupiah(
                num.tryParse(movement['amount']?.toString() ?? '') ?? 0,
              ),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        if (state.isConnected && state.cashMovements.isEmpty)
          const ListTile(title: Text('Belum ada mutasi kas.')),
      ],
    );
  }
}

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final reports = state.isConnected
        ? state.reports
            .map(
              (item) => (
                item['title']?.toString() ?? 'Laporan',
                _formatRupiah(
                  (num.tryParse(item['total_income']?.toString() ?? '') ?? 0) -
                      (num.tryParse(item['total_expense']?.toString() ?? '') ??
                          0),
                ),
                item['status']?.toString() ?? 'DRAFT',
                item['id'] as int,
              ),
            )
            .toList()
        : <(String, String, String, int)>[];
    return _ModulePage(
      title: 'Laporan Keuangan',
      addLabel: 'Susun Laporan',
      onAdd: state.isAuthenticated
          ? () => showDialog<void>(
                context: context,
                builder: (_) => const _SimpleEntryDialog(
                  title: 'Susun Laporan',
                  fields: [
                    'Judul laporan',
                    'Periode mulai',
                    'Periode akhir',
                    'Catatan'
                  ],
                ),
              )
          : null,
      children: [
        for (final item in reports)
          _DataCard(
            icon: Icons.description_rounded,
            title: item.$1,
            subtitle: 'Surplus/defisit',
            meta: item.$2,
            category: item.$3,
            status: item.$3 == 'PUBLISHED'
                ? 'Dipublikasikan'
                : item.$3 == 'APPROVED'
                    ? 'Disetujui'
                    : 'Draft',
            statusPositive: item.$3 == 'PUBLISHED',
            actions: state.isConnected &&
                    state.role == 'TAKMIR' &&
                    item.$3 == 'DRAFT'
                ? [
                    IconButton(
                      tooltip: 'Setujui laporan',
                      onPressed: () =>
                          _transitionReport(context, state, item.$4, false),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      color: const Color(0xFF0D7A5F),
                    ),
                  ]
                : state.isConnected &&
                        state.role == 'TAKMIR' &&
                        item.$3 == 'APPROVED'
                    ? [
                        IconButton(
                          tooltip: 'Publikasikan laporan',
                          onPressed: () =>
                              _transitionReport(context, state, item.$4, true),
                          icon: const Icon(Icons.public_rounded),
                          color: const Color(0xFF0D7A5F),
                        ),
                      ]
                    : const [],
          ),
      ],
    );
  }
}

class ConfirmationPage extends StatelessWidget {
  const ConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final confirmations = state.isConnected
        ? state.confirmations
            .map(
              (item) => (
                item['sender_name']?.toString() ?? 'Pengirim',
                item['reference_code']?.toString() ?? '',
                '${_donationTypeLabel(item['donation_type']?.toString())} · ${item['description']?.toString().isNotEmpty == true ? item['description'] : item['reference_code']}',
                _donationValue(item),
                item['status']?.toString() ?? 'PENDING',
                item['id'] as int,
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList()
        : <(
            String,
            String,
            String,
            String,
            String,
            int,
            Map<String, dynamic>
          )>[];
    return _ModulePage(
      title: 'Konfirmasi Donasi',
      addLabel: 'Input Konfirmasi',
      onAdd: () => showDialog<void>(
        context: context,
        builder: (_) => const _SimpleEntryDialog(
          title: 'Konfirmasi Transfer',
          fields: [
            'Nama pengirim',
            'Kode referensi',
            'Jumlah transfer',
            'Tanggal transfer',
          ],
        ),
      ),
      children: [
        for (final item in confirmations)
          _DataCard(
            icon: Icons.fact_check_rounded,
            title: item.$1.isEmpty ? 'Hamba Allah' : item.$1,
            subtitle: item.$3,
            meta: item.$4,
            category: item.$2,
            status: item.$5,
            statusPositive: item.$5 == 'VERIFIED',
            onTap: () => _showConfirmationDetails(
              context,
              state,
              item.$7,
            ),
          ),
      ],
    );
  }
}

Future<void> _showConfirmationDetails(
  BuildContext context,
  AppState state,
  Map<String, dynamic> confirmation,
) async {
  final rawProof = confirmation['proof']?.toString() ?? '';
  final proofUrl = rawProof.isEmpty
      ? null
      : Uri.parse(state.api.baseUrl).resolve(rawProof).toString();
  final pending = confirmation['status']?.toString() == 'PENDING';
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Rincian Donasi'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _confirmationDetail(
                  'Nama donatur',
                  confirmation['sender_name']?.toString().trim().isNotEmpty ==
                          true
                      ? confirmation['sender_name'].toString()
                      : 'Hamba Allah'),
              _confirmationDetail('Kode referensi',
                  confirmation['reference_code']?.toString() ?? '-'),
              _confirmationDetail(
                'Jenis donasi',
                _donationTypeLabel(confirmation['donation_type']?.toString()),
              ),
              _confirmationDetail(
                  'Nominal/nilai', _donationValue(confirmation)),
              _confirmationDetail('Metode pembayaran',
                  confirmation['payment_method']?.toString() ?? '-'),
              _confirmationDetail('Tanggal donasi',
                  confirmation['transfer_date']?.toString() ?? '-'),
              _confirmationDetail(
                  'Keterangan',
                  confirmation['description']?.toString().isNotEmpty == true
                      ? confirmation['description'].toString()
                      : '-'),
              const SizedBox(height: 12),
              const Text('Bukti pembayaran',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (proofUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    proofUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Text(
                      'Gambar bukti tidak dapat dimuat.',
                    ),
                  ),
                )
              else
                const Text('Tidak ada gambar bukti yang dilampirkan.'),
              if (pending) ...[
                const SizedBox(height: 12),
                const Text('Periksa rincian dan bukti sebelum menyetujui.'),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Tutup'),
        ),
        if (pending && state.isAuthenticated) ...[
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _reviewConfirmation(
                context,
                state,
                confirmation['id'] as int,
                approve: false,
              );
            },
            child: const Text('Tolak'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _reviewConfirmation(
                context,
                state,
                confirmation['id'] as int,
                approve: true,
              );
            },
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Setujui'),
          ),
        ],
      ],
    ),
  );
}

Widget _confirmationDetail(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child:
                Text(label, style: const TextStyle(color: Color(0xFF84958E))),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

Future<void> _reviewConfirmation(
  BuildContext context,
  AppState state,
  int id, {
  required bool approve,
}) async {
  String reason = '';
  if (!approve) {
    final controller = TextEditingController();
    reason = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Alasan penolakan'),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Alasan',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                ),
                child: const Text('Tolak'),
              ),
            ],
          ),
        ) ??
        '';
    controller.dispose();
    if (reason.isEmpty) return;
  }
  final success = await state.reviewConfirmation(
    id,
    approve: approve,
    reason: reason,
  );
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        success
            ? (approve ? 'Donasi diverifikasi.' : 'Konfirmasi ditolak.')
            : (state.errorMessage ?? 'Aksi gagal diproses.'),
      ),
    ),
  );
}

Future<void> _cancelTransaction(
  BuildContext context,
  AppState state,
  String domain,
  int id,
) async {
  final controller = TextEditingController();
  final reason = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Batalkan transaksi'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Alasan pembatalan',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Kembali'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                controller.text.trim(),
              ),
              child: const Text('Batalkan'),
            ),
          ],
        ),
      ) ??
      '';
  controller.dispose();
  if (reason.isEmpty) return;
  final success = await state.cancelTransaction(domain, id, reason);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        success
            ? 'Transaksi dibatalkan dan mutasi kas dikoreksi.'
            : (state.errorMessage ?? 'Transaksi gagal dibatalkan.'),
      ),
    ),
  );
}

String _formatRupiah(num value) {
  final digits = value.round().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp $grouped';
}

Future<void> _transitionReport(
  BuildContext context,
  AppState state,
  int id,
  bool publish,
) async {
  final success = await state.transitionReport(id, publish: publish);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        success
            ? (publish ? 'Laporan dipublikasikan.' : 'Laporan disetujui.')
            : (state.errorMessage ?? 'Aksi gagal diproses.'),
      ),
    ),
  );
}

class ApiConnectionDialog extends StatefulWidget {
  const ApiConnectionDialog({super.key});

  @override
  State<ApiConnectionDialog> createState() => _ApiConnectionDialogState();
}

class _ApiConnectionDialogState extends State<ApiConnectionDialog> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) => AlertDialog(
        title: const Text('Koneksi & Akun'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    state.isConnected
                        ? Icons.check_circle_rounded
                        : Icons.error_rounded,
                    color: state.isConnected
                        ? const Color(0xFF0D7A5F)
                        : const Color(0xFFC66E32),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.isConnected
                          ? 'Backend terhubung'
                          : 'Backend belum terhubung',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: state.refreshConnection,
                    child: const Text('Periksa'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'API: ${state.api.baseUrl}',
                style: const TextStyle(color: Color(0xFF71847D), fontSize: 12),
              ),
              const SizedBox(height: 16),
              if (state.isAuthenticated)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await state.logout();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        if (state.errorMessage != null) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(state.errorMessage!)),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Keluar'),
                  ),
                )
              else ...[
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
          if (!state.isAuthenticated)
            ElevatedButton(
              onPressed: state.isLoading
                  ? null
                  : () async {
                      final success = await state.login(
                        usernameController.text.trim(),
                        passwordController.text,
                      );
                      if (success && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D7A5F),
                foregroundColor: Colors.white,
              ),
              child: state.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Masuk'),
            ),
        ],
      ),
    );
  }
}

class _ModulePage extends StatelessWidget {
  const _ModulePage({
    required this.title,
    required this.addLabel,
    required this.onAdd,
    required this.children,
  });

  final String title;
  final String addLabel;
  final VoidCallback? onAdd;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 760;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                      color: Color(0xFF18352D),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    )),
              ),
              if (onAdd != null)
                ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(isMobile ? 'Tambah' : addLabel),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D7A5F),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: EdgeInsets.all(isMobile ? 10 : 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5EBE8)),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _DataCard extends StatelessWidget {
  const _DataCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.category,
    required this.status,
    required this.statusPositive,
    this.actions = const [],
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String meta;
  final String category;
  final String status;
  final bool statusPositive;
  final List<Widget> actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 760;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFCFDFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE9EFEC)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: statusPositive
                    ? const Color(0xFFEAF5F0)
                    : const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                icon,
                color: statusPositive
                    ? const Color(0xFF0D7A5F)
                    : const Color(0xFFC66E32),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        color: Color(0xFF26342F),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 4),
                  Text('$subtitle  •  $category',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF84958E),
                        fontSize: 11,
                      )),
                ],
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 10),
              SizedBox(
                width: 130,
                child: Text(meta,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Color(0xFF667A72),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ],
            const SizedBox(width: 10),
            Container(
              constraints: const BoxConstraints(maxWidth: 118),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: statusPositive
                    ? const Color(0xFFEAF5F0)
                    : const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: statusPositive
                      ? const Color(0xFF0D7A5F)
                      : const Color(0xFFC66E32),
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

class _SimpleEntryDialog extends StatefulWidget {
  const _SimpleEntryDialog({
    required this.title,
    required this.fields,
  });

  final String title;
  final List<String> fields;

  @override
  State<_SimpleEntryDialog> createState() => _SimpleEntryDialogState();
}

class _SimpleEntryDialogState extends State<_SimpleEntryDialog> {
  late final Map<String, TextEditingController> _controllers;
  final Map<String, DateTime> _dates = {};
  String _donationType = 'MONEY';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final field in widget.fields) field: TextEditingController(),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _value(String field) => _controllers[field]?.text.trim() ?? '';

  String _date(DateTime value) => '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  Future<bool> _performSave(Future<bool> Function() save) async {
    setState(() => _saving = true);
    try {
      return await save();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    bool saved;

    switch (widget.title) {
      case 'Tambah Kegiatan':
        final date = _dates['Tanggal'];
        if (_value('Nama kegiatan').isEmpty || date == null) {
          _showMessage('Nama kegiatan dan tanggal wajib diisi.');
          return;
        }
        saved = await _performSave(() => state.createActivity({
              'name': _value('Nama kegiatan'),
              'start_at': '${_date(date)}T09:00:00+07:00',
              'responsible_person': _value('Penanggung jawab'),
              'is_published': true,
            }));
      case 'Catat Donasi':
        final amount = int.tryParse(_value('Jumlah/nilai'));
        if (amount == null || amount <= 0) {
          _showMessage(
              'Jumlah/nilai harus berupa bilangan bulat lebih dari nol.');
          return;
        }
        saved = await _performSave(() => state.createDonation({
              'donor_name': _value('Nama donatur'),
              'is_anonymous': _value('Nama donatur').isEmpty,
              'donation_type': _donationType,
              'amount': _donationType == 'MONEY' ? amount : 0,
              'estimated_value': _donationType == 'MONEY' ? 0 : amount,
              'description': 'Donasi $_donationType',
              'donated_at': _date(DateTime.now()),
            }));
      case 'Catat Pengeluaran':
        final amount = int.tryParse(_value('Jumlah'));
        if (_value('Keterangan').isEmpty ||
            amount == null ||
            amount <= 0 ||
            _dates['Tanggal'] == null) {
          _showMessage('Lengkapi keterangan, jumlah bulat, dan tanggal.');
          return;
        }
        saved = await _performSave(() => state.createExpense({
              'description': _value('Keterangan'),
              'category': _value('Kategori'),
              'amount': amount,
              'spent_at': _date(_dates['Tanggal']!),
            }));
      case 'Konfirmasi Transfer':
        final amount = int.tryParse(_value('Jumlah transfer'));
        final transferDate = _dates['Tanggal transfer'];
        if (_value('Nama pengirim').isEmpty ||
            _value('Kode referensi').isEmpty ||
            amount == null ||
            amount <= 0 ||
            transferDate == null) {
          _showMessage(
              'Lengkapi data dan jumlah transfer berupa bilangan bulat.');
          return;
        }
        saved = await _performSave(() => state.createConfirmation({
              'sender_name': _value('Nama pengirim'),
              'reference_code': _value('Kode referensi'),
              'amount': amount,
              'transfer_date': _date(transferDate),
            }));
      case 'Susun Laporan':
        final start = _dates['Periode mulai'];
        final end = _dates['Periode akhir'];
        if (_value('Judul laporan').isEmpty || start == null || end == null) {
          _showMessage('Lengkapi judul serta tanggal awal dan akhir laporan.');
          return;
        }
        if (start.isAfter(end)) {
          _showMessage('Periode akhir tidak boleh sebelum periode mulai.');
          return;
        }
        saved = await _performSave(() => state.createReport({
              'title': _value('Judul laporan'),
              'period_start': _date(start),
              'period_end': _date(end),
              'notes': _value('Catatan'),
            }));
      default:
        _showMessage('Form ini belum terhubung ke layanan penyimpanan.');
        return;
    }

    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.title == 'Konfirmasi Transfer'
              ? 'Konfirmasi donasi terkirim untuk ditinjau.'
              : 'Data berhasil disimpan.'),
        ),
      );
    } else {
      _showMessage(state.errorMessage ?? 'Data gagal disimpan.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _isDateField(String field) {
    final label = field.toLowerCase();
    return label.contains('tanggal') || label.startsWith('periode');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title,
          style: const TextStyle(
            color: Color(0xFF18352D),
            fontWeight: FontWeight.w800,
          )),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final field in widget.fields) ...[
                if (_isDateField(field))
                  _DatePickerInput(
                    key: ValueKey(field),
                    label: field,
                    onChanged: (date) => _dates[field] = date,
                  )
                else if (widget.title == 'Catat Donasi' &&
                    field == 'Jenis donasi')
                  DropdownButtonFormField<String>(
                    value: _donationType,
                    decoration: InputDecoration(
                      labelText: field,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'MONEY', child: Text('Uang')),
                      DropdownMenuItem(value: 'GOODS', child: Text('Barang')),
                      DropdownMenuItem(value: 'SERVICE', child: Text('Jasa')),
                      DropdownMenuItem(value: 'FOOD', child: Text('Makanan')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _donationType = value);
                      }
                    },
                  )
                else
                  TextField(
                    controller: _controllers[field],
                    key: widget.title == 'Catat Donasi' &&
                            field.toLowerCase().contains('jumlah')
                        ? const Key('donation-amount-input')
                        : null,
                    keyboardType: field.toLowerCase().contains('jumlah') ||
                            field.toLowerCase().contains('nilai')
                        ? TextInputType.number
                        : null,
                    inputFormatters: widget.title == 'Catat Donasi' &&
                            field.toLowerCase().contains('jumlah')
                        ? [FilteringTextInputFormatter.digitsOnly]
                        : null,
                    decoration: InputDecoration(
                      labelText: widget.title == 'Catat Donasi' &&
                              field.toLowerCase() == 'nama donatur'
                          ? '$field (opsional)'
                          : field,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D7A5F),
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

class _DatePickerInput extends StatefulWidget {
  const _DatePickerInput({
    super.key,
    required this.label,
    required this.onChanged,
  });

  final String label;
  final ValueChanged<DateTime> onChanged;

  @override
  State<_DatePickerInput> createState() => _DatePickerInputState();
}

class _DatePickerInputState extends State<_DatePickerInput> {
  final controller = TextEditingController();
  DateTime? selectedDate;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        selectedDate = date;
        controller.text = _formatDate(date);
      });
      widget.onChanged(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('activity-date-picker'),
      readOnly: true,
      controller: controller,
      onTap: _selectDate,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: 'Pilih tanggal',
        suffixIcon: const Icon(Icons.calendar_today_rounded),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
