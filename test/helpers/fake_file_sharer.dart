import 'dart:typed_data';

import 'package:frozen_food_app/data/exporters/file_sharer.dart';

/// Pengirim tiruan untuk test: mencatat file yang akan dikirim tanpa membuka
/// menu bagikan. Isi [shouldFail] dengan true untuk meniru pengiriman yang gagal.
class FakeFileSharer implements FileSharer {
  final List<({Uint8List bytes, String fileName, String mimeType})> shared = [];

  /// True membuat setiap pengiriman melempar error.
  bool shouldFail = false;

  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    if (shouldFail) {
      throw StateError('Pengiriman gagal (tiruan).');
    }
    shared.add((bytes: bytes, fileName: fileName, mimeType: mimeType));
  }
}
