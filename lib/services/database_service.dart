import '../models/booth_model.dart';
import '../models/claim_model.dart';
import '../models/user_model.dart';
import '../models/voucher_model.dart';

/// Service terpusat untuk semua operasi database pada aplikasi.
///
/// Menggunakan pola singleton dan mock data untuk web compatibility.
/// Untuk native platforms, database dapat diimplementasikan dengan sqflite.
class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  // Mock data untuk web
  late List<UserModel> _mockUsers;
  late List<BoothModel> _mockBooths;
  late Map<String, VoucherModel> _mockVouchers;
  late List<ClaimModel> _mockClaims;
  bool _mockInitialized = false;

  Future<void> _initMockData() async {
    if (_mockInitialized) return;
    
    // Initialize mock booths
    _mockBooths = List.from(kBoothCatalog);
    
    // Initialize mock users
    const seedNames = [
      'Andi Saputra',
      'Budi Santoso',
      'Citra Lestari',
      'Dewi Anggraini',
      'Eka Pratama',
      'Fajar Nugroho',
    ];
    
    _mockUsers = [
      for (final name in seedNames) UserModel(name: name, role: 'peserta'),
      UserModel(name: 'Administrator', role: 'admin'),
    ];
    
    // Initialize mock vouchers
    _mockVouchers = {};
    for (final user in _mockUsers) {
      _mockVouchers[user.name] = VoucherModel(userName: user.name);
    }
    
    // Initialize mock claims
    _mockClaims = [];
    
    _mockInitialized = true;
  }

  // ---------------- USERS ----------------

  Future<List<UserModel>> getAllUsers() async {
    await _initMockData();
    return _mockUsers;
  }

  Future<List<UserModel>> getParticipants() async {
    await _initMockData();
    return _mockUsers.where((u) => !u.isAdmin).toList();
  }

  Future<UserModel?> getUserByName(String name) async {
    await _initMockData();
    try {
      return _mockUsers.firstWhere((u) => u.name == name);
    } catch (_) {
      return null;
    }
  }

  // ---------------- BOOTHS ----------------

  Future<List<BoothModel>> getAllBooths() async {
    await _initMockData();
    return _mockBooths;
  }

  Future<BoothModel?> getBoothById(String id) async {
    await _initMockData();
    try {
      return _mockBooths.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  // ---------------- VOUCHERS ----------------

  /// Mengambil voucher milik [userName]. Jika belum ada baris voucher
  /// untuk peserta tersebut (misal data lama / user baru), baris baru
  /// dengan semua status "tersedia" akan dibuat otomatis.
  Future<VoucherModel> getVoucher(String userName) async {
    await _initMockData();
    
    // Return voucher from mock data
    if (_mockVouchers.containsKey(userName)) {
      return _mockVouchers[userName]!;
    }
    
    final fresh = VoucherModel(userName: userName);
    _mockVouchers[userName] = fresh;
    return fresh;
  }

  /// Mengubah status satu kolom voucher (nama kolom = booth id),
  /// misal `updateVoucherField('Andi', 'gultik', 0)`.
  Future<void> updateVoucherField(
    String userName,
    String boothId,
    int value,
  ) async {
    await _initMockData();

    final current = _mockVouchers[userName] ?? VoucherModel(userName: userName);
    _mockVouchers[userName] = current.copyWithBoothStatus(boothId, value);
  }

  /// Mengembalikan semua status voucher peserta menjadi tersedia (1).
  /// Riwayat klaim pada tabel `claims` tetap dipertahankan sebagai
  /// jejak audit dan tidak dihapus oleh aksi reset ini.
  Future<void> resetVoucher(String userName) async {
    await _initMockData();
    _mockVouchers[userName] = VoucherModel(userName: userName);
  }

  // ---------------- CLAIMS ----------------

  Future<int> insertClaim(ClaimModel claim) async {
    await _initMockData();
    _mockClaims.add(claim);
    return _mockClaims.length;
  }

  Future<List<ClaimModel>> getClaimsByUser(String userName) async {
    await _initMockData();
    return _mockClaims.where((c) => c.userName == userName).toList();
  }

  Future<List<ClaimModel>> getAllClaims({int? limit}) async {
    await _initMockData();
    var claims = _mockClaims.toList();
    if (limit != null) {
      claims = claims.take(limit).toList();
    }
    return claims;
  }

  /// Menghitung jumlah klaim per booth, untuk statistik dashboard admin.
  /// Booth yang belum pernah diklaim tetap muncul dengan nilai 0.
  Future<Map<String, int>> getClaimCountPerBooth() async {
    await _initMockData();
    
    final result = <String, int>{
      for (final booth in _mockBooths) booth.id: 0,
    };

    for (final claim in _mockClaims) {
      result[claim.boothId] = (result[claim.boothId] ?? 0) + 1;
    }

    return result;
  }

  Future<int> getTotalParticipants() async {
    await _initMockData();
    return _mockUsers.where((u) => !u.isAdmin).length;
  }
}
