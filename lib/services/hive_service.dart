// Service penyimpanan lokal menggunakan Hive tanpa TypeAdapter (berbasis Map).

import 'package:hive_flutter/hive_flutter.dart';
import '../models/bill_history_model.dart';
import '../models/payment_info_model.dart';

/// Mengelola operasi CRUD riwayat tagihan dan profil pembayaran/QRIS di Hive.
class HiveService {
  static const String boxName = 'bill_history';
  static const String settingsBoxName = 'app_settings';
  static const String _paymentInfoKey = 'default_payment_info';

  /// Inisialisasi Hive dan membuka box riwayat serta pengaturan sebelum aplikasi berjalan.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(boxName);
    await Hive.openBox<Map>(settingsBoxName);
  }

  Box<Map> get _box => Hive.box<Map>(boxName);
  Box<Map> get _settingsBox => Hive.box<Map>(settingsBoxName);

  /// CREATE: Menyimpan satu sesi riwayat patungan baru ke Hive.
  Future<void> saveHistory(BillHistory history) async {
    try {
      await _box.put(history.id, history.toMap());
    } catch (e) {
      throw Exception('Gagal menyimpan riwayat: $e');
    }
  }

  /// READ: Mengambil seluruh riwayat dari Hive, diurutkan dari yang terbaru.
  List<BillHistory> getAllHistory() {
    try {
      final histories = _box.values
          .map((raw) => BillHistory.fromMap(Map<String, dynamic>.from(raw)))
          .toList();
      histories.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return histories;
    } catch (e) {
      throw Exception('Gagal memuat riwayat: $e');
    }
  }

  /// UPDATE: Memperbarui data riwayat yang sudah ada (contoh: status Lunas/Belum Bayar).
  Future<void> updateHistory(BillHistory history) async {
    try {
      if (!_box.containsKey(history.id)) {
        throw Exception('Data riwayat tidak ditemukan.');
      }
      await _box.put(history.id, history.toMap());
    } catch (e) {
      throw Exception('Gagal memperbarui riwayat: $e');
    }
  }

  /// DELETE: Menghapus satu riwayat berdasarkan ID-nya.
  Future<void> deleteHistory(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw Exception('Gagal menghapus riwayat: $e');
    }
  }

  /// Membaca profil pembayaran default (info rekening & QRIS statis penagih).
  PaymentInfo getPaymentInfo() {
    try {
      final raw = _settingsBox.get(_paymentInfoKey);
      if (raw == null) return const PaymentInfo();
      return PaymentInfo.fromMap(Map<String, dynamic>.from(raw));
    } catch (_) {
      return const PaymentInfo();
    }
  }

  /// Menyimpan atau memperbarui profil pembayaran default (rekening & QRIS statis).
  Future<void> savePaymentInfo(PaymentInfo info) async {
    try {
      await _settingsBox.put(_paymentInfoKey, info.toMap());
    } catch (e) {
      throw Exception('Gagal menyimpan info pembayaran: $e');
    }
  }
}
