import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Pengirim file ke aplikasi lain (WhatsApp, email, dan lainnya).
///
/// Dibuat sebagai kelas abstrak supaya test bisa memakai pengirim tiruan.
abstract class FileSharer {
  /// Membuka menu bagikan Android untuk file ini.
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });
}

/// Pengirim file asli, memakai menu bagikan milik sistem lewat `share_plus`.
class SharePlusFileSharer implements FileSharer {
  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType)],
        // Nama file harus lewat fileNameOverrides, kalau tidak nama acak yang dipakai.
        fileNameOverrides: [fileName],
      ),
    );
  }
}
