// Service penyimpanan lokal menggunakan Hive tanpa TypeAdapter (berbasis Map).

import 'package:hive_flutter/hive_flutter.dart';
import '../models/bill_history_model.dart';

/// Mengelola operasi baca, simpan, dan hapus riwayat tagihan di Hive.
class HiveService {
  static const String boxName = 'bill_history';

  /// Inisialisasi Hive dan membuka box riwayat sebelum aplikasi berjalan.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(boxName);
  }

  Box<Map> get _box => Hive.box<Map>(boxName);

  /// Menyimpan satu sesi riwayat patungan ke Hive menggunakan key ID sesi.
  Future<void> saveHistory(BillHistory history) async {
    try {
      await _box.put(history.id, history.toMap());
    } catch (e) {
      throw Exception('Gagal menyimpan riwayat: $e');
    }
  }

  /// Mengambil seluruh riwayat dari Hive, diurutkan dari yang terbaru.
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

  /// Menghapus satu riwayat berdasarkan ID-nya.
  Future<void> deleteHistory(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw Exception('Gagal menghapus riwayat: $e');
    }
  }
}
