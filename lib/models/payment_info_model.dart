// Model data untuk informasi rekening/e-wallet dan gambar QRIS statis penagih.

/// Menyimpan detail metode pembayaran milik orang yang menalangi tagihan.
class PaymentInfo {
  final String payerName;
  final String accountInfo;
  final String? qrisBase64;

  const PaymentInfo({
    this.payerName = '',
    this.accountInfo = '',
    this.qrisBase64,
  });

  bool get hasQris => qrisBase64 != null && qrisBase64!.trim().isNotEmpty;

  bool get hasTextInfo =>
      payerName.trim().isNotEmpty || accountInfo.trim().isNotEmpty;

  bool get isEmpty => !hasQris && !hasTextInfo;

  PaymentInfo copyWith({
    String? payerName,
    String? accountInfo,
    String? qrisBase64,
    bool clearQris = false,
  }) {
    return PaymentInfo(
      payerName: payerName ?? this.payerName,
      accountInfo: accountInfo ?? this.accountInfo,
      qrisBase64: clearQris ? null : (qrisBase64 ?? this.qrisBase64),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'payerName': payerName,
      'accountInfo': accountInfo,
      'qrisBase64': qrisBase64,
    };
  }

  factory PaymentInfo.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const PaymentInfo();
    return PaymentInfo(
      payerName: map['payerName'] as String? ?? '',
      accountInfo: map['accountInfo'] as String? ?? '',
      qrisBase64: map['qrisBase64'] as String?,
    );
  }
}
