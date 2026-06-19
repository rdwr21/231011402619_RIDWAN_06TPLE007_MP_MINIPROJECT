import 'booth_model.dart';

/// Merepresentasikan satu baris pada tabel `vouchers`, yaitu status
/// voucher milik satu peserta untuk setiap booth.
///
/// Nilai `1` berarti voucher tersedia (belum dipakai), `0` berarti
/// voucher sudah digunakan.
class VoucherModel {
  final String userName;
  final int gultik;
  final int sateAyam;
  final int siomay;
  final int esJeruk;
  final int esKelapa;
  final int coffeeJago;
  final int dcrepes;
  final int iceCream;

  const VoucherModel({
    required this.userName,
    this.gultik = 1,
    this.sateAyam = 1,
    this.siomay = 1,
    this.esJeruk = 1,
    this.esKelapa = 1,
    this.coffeeJago = 1,
    this.dcrepes = 1,
    this.iceCream = 1,
  });

  factory VoucherModel.fromMap(Map<String, dynamic> map) {
    return VoucherModel(
      userName: map['user_name'] as String,
      gultik: map['gultik'] as int,
      sateAyam: map['sate_ayam'] as int,
      siomay: map['siomay'] as int,
      esJeruk: map['es_jeruk'] as int,
      esKelapa: map['es_kelapa'] as int,
      coffeeJago: map['coffee_jago'] as int,
      dcrepes: map['dcrepes'] as int,
      iceCream: map['ice_cream'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_name': userName,
      'gultik': gultik,
      'sate_ayam': sateAyam,
      'siomay': siomay,
      'es_jeruk': esJeruk,
      'es_kelapa': esKelapa,
      'coffee_jago': coffeeJago,
      'dcrepes': dcrepes,
      'ice_cream': iceCream,
    };
  }

  /// Map booth_id -> status (1 tersedia, 0 terpakai).
  Map<String, int> get statusByBoothId => {
        'gultik': gultik,
        'sate_ayam': sateAyam,
        'siomay': siomay,
        'es_jeruk': esJeruk,
        'es_kelapa': esKelapa,
        'coffee_jago': coffeeJago,
        'dcrepes': dcrepes,
        'ice_cream': iceCream,
      };

  bool isAvailable(String boothId) => (statusByBoothId[boothId] ?? 0) == 1;

  int get totalAvailable => statusByBoothId.values.where((v) => v == 1).length;

  int get totalBooth => kBoothCatalog.length;

  /// Membuat copy [VoucherModel] dengan status satu booth diubah.
  /// Berguna untuk update state secara optimis di UI bila diperlukan.
  VoucherModel copyWithBoothStatus(String boothId, int value) {
    final map = Map<String, int>.from(statusByBoothId);
    if (!map.containsKey(boothId)) return this;
    map[boothId] = value;

    return VoucherModel(
      userName: userName,
      gultik: map['gultik']!,
      sateAyam: map['sate_ayam']!,
      siomay: map['siomay']!,
      esJeruk: map['es_jeruk']!,
      esKelapa: map['es_kelapa']!,
      coffeeJago: map['coffee_jago']!,
      dcrepes: map['dcrepes']!,
      iceCream: map['ice_cream']!,
    );
  }
}
