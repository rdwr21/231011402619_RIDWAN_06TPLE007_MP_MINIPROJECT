/// Merepresentasikan satu baris pada tabel `users`.
class UserModel {
  final int? id;
  final String name;
  final String role; // 'peserta' atau 'admin'

  const UserModel({
    this.id,
    required this.name,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      role: map['role'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'role': role,
    };
  }
}
