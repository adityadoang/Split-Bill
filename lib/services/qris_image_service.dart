// Service untuk memilih gambar QRIS statis, mengompresi ukuran, dan konversi Base64.

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

/// Mengelola konversi gambar QRIS statis menjadi Base64 agar bisa disimpan di Hive.
class QrisImageService {
  static const int _maxRawBytesBeforeResize = 350 * 1024; // 350 KB
  static const int _targetMaxWidth = 720;

  final ImagePicker _picker;

  QrisImageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  /// Membuka galeri gambar lalu mengembalikannya sebagai Base64 String.
  Future<String?> pickQrisAsBase64() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _targetMaxWidth.toDouble(),
    );
    if (pickedFile == null) return null;

    final rawBytes = await pickedFile.readAsBytes();
    if (rawBytes.isEmpty) return null;

    final optimizedBytes = await _compressIfNeeded(rawBytes);
    return base64Encode(optimizedBytes);
  }

  /// Mengecilkan resolusi gambar jika ukuran file terlalu besar agar Hive tetap ringan.
  Future<Uint8List> _compressIfNeeded(Uint8List bytes) async {
    if (bytes.lengthInBytes <= _maxRawBytesBeforeResize) {
      return bytes;
    }

    try {
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: _targetMaxWidth,
      );
      final frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      frame.image.dispose();
      if (byteData != null) {
        final resized = byteData.buffer.asUint8List();
        if (resized.lengthInBytes < bytes.lengthInBytes) {
          return resized;
        }
      }
    } catch (_) {
      // Jika gagal di-resize, gunakan bytes asli sebagai fallback aman.
    }
    return bytes;
  }

  /// Mengubah string Base64 kembali menjadi Uint8List untuk ditampilkan di Image.memory.
  static Uint8List? decodeBase64(String? base64String) {
    if (base64String == null || base64String.trim().isEmpty) return null;
    try {
      return base64Decode(base64String);
    } catch (_) {
      return null;
    }
  }
}
