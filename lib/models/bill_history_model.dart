// Model data untuk rincian tagihan per orang dan riwayat sesi patungan.

/// Rincian tagihan satu orang dalam nilai Rupiah bulat (int).
class PersonBill {
  final String name;
  final int subtotal;
  final int service;
  final int tax;
  final int discount;
  final int total;

  const PersonBill({
    required this.name,
    required this.subtotal,
    required this.service,
    required this.tax,
    required this.discount,
    required this.total,
  });

  /// Mengonversi rincian tagihan ke Map untuk disimpan di Hive.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'subtotal': subtotal,
      'service': service,
      'tax': tax,
      'discount': discount,
      'total': total,
    };
  }

  /// Membaca rincian tagihan dari Map Hive.
  factory PersonBill.fromMap(Map<String, dynamic> map) {
    return PersonBill(
      name: map['name'] as String,
      subtotal: (map['subtotal'] as num).toInt(),
      service: (map['service'] as num).toInt(),
      tax: (map['tax'] as num).toInt(),
      discount: (map['discount'] as num).toInt(),
      total: (map['total'] as num).toInt(),
    );
  }
}

/// Satu sesi patungan yang disimpan ke dalam riwayat lokal.
class BillHistory {
  final String id;
  final String title;
  final DateTime createdAt;
  final int grandTotal;
  final List<PersonBill> persons;

  const BillHistory({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.grandTotal,
    required this.persons,
  });

  /// Mengonversi riwayat sesi ke Map (tanggal disimpan sebagai epoch ms).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'grandTotal': grandTotal,
      'persons': persons.map((p) => p.toMap()).toList(),
    };
  }

  /// Membuat objek BillHistory dari Map yang diambil dari Hive.
  factory BillHistory.fromMap(Map<String, dynamic> map) {
    final rawPersons = map['persons'] as List? ?? [];
    return BillHistory(
      id: map['id'] as String,
      title: map['title'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num).toInt(),
      ),
      grandTotal: (map['grandTotal'] as num).toInt(),
      persons: rawPersons
          .map((m) => PersonBill.fromMap(Map<String, dynamic>.from(m as Map)))
          .toList(),
    );
  }
}
