/// Exception wrapper untuk error Dio + mapping ke pesan Indonesia
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? fieldErrors;

  ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors,
  });

  @override
  String toString() => message;

  /// Mapping error DRF standar ke Bahasa Indonesia
  static String mapDrfMessage(String raw) {
    final map = {
      'This field is required.': 'Kolom ini wajib diisi.',
      'This field may not be blank.': 'Kolom ini tidak boleh kosong.',
      'Invalid token.': 'Sesi berakhir, silakan login ulang.',
      'Token is invalid or expired':
          'Sesi berakhir, silakan login ulang.',
      'Authentication credentials were not provided.':
          'Anda belum login.',
      'No active account found with the given credentials':
          'Username atau password salah.',
      'Given token not valid for any token type':
          'Sesi berakhir, silakan login ulang.',
      'Not found.': 'Data tidak ditemukan.',
      'A server error occurred.':
          'Terjadi kesalahan pada server. Coba lagi nanti.',
    };
    return map[raw] ?? raw;
  }
}