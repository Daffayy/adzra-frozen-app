import 'package:file_picker/file_picker.dart';

/// Pemilih file backup dari penyimpanan ponsel.
///
/// Dibuat sebagai kelas abstrak supaya test bisa memakai pemilih tiruan.
abstract class BackupFilePicker {
  /// Membuka pemilih file. Hasilnya lokasi file yang dipilih,
  /// atau `null` kalau owner membatalkan.
  Future<String?> pickBackupFile();
}

/// Pemilih file asli, memakai `file_picker`.
class FilePickerBackupFilePicker implements BackupFilePicker {
  @override
  Future<String?> pickBackupFile() async {
    // Semua jenis file diizinkan karena aplikasi lain (WhatsApp, Drive) bisa
    // mengubah nama atau jenis file backup.
    final file = await FilePicker.pickFile();
    return file?.path;
  }
}
