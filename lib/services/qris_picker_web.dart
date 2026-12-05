// Implementasi pemilih file gambar QRIS khusus browser (Flutter Web / Chrome).

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<Uint8List?> pickImageBytesImpl() {
  final completer = Completer<Uint8List?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';
  input.style.display = 'none';
  web.document.body?.append(input);

  var completed = false;
  void completeSafely(Uint8List? result) {
    if (!completed) {
      completed = true;
      input.remove();
      completer.complete(result);
    }
  }

  input.onchange = ((web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      completeSafely(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      completeSafely(null);
      return;
    }

    final reader = web.FileReader();
    reader.onload = ((web.Event _) {
      final result = reader.result;
      if (result != null && result.isA<JSArrayBuffer>()) {
        final buffer = (result as JSArrayBuffer).toDart;
        completeSafely(buffer.asUint8List());
      } else {
        completeSafely(null);
      }
    }).toJS;
    reader.onerror = ((web.Event _) {
      completeSafely(null);
    }).toJS;
    reader.readAsArrayBuffer(file);
  }).toJS;

  input.oncancel = ((web.Event _) {
    completeSafely(null);
  }).toJS;

  input.click();
  return completer.future;
}
