// Model data untuk rincian tagihan per orang dan riwayat sesi patungan.

import 'payment_info_model.dart';

/// Rincian tagihan satu orang dalam nilai Rupiah bulat (int) beserta status bayarnya.
class PersonBill {
  final String name;
  final int subtotal;
  final int service;
  final int tax;
  final int discount;
  final int total;
  final bool isPaid;

  const PersonBill({
    required this.name,
    required this.subtotal,
    required this.service,
    required this.tax,
    required this.discount,
    required this.total,
    this.isPaid = false,
  });

  /// Membuat salinan PersonBill dengan pembaruan status pembayaran.
  PersonBill copyWith({
    String? name,
    int? subtotal,
    int? service,
    int? tax,
    int? discount,
    int? total,
    bool? isPaid,
  }) {
    return PersonBill(
      name: name ?? this.name,
      subtotal: subtotal ?? this.subtotal,
      service: service ?? this.service,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      isPaid: isPaid ?? this.isPaid,
    );
  }

  /// Mengonversi rincian tagihan ke Map untuk disimpan di Hive.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'subtotal': subtotal,
      'service': service,
      'tax': tax,
      'discount': discount,
      'total': total,
      'isPaid': isPaid,
    };
  }

  /// Membaca rincian tagihan dari Map Hive (aman untuk data riwayat versi lama).
  factory PersonBill.fromMap(Map<String, dynamic> map) {
    return PersonBill(
      name: map['name'] as String,
      subtotal: (map['subtotal'] as num).toInt(),
      service: (map['service'] as num).toInt(),
      tax: (map['tax'] as num).toInt(),
      discount: (map['discount'] as num).toInt(),
      total: (map['total'] as num).toInt(),
      isPaid: map['isPaid'] as bool? ?? false,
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
  final PaymentInfo paymentInfo;

  const BillHistory({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.grandTotal,
    required this.persons,
    this.paymentInfo = const PaymentInfo(),
  });

  /// Total nominal dari peserta yang sudah berstatus Lunas.
  int get paidTotal =>
      persons.where((p) => p.isPaid).fold<int>(0, (sum, p) => sum + p.total);

  /// Sisa nominal piutang dari peserta yang belum membayar.
  int get unpaidTotal =>
      persons.where((p) => !p.isPaid).fold<int>(0, (sum, p) => sum + p.total);

  /// Jumlah peserta yang sudah melunasi tagihan.
  int get paidCount => persons.where((p) => p.isPaid).length;

  /// Bernilai true apabila seluruh peserta sudah membayar.
  bool get isAllPaid =>
      persons.isNotEmpty && persons.every((person) => person.isPaid);

  /// Membuat salinan BillHistory saat ada perubahan data (misal update status lunas).
  BillHistory copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    int? grandTotal,
    List<PersonBill>? persons,
    PaymentInfo? paymentInfo,
  }) {
    return BillHistory(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      grandTotal: grandTotal ?? this.grandTotal,
      persons: persons ?? List<PersonBill>.from(this.persons),
      paymentInfo: paymentInfo ?? this.paymentInfo,
    );
  }

  /// Mengonversi riwayat sesi ke Map (tanggal disimpan sebagai epoch ms).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'grandTotal': grandTotal,
      'persons': persons.map((p) => p.toMap()).toList(),
      'paymentInfo': paymentInfo.toMap(),
    };
  }

  /// Membuat objek BillHistory dari Map yang diambil dari Hive.
  factory BillHistory.fromMap(Map<String, dynamic> map) {
    final rawPersons = map['persons'] as List? ?? [];
    final rawPayment = map['paymentInfo'];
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
      paymentInfo: rawPayment is Map
          ? PaymentInfo.fromMap(Map<String, dynamic>.from(rawPayment))
          : const PaymentInfo(),
    );
  }
}
