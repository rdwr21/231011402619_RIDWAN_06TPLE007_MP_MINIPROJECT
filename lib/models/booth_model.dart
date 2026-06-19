/// Merepresentasikan satu baris pada tabel `booths`.
class BoothModel {
  final String id;
  final String name;
  final String category; // Food, Drink, Dessert

  const BoothModel({
    required this.id,
    required this.name,
    required this.category,
  });

  factory BoothModel.fromMap(Map<String, dynamic> map) {
    return BoothModel(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
    };
  }
}

/// Katalog booth statis sesuai daftar booth acara Syukuran Fremantle.
///
/// Dipakai untuk seeding tabel `booths` saat database dibuat pertama kali,
/// dan juga sebagai referensi cepat di UI (urutan tampil, ikon kategori,
/// nama tampilan) tanpa perlu round-trip ke database.
const List<BoothModel> kBoothCatalog = [
  BoothModel(id: 'gultik', name: 'Gultik', category: 'Food'),
  BoothModel(id: 'sate_ayam', name: 'Sate Ayam', category: 'Food'),
  BoothModel(id: 'siomay', name: 'Siomay', category: 'Food'),
  BoothModel(id: 'es_jeruk', name: 'Es Jeruk', category: 'Drink'),
  BoothModel(id: 'es_kelapa', name: 'Es Kelapa', category: 'Drink'),
  BoothModel(id: 'coffee_jago', name: 'Coffee Jago', category: 'Drink'),
  BoothModel(id: 'dcrepes', name: "D'Crepes", category: 'Dessert'),
  BoothModel(id: 'ice_cream', name: 'Ice Cream', category: 'Dessert'),
];

/// Helper untuk menampilkan nama booth dari id-nya, contoh: `gultik` -> `Gultik`.
String boothNameFor(String boothId) {
  final found = kBoothCatalog.where((booth) => booth.id == boothId);
  return found.isNotEmpty ? found.first.name : boothId;
}
