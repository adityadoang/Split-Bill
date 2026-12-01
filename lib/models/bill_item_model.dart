// Model data untuk item menu makanan/minuman pada tagihan.

/// Merepresentasikan satu menu beserta daftar ID peserta yang ikut menanggungnya.
class BillItem {
  final String id;
  final String name;
  final int price;
  final List<String> sharedBy;

  const BillItem({
    required this.id,
    required this.name,
    required this.price,
    required this.sharedBy,
  });

  /// Membuat salinan BillItem dengan beberapa field yang diperbarui.
  BillItem copyWith({
    String? id,
    String? name,
    int? price,
    List<String>? sharedBy,
  }) {
    return BillItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      sharedBy: sharedBy ?? List<String>.from(this.sharedBy),
    );
  }

  /// Mengonversi objek BillItem ke Map untuk penyimpanan lokal.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'sharedBy': sharedBy,
    };
  }

  /// Membuat objek BillItem dari Map.
  factory BillItem.fromMap(Map<String, dynamic> map) {
    return BillItem(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toInt(),
      sharedBy: List<String>.from(map['sharedBy'] as List),
    );
  }
}
