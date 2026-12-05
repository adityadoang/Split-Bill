// ViewModel utama yang mengelola state, validasi, perhitungan patungan, QRIS, dan riwayat.

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/bill_history_model.dart';
import '../models/bill_item_model.dart';
import '../models/participant_model.dart';
import '../models/payment_info_model.dart';
import '../services/hive_service.dart';
import '../services/qris_image_service.dart';

/// Memformat angka menjadi format Rupiah Indonesia tanpa desimal (contoh: Rp 25.000).
String formatRupiah(num value) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(value);
}

/// Memformat tanggal sesuai standar tampilan aplikasi (dd MMM yyyy, HH:mm).
String formatDateTime(DateTime dateTime) {
  return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dateTime);
}

/// Objek hasil perhitungan akhir tagihan untuk ditampilkan di layar hasil.
class BillResult {
  final List<PersonBill> persons;
  final int subtotalAll;
  final int serviceAll;
  final int taxAll;
  final int discountAll;
  final int grandTotal;
  final bool isValid;

  const BillResult({
    required this.persons,
    required this.subtotalAll,
    required this.serviceAll,
    required this.taxAll,
    required this.discountAll,
    required this.grandTotal,
    required this.isValid,
  });

  factory BillResult.empty() {
    return const BillResult(
      persons: [],
      subtotalAll: 0,
      serviceAll: 0,
      taxAll: 0,
      discountAll: 0,
      grandTotal: 0,
      isValid: false,
    );
  }
}

/// ViewModel untuk mengatur seluruh logika bisnis aplikasi Split Bill Nongkrong.
class SplitBillViewModel extends ChangeNotifier {
  final HiveService _hiveService;
  final QrisImageService _qrisImageService;

  final List<Participant> _participants = [];
  final List<BillItem> _items = [];
  double _serviceChargePercent = 5;
  double _taxPercent = 11;
  int _discountAmount = 0;
  List<BillHistory> _history = [];
  PaymentInfo _paymentInfo = const PaymentInfo();
  String? _errorMessage;

  SplitBillViewModel(
    this._hiveService, {
    QrisImageService? qrisImageService,
  }) : _qrisImageService = qrisImageService ?? QrisImageService() {
    loadHistory();
    loadPaymentInfo();
  }

  List<Participant> get participants => List.unmodifiable(_participants);
  List<BillItem> get items => List.unmodifiable(_items);
  double get serviceChargePercent => _serviceChargePercent;
  double get taxPercent => _taxPercent;
  int get discountAmount => _discountAmount;
  List<BillHistory> get history => List.unmodifiable(_history);
  PaymentInfo get paymentInfo => _paymentInfo;
  String? get errorMessage => _errorMessage;

  /// Total seluruh piutang yang belum dibayar dari semua sesi riwayat.
  int get totalUnpaidAllHistory =>
      _history.fold<int>(0, (sum, item) => sum + item.unpaidTotal);

  /// Menentukan apakah tombol Hitung Tagihan siap digunakan.
  bool get canCalculate => validateBeforeCalculate() == null;

  int _idCounter = 0;

  /// Menghasilkan ID unik berbasis waktu tanpa package eksternal.
  String _generateId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  /// Menambahkan peserta baru dengan validasi tidak kosong dan tidak duplikat.
  bool addParticipant(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Nama peserta tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    final isDuplicate = _participants.any(
      (p) => p.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (isDuplicate) {
      _errorMessage = 'Peserta "$trimmed" sudah ada.';
      notifyListeners();
      return false;
    }

    _participants.add(Participant(id: _generateId(), name: trimmed));
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  /// Menghapus peserta sekaligus membersihkan ID-nya dari semua menu.
  void removeParticipant(String id) {
    _participants.removeWhere((p) => p.id == id);

    // Pastikan tidak ada ID peserta yatim di daftar sharedBy setiap menu.
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item.sharedBy.contains(id)) {
        final updatedSharedBy =
            item.sharedBy.where((pid) => pid != id).toList();
        _items[i] = item.copyWith(sharedBy: updatedSharedBy);
      }
    }

    _errorMessage = null;
    notifyListeners();
  }

  /// Menambahkan item menu baru dengan validasi nama dan harga > 0.
  bool addItem(String name, int price) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Nama menu tidak boleh kosong.';
      notifyListeners();
      return false;
    }
    if (price <= 0) {
      _errorMessage = 'Harga menu harus lebih dari 0.';
      notifyListeners();
      return false;
    }

    _items.add(
      BillItem(
        id: _generateId(),
        name: trimmed,
        price: price,
        sharedBy: const [],
      ),
    );
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  /// Menghapus item menu berdasarkan ID.
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    _errorMessage = null;
    notifyListeners();
  }

  /// Menambah atau menghapus keterlibatan peserta pada satu menu.
  void toggleParticipantOnItem(String itemId, String participantId) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    final item = _items[index];
    final updatedSharedBy = List<String>.from(item.sharedBy);
    if (updatedSharedBy.contains(participantId)) {
      updatedSharedBy.remove(participantId);
    } else {
      updatedSharedBy.add(participantId);
    }

    _items[index] = item.copyWith(sharedBy: updatedSharedBy);
    _errorMessage = null;
    notifyListeners();
  }

  /// Mengatur persentase service charge (validasi rentang 0 - 100).
  void setServiceChargePercent(double value) {
    if (value < 0 || value > 100) {
      _errorMessage = 'Service charge harus di antara 0% hingga 100%.';
      notifyListeners();
      return;
    }
    _serviceChargePercent = value;
    _errorMessage = null;
    notifyListeners();
  }

  /// Mengatur persentase PPN (validasi rentang 0 - 100).
  void setTaxPercent(double value) {
    if (value < 0 || value > 100) {
      _errorMessage = 'PPN harus di antara 0% hingga 100%.';
      notifyListeners();
      return;
    }
    _taxPercent = value;
    _errorMessage = null;
    notifyListeners();
  }

  /// Mengatur nominal diskon (tidak boleh negatif).
  void setDiscountAmount(int value) {
    if (value < 0) {
      _errorMessage = 'Diskon tidak boleh bernilai negatif.';
      notifyListeners();
      return;
    }
    _discountAmount = value;
    _errorMessage = null;
    notifyListeners();
  }

  /// Memvalidasi kelengkapan data sebelum perhitungan dijalankan.
  String? validateBeforeCalculate() {
    if (_participants.isEmpty) {
      return 'Tambahkan minimal 1 peserta terlebih dahulu.';
    }
    if (_items.isEmpty) {
      return 'Tambahkan minimal 1 menu terlebih dahulu.';
    }
    for (final item in _items) {
      if (item.sharedBy.isEmpty) {
        return 'Menu "${item.name}" belum memiliki peserta yang ikut menanggung.';
      }
    }
    return null;
  }

  /// Menghitung pembagian tagihan secara proporsional per orang.
  BillResult calculate() {
    // Langkah A: Hitung subtotal mentah per orang (harga dibagi rata ke pemesan).
    final Map<String, double> rawSubtotals = {
      for (final p in _participants) p.id: 0.0,
    };

    for (final item in _items) {
      final n = item.sharedBy.length;
      if (n == 0) continue;

      final sharePerPerson = item.price / n;
      for (final participantId in item.sharedBy) {
        if (rawSubtotals.containsKey(participantId)) {
          rawSubtotals[participantId] =
              rawSubtotals[participantId]! + sharePerPerson;
        }
      }
    }

    // Langkah B: Hitung total seluruh belanja sebelum biaya tambahan.
    final totalSubtotal = rawSubtotals.values.fold<double>(
      0.0,
      (sum, val) => sum + val,
    );

    // Langkah C: Guard division by zero agar tidak terjadi pembagian dengan nol.
    if (totalSubtotal <= 0) {
      return BillResult.empty();
    }

    // Langkah D: Hitung total service charge, PPN (dari subtotal + service), dan diskon.
    final serviceTotal = totalSubtotal * _serviceChargePercent / 100;
    final taxTotal = (totalSubtotal + serviceTotal) * _taxPercent / 100;
    final discountTotal = _discountAmount.toDouble();

    // Langkah E: Bagi biaya tambahan secara proporsional berdasarkan rasio belanja.
    final List<PersonBill> personBills = [];
    for (final participant in _participants) {
      final personRawSubtotal = rawSubtotals[participant.id] ?? 0.0;
      final ratio = personRawSubtotal / totalSubtotal;

      final subtotalRounded = personRawSubtotal.round();
      final serviceRounded = (ratio * serviceTotal).round();
      final taxRounded = (ratio * taxTotal).round();
      final discountRounded = (ratio * discountTotal).round();
      final totalRounded =
          subtotalRounded + serviceRounded + taxRounded - discountRounded;

      personBills.add(
        PersonBill(
          name: participant.name,
          subtotal: subtotalRounded,
          service: serviceRounded,
          tax: taxRounded,
          discount: discountRounded,
          total: totalRounded,
        ),
      );
    }

    // Langkah F: Jumlahkan kembali nilai per orang yang sudah dibulatkan agar
    // Grand Total di layar selalu konsisten dengan penjumlahan rincian tiap orang.
    final subtotalAll = personBills.fold<int>(0, (sum, p) => sum + p.subtotal);
    final serviceAll = personBills.fold<int>(0, (sum, p) => sum + p.service);
    final taxAll = personBills.fold<int>(0, (sum, p) => sum + p.tax);
    final discountAll = personBills.fold<int>(0, (sum, p) => sum + p.discount);
    final grandTotal = personBills.fold<int>(0, (sum, p) => sum + p.total);

    return BillResult(
      persons: personBills,
      subtotalAll: subtotalAll,
      serviceAll: serviceAll,
      taxAll: taxAll,
      discountAll: discountAll,
      grandTotal: grandTotal,
      isValid: true,
    );
  }

  /// Menyusun teks ringkasan yang siap disalin ke clipboard (format WhatsApp).
  String buildShareText(BillResult result, String title) {
    final buffer = StringBuffer();
    final nowFormatted = formatDateTime(DateTime.now());
    final scLabel = _formatPercent(_serviceChargePercent);
    final taxLabel = _formatPercent(_taxPercent);

    buffer.writeln('🧾 *Split Bill - $title*');
    buffer.writeln('📅 $nowFormatted');
    buffer.writeln();

    for (final person in result.persons) {
      buffer.writeln('*${person.name}*');
      buffer.writeln('Subtotal: ${formatRupiah(person.subtotal)}');
      buffer.writeln('Servis ($scLabel%): ${formatRupiah(person.service)}');
      buffer.writeln('PPN ($taxLabel%): ${formatRupiah(person.tax)}');
      if (person.discount > 0) {
        buffer.writeln('Diskon: -${formatRupiah(person.discount)}');
      }
      buffer.writeln('*Total: ${formatRupiah(person.total)}*');
      buffer.writeln();
    }

    buffer.writeln('----------------');
    buffer.writeln('*Grand Total: ${formatRupiah(result.grandTotal)}*');

    _appendPaymentFooter(buffer, _paymentInfo);
    return buffer.toString().trimRight();
  }

  /// Menyusun teks pengingat khusus peserta yang belum melunasi tagihan di riwayat.
  String buildUnpaidReminderText(BillHistory item) {
    final unpaidPersons = item.persons.where((p) => !p.isPaid).toList();
    final buffer = StringBuffer();

    buffer.writeln('🔔 *Pengingat Patungan - ${item.title}*');
    buffer.writeln('📅 ${formatDateTime(item.createdAt)}');
    buffer.writeln();

    if (unpaidPersons.isEmpty) {
      buffer.writeln('✅ Semua peserta sudah lunas. Terima kasih!');
      return buffer.toString().trimRight();
    }

    buffer.writeln('Belum bayar:');
    for (final person in unpaidPersons) {
      buffer.writeln('• *${person.name}*: ${formatRupiah(person.total)}');
    }
    buffer.writeln();
    buffer.writeln('*Sisa Belum Terkumpul: ${formatRupiah(item.unpaidTotal)}*');

    _appendPaymentFooter(buffer, item.paymentInfo);
    return buffer.toString().trimRight();
  }

  void _appendPaymentFooter(StringBuffer buffer, PaymentInfo info) {
    if (info.isEmpty) return;

    buffer.writeln();
    final payerTitle = info.payerName.trim().isNotEmpty
        ? '💳 *Pembayaran ke ${info.payerName.trim()}*'
        : '💳 *Info Pembayaran*';
    buffer.writeln(payerTitle);

    if (info.accountInfo.trim().isNotEmpty) {
      buffer.writeln(info.accountInfo.trim());
    }
    if (info.hasQris) {
      buffer.writeln('📲 _QRIS Statis tersedia (bisa scan langsung)_');
    }
  }

  String _formatPercent(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  /// Memuat profil pembayaran default (info rekening & QRIS) dari Hive.
  void loadPaymentInfo() {
    _paymentInfo = _hiveService.getPaymentInfo();
    notifyListeners();
  }

  /// Memilih file gambar QRIS statis dan mengembalikannya sebagai Base64 (tanpa langsung mutasi state).
  Future<String?> pickQrisBase64Only() async {
    try {
      final base64Image = await _qrisImageService.pickQrisAsBase64();
      _errorMessage = null;
      return base64Image;
    } catch (e) {
      _errorMessage = 'Gagal memuat gambar QRIS: $e';
      return null;
    }
  }

  /// Menyimpan seluruh objek PaymentInfo (nama, rekening, dan gambar QRIS) sekaligus ke Hive.
  Future<bool> saveFullPaymentInfo(PaymentInfo info) async {
    try {
      final cleaned = PaymentInfo(
        payerName: info.payerName.trim(),
        accountInfo: info.accountInfo.trim(),
        qrisBase64: info.hasQris ? info.qrisBase64 : null,
      );
      await _hiveService.savePaymentInfo(cleaned);
      _paymentInfo = cleaned;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Menyimpan nama penagih dan nomor rekening/e-wallet ke pengaturan Hive.
  Future<bool> savePaymentDetails({
    required String payerName,
    required String accountInfo,
  }) async {
    return saveFullPaymentInfo(
      _paymentInfo.copyWith(
        payerName: payerName.trim(),
        accountInfo: accountInfo.trim(),
      ),
    );
  }

  /// Memilih file gambar QRIS statis, mengubahnya ke Base64, dan menyimpan ke Hive.
  Future<bool> pickAndSaveQrisImage() async {
    final base64Image = await pickQrisBase64Only();
    if (base64Image == null) return false;
    return saveFullPaymentInfo(_paymentInfo.copyWith(qrisBase64: base64Image));
  }

  /// Menghapus gambar QRIS statis yang tersimpan di profil pembayaran.
  Future<void> removeQrisImage() async {
    try {
      final updated = _paymentInfo.copyWith(clearQris: true);
      await _hiveService.savePaymentInfo(updated);
      _paymentInfo = updated;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Menyimpan sesi patungan beserta info pembayaran/QRIS aktif ke Hive.
  Future<bool> saveCurrentSession(String title, BillResult result) async {
    try {
      final cleanTitle = title.trim().isEmpty ? 'Nongkrong' : title.trim();
      final historyItem = BillHistory(
        id: _generateId(),
        title: cleanTitle,
        createdAt: DateTime.now(),
        grandTotal: result.grandTotal,
        persons: result.persons,
        paymentInfo: _paymentInfo,
      );
      await _hiveService.saveHistory(historyItem);
      loadHistory();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Mengubah status Lunas / Belum Bayar satu peserta di riwayat (Operasi UPDATE Hive).
  Future<bool> togglePersonPaidStatus(String historyId, int personIndex) async {
    try {
      final index = _history.indexWhere((h) => h.id == historyId);
      if (index == -1) return false;

      final currentHistory = _history[index];
      if (personIndex < 0 || personIndex >= currentHistory.persons.length) {
        return false;
      }

      final updatedPersons = List<PersonBill>.from(currentHistory.persons);
      final targetPerson = updatedPersons[personIndex];
      updatedPersons[personIndex] = targetPerson.copyWith(
        isPaid: !targetPerson.isPaid,
      );

      final updatedHistory = currentHistory.copyWith(persons: updatedPersons);
      await _hiveService.updateHistory(updatedHistory);
      loadHistory();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Menandai seluruh peserta pada satu riwayat menjadi Lunas atau Belum Bayar sekaligus.
  Future<bool> markAllPersonsPaid(
    String historyId, {
    required bool isPaid,
  }) async {
    try {
      final index = _history.indexWhere((h) => h.id == historyId);
      if (index == -1) return false;

      final currentHistory = _history[index];
      final updatedPersons = currentHistory.persons
          .map((person) => person.copyWith(isPaid: isPaid))
          .toList();

      final updatedHistory = currentHistory.copyWith(persons: updatedPersons);
      await _hiveService.updateHistory(updatedHistory);
      loadHistory();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Menghapus satu riwayat berdasarkan ID lalu memperbarui state.
  Future<void> deleteHistory(String id) async {
    try {
      await _hiveService.deleteHistory(id);
      loadHistory();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Memuat seluruh riwayat dari HiveService ke state ViewModel.
  void loadHistory() {
    try {
      _history = _hiveService.getAllHistory();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  /// Mengosongkan sesi aktif dan mengembalikan biaya tambahan ke nilai default.
  void resetSession() {
    _participants.clear();
    _items.clear();
    _serviceChargePercent = 5;
    _taxPercent = 11;
    _discountAmount = 0;
    _errorMessage = null;
    notifyListeners();
  }
}
