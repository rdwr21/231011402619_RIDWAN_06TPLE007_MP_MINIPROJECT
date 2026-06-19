import '../models/booth_model.dart';

/// Service kecil untuk memvalidasi & me-resolve payload QR booth.
///
/// Format QR sangat sederhana: berisi salah satu id booth, contoh:
/// "gultik", "sate_ayam", "siomay", "es_jeruk", "es_kelapa",
/// "coffee_jago", "dcrepes", atau "ice_cream".
///
/// Untuk keperluan testing tanpa QR fisik, buat QR code (misal lewat
/// generator QR online manapun) yang isinya tepat salah satu string id
/// booth di atas.
class QrService {
  QrService._();

  static String normalize(String raw) => raw.trim().toLowerCase();

  static bool isValidBoothCode(String raw) {
    final code = normalize(raw);
    return kBoothCatalog.any((booth) => booth.id == code);
  }

  /// Mengembalikan [BoothModel] yang cocok dengan payload QR, atau `null`
  /// jika payload tidak dikenali sebagai id booth yang valid.
  static BoothModel? resolveBooth(String raw) {
    final code = normalize(raw);
    final matches = kBoothCatalog.where((booth) => booth.id == code);
    return matches.isEmpty ? null : matches.first;
  }
}
