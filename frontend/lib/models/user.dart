class User {
  final int id;
  final String username;
  final String email;
  final String fullName;
  final String role; // "TAKMIR" atau "MARBOT"
  final bool isActive;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      // Prioritas full_name, jika kosong pakai first_name
      fullName: json['full_name'] as String? ?? json['first_name'] as String? ?? '',
      // Paksa selalu uppercase untuk keamanan
      role: (json['role'] as String? ?? 'MARBOT').toUpperCase(),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'full_name': fullName,
        'role': role,
        'is_active': isActive,
      };

  // Helper untuk cek role di UI & Router
  bool get isTakmir => role == 'TAKMIR';
  bool get isMarbot => role == 'MARBOT';
}