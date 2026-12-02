import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'api_client.dart';

class AppState extends ChangeNotifier {
  AppState(this.api);

  final ApiClient api;
  bool isConnected = false;
  bool isAuthenticated = false;
  bool isLoading = false;
  String? errorMessage;
  String? role;
  List<dynamic> activities = [];
  List<dynamic> donations = [];
  List<dynamic> expenses = [];
  List<dynamic> confirmations = [];
  List<dynamic> reports = [];
  List<dynamic> cashMovements = [];
  Map<String, dynamic>? cashAccount;
  Map<String, dynamic>? mosqueProfile;

  Future<void> initialize() async {
    isAuthenticated = await api.hasAccessToken();
    if (isAuthenticated) {
      try {
        role = (await api.currentUser())['role']?.toString();
      } catch (_) {
        isAuthenticated = false;
        role = null;
        await api.logout();
      }
    }
    await refreshConnection();
    await Future.wait([
      refreshActivities(),
      refreshDonations(),
      refreshExpenses(),
      refreshConfirmations(),
      refreshReports(),
      refreshCashAccount(),
      refreshMosqueProfile(),
    ]);
  }

  Future<void> refreshConnection() async {
    try {
      await api.health();
      isConnected = true;
      errorMessage = null;
    } on DioException {
      isConnected = false;
      errorMessage = 'Backend belum dapat dijangkau';
    }
    notifyListeners();
  }

  Future<void> refreshActivities() async {
    if (!isConnected) return;
    try {
      activities = await api.getList('/api/v1/activities/');
      notifyListeners();
    } on DioException {
      errorMessage = 'Kegiatan gagal dimuat dari server.';
      notifyListeners();
    }
  }

  Future<void> refreshDonations() async {
    if (!isConnected) return;
    try {
      donations = await api.getList(
        isAuthenticated ? '/api/v1/donations/' : '/api/v1/donations/public/',
      );
      notifyListeners();
    } on DioException {
      errorMessage = 'Donasi gagal dimuat dari server.';
      notifyListeners();
    }
  }

  Future<void> refreshExpenses() async {
    if (!isConnected) return;
    try {
      expenses = await api.getList(
        isAuthenticated ? '/api/v1/expenses/' : '/api/v1/expenses/public/',
      );
      notifyListeners();
    } on DioException {
      errorMessage = 'Pengeluaran gagal dimuat dari server.';
      notifyListeners();
    }
  }

  Future<void> refreshConfirmations() async {
    if (!isConnected || !isAuthenticated) return;
    try {
      confirmations = await api.getList('/api/v1/donation-confirmations/');
      notifyListeners();
    } on DioException {
      errorMessage = 'Konfirmasi donasi gagal dimuat dari server.';
      notifyListeners();
    }
  }

  Future<void> refreshReports() async {
    if (!isConnected) return;
    try {
      reports = await api.getList(
        isAuthenticated ? '/api/v1/reports/' : '/api/v1/reports/public/',
      );
      notifyListeners();
    } on DioException {
      errorMessage = 'Laporan gagal dimuat dari server.';
      notifyListeners();
    }
  }

  Future<void> refreshCashAccount() async {
    if (!isConnected) return;
    try {
      final summary = await api.getObject('/api/v1/cash/public/');
      cashAccount = Map<String, dynamic>.from(summary['account'] as Map);
      cashMovements = List<dynamic>.from(summary['movements'] as List);
      notifyListeners();
    } on DioException {
      errorMessage = 'Saldo kas gagal dimuat dari server.';
      notifyListeners();
    }
  }

  Future<void> refreshMosqueProfile() async {
    if (!isConnected) return;
    try {
      final profiles = await api.getList('/api/v1/mosque-profile/');
      mosqueProfile = profiles.isEmpty
          ? null
          : Map<String, dynamic>.from(profiles.first as Map);
      notifyListeners();
    } on DioException {
      mosqueProfile = null;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await api.login(username, password);
      role = (await api.currentUser())['role']?.toString();
      isAuthenticated = true;
      isLoading = false;
      await refreshConnection();
      await Future.wait([
        refreshActivities(),
        refreshDonations(),
        refreshExpenses(),
        refreshConfirmations(),
        refreshReports(),
        refreshCashAccount(),
        refreshMosqueProfile(),
      ]);
      notifyListeners();
      return true;
    } catch (_) {
      await api.logout();
      isAuthenticated = false;
      role = null;
      isLoading = false;
      errorMessage = 'Username atau password tidak sesuai';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final revoked = await api.logout();
    isAuthenticated = false;
    role = null;
    activities = [];
    donations = [];
    expenses = [];
    confirmations = [];
    reports = [];
    cashAccount = null;
    cashMovements = [];
    errorMessage =
        revoked ? null : 'Token lokal dihapus; pencabutan server gagal.';
    notifyListeners();
    await Future.wait([
      refreshActivities(),
      refreshDonations(),
      refreshExpenses(),
      refreshReports(),
      refreshCashAccount(),
    ]);
  }

  Future<bool> createDonation(Map<String, dynamic> data) async {
    try {
      await api.create('/api/v1/donations/', data);
      await refreshDonations();
      await refreshCashAccount();
      return true;
    } catch (_) {
      errorMessage = 'Donasi gagal disimpan';
      notifyListeners();
      return false;
    }
  }

  Future<bool> createActivity(Map<String, dynamic> data) async {
    try {
      await api.create('/api/v1/activities/', data);
      await refreshActivities();
      return true;
    } catch (_) {
      errorMessage = 'Kegiatan gagal disimpan';
      notifyListeners();
      return false;
    }
  }

  Future<bool> createExpense(Map<String, dynamic> data) async {
    try {
      await api.create('/api/v1/expenses/', data);
      await refreshExpenses();
      await refreshCashAccount();
      return true;
    } catch (_) {
      errorMessage = 'Pengeluaran gagal disimpan. Periksa saldo kas dan input.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> createConfirmation(Map<String, dynamic> data) async {
    try {
      await api.create('/api/v1/donation-confirmations/', data);
      await refreshConfirmations();
      return true;
    } catch (_) {
      errorMessage =
          'Konfirmasi gagal dikirim. Periksa data dan kode referensi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> submitPublicMoneyDonation(
    Map<String, dynamic> data,
    Uint8List proof,
    String filename,
  ) async {
    try {
      await api.upload(
        '/api/v1/donation-confirmations/',
        data,
        proof,
        filename,
      );
      return true;
    } catch (_) {
      errorMessage = 'Donasi gagal dikirim. Periksa bukti pembayaran dan data.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQrisImage(Uint8List bytes, String filename) async {
    final profile = mosqueProfile;
    if (profile == null || !isAuthenticated || role != 'TAKMIR') return false;
    try {
      await api.upload(
        '/api/v1/mosque-profile/${profile['id']}/',
        const {},
        bytes,
        filename,
        fileField: 'qris_image',
        method: 'PATCH',
      );
      await refreshMosqueProfile();
      return true;
    } catch (_) {
      errorMessage = 'Gambar QRIS gagal diperbarui.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> createReport(Map<String, dynamic> data) async {
    try {
      await api.create('/api/v1/reports/', data);
      await refreshReports();
      return true;
    } catch (_) {
      errorMessage = 'Laporan gagal disimpan.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> reviewConfirmation(
    int id, {
    required bool approve,
    String reason = '',
  }) async {
    try {
      await api.postAction(
        '/api/v1/donation-confirmations/$id/${approve ? 'approve' : 'reject'}/',
        approve ? {} : {'reason': reason},
      );
      await Future.wait(
          [refreshConfirmations(), refreshDonations(), refreshCashAccount()]);
      return true;
    } catch (_) {
      errorMessage = 'Konfirmasi gagal diproses.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> transitionReport(int id, {required bool publish}) async {
    try {
      await api.postAction(
        '/api/v1/reports/$id/${publish ? 'publish' : 'approve'}/',
        {},
      );
      await refreshReports();
      return true;
    } catch (_) {
      errorMessage = 'Perubahan laporan gagal. Periksa hak akses.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelTransaction(
    String domain,
    int id,
    String reason,
  ) async {
    try {
      await api.postAction(
        '/api/v1/$domain/$id/cancel/',
        {'reason': reason},
      );
      await Future.wait([
        if (domain == 'donations') refreshDonations(),
        if (domain == 'expenses') refreshExpenses(),
        refreshCashAccount(),
      ]);
      return true;
    } catch (_) {
      errorMessage = 'Transaksi gagal dibatalkan.';
      notifyListeners();
      return false;
    }
  }
}
