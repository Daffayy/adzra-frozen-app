import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:intl/intl.dart';

import '../database/app_database.dart';
import '../exporters/file_sharer.dart';

/// Alasan sebuah file ditolak saat dipulihkan.
enum InvalidBackupReason {
  /// Bukan file database sama sekali.
  notDatabase,

  /// File database, tetapi bukan milik aplikasi ini.
  notFromThisApp,

  /// Dibuat oleh versi aplikasi yang lebih baru dari yang terpasang.
  newerVersion,

  /// File rusak (gagal pemeriksaan keutuhan).
  damaged,
}

/// Error yang dilempar kalau file backup tidak bisa dipakai.
class InvalidBackupException implements Exception {
  final InvalidBackupReason reason;

  const InvalidBackupException(this.reason);

  @override
  String toString() => 'File backup tidak valid: ${reason.name}';
}

/// Membuat backup seluruh data dan memulihkannya dari file backup.
///
/// Backup adalah salinan utuh file database. Salinan dibuat dengan
/// `VACUUM INTO` supaya selalu konsisten walau database sedang dipakai.
class BackupService {
  /// Jenis file untuk file backup.
  static const String mimeType = 'application/octet-stream';

  /// Tabel yang harus ada di file backup yang sah.
  static const List<String> _requiredTables = [
    'products',
    'cash_transactions',
    'transaction_items',
    'period_balances',
  ];

  /// 16 byte pertama setiap file SQLite.
  static const String _sqliteMagic = 'SQLite format 3\u0000';

  final AppDatabase database;

  /// Mengambil lokasi file database yang sedang dipakai.
  final Future<String> Function() resolveDatabasePath;

  /// Mengambil folder sementara untuk membuat file backup.
  final Future<Directory> Function() resolveTempDirectory;

  final FileSharer fileSharer;

  /// Pengambil waktu sekarang. Diganti di test.
  final DateTime Function() now;

  BackupService({
    required this.database,
    required this.resolveDatabasePath,
    required this.resolveTempDirectory,
    required this.fileSharer,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;

  /// Nama file backup untuk satu tanggal, contoh: `buku_kas_backup_2026-10-17.sqlite`.
  static String backupFileName(DateTime date) {
    return 'buku_kas_backup_${DateFormat('yyyy-MM-dd').format(date)}.sqlite';
  }

  /// Membuat backup, mengirimnya lewat menu bagikan, lalu mencatat waktunya.
  ///
  /// Waktu backup dicatat setelah menu bagikan berhasil dibuka. Aplikasi tidak
  /// bisa memastikan owner benar-benar menyimpan atau mengirim filenya.
  Future<void> createBackup() async {
    final moment = now();
    final fileName = backupFileName(moment);
    final tempDirectory = await resolveTempDirectory();
    final file = File(
      '${tempDirectory.path}${Platform.pathSeparator}$fileName',
    );

    // VACUUM INTO menolak menimpa file yang sudah ada.
    if (await file.exists()) {
      await file.delete();
    }

    try {
      final escapedPath = file.path.replaceAll("'", "''");
      await database.customStatement("VACUUM INTO '$escapedPath'");
      final bytes = await file.readAsBytes();
      await fileSharer.shareFile(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      );
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }

    await _writeLastBackupTime(moment);
  }

  /// Waktu backup terakhir. Hasilnya `null` kalau belum pernah backup.
  Future<DateTime?> getLastBackupTime() async {
    final file = await _lastBackupFile();
    if (!await file.exists()) {
      return null;
    }
    return DateTime.tryParse((await file.readAsString()).trim());
  }

  /// Memulihkan seluruh data dari file backup di [sourcePath].
  ///
  /// Urutannya: salin file ke samping database, periksa salinannya, tutup
  /// database yang sedang dipakai, lalu tukar file. Kalau pemeriksaan gagal,
  /// data lama tidak disentuh sama sekali dan [InvalidBackupException] dilempar.
  ///
  /// PENTING: setelah fungsi ini selesai, `database` sudah ditutup. Pemanggil
  /// harus membuat database baru (di aplikasi: `ref.invalidate(databaseProvider)`).
  Future<void> restoreFrom(String sourcePath) async {
    final databasePath = await resolveDatabasePath();
    final candidate = File('$databasePath.restore_tmp');

    try {
      await File(sourcePath).copy(candidate.path);
      await _validate(candidate);

      await database.close();
      // File pendamping dari database lama tidak boleh ikut terbaca oleh yang baru.
      for (final suffix in ['-wal', '-shm', '-journal']) {
        final sidecar = File('$databasePath$suffix');
        if (await sidecar.exists()) {
          await sidecar.delete();
        }
      }
      await candidate.rename(databasePath);
    } catch (_) {
      if (await candidate.exists()) {
        await candidate.delete();
      }
      rethrow;
    }
  }

  /// Memeriksa bahwa [file] adalah database Buku Kas yang utuh.
  ///
  /// Pemeriksaan berurutan dari yang paling murah:
  /// 1. Tulisan awal file harus "SQLite format 3".
  /// 2. Nomor versi di kepala file (diisi drift) harus 1 sampai versi aplikasi.
  /// 3. Pemeriksaan keutuhan SQLite harus "ok" dan semua tabel harus ada.
  Future<void> _validate(File file) async {
    final header = await _readHeader(file);
    if (header.length < 100 ||
        ascii.decode(header.sublist(0, 16), allowInvalid: true) !=
            _sqliteMagic) {
      throw const InvalidBackupException(InvalidBackupReason.notDatabase);
    }

    // Nomor versi disimpan di byte ke-60 sampai 63 (urutan byte besar-di-depan).
    final userVersion = ByteData.sublistView(header, 60, 64).getUint32(0);
    if (userVersion == 0) {
      throw const InvalidBackupException(InvalidBackupReason.notFromThisApp);
    }
    if (userVersion > database.schemaVersion) {
      throw const InvalidBackupException(InvalidBackupReason.newerVersion);
    }

    // File dibuka dengan AppDatabase supaya migrasi versi lama (kalau ada
    // nanti) ikut berjalan pada salinan ini, bukan pada file milik owner.
    final probe = AppDatabase(NativeDatabase(file));
    try {
      final check = await probe.customSelect('PRAGMA integrity_check').get();
      final result = check.first.data.values.first;
      if (result != 'ok') {
        throw const InvalidBackupException(InvalidBackupReason.damaged);
      }

      final tables = await probe
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final names = tables.map((row) => row.read<String>('name')).toSet();
      if (!names.containsAll(_requiredTables)) {
        throw const InvalidBackupException(InvalidBackupReason.notFromThisApp);
      }
    } on InvalidBackupException {
      rethrow;
    } catch (_) {
      throw const InvalidBackupException(InvalidBackupReason.damaged);
    } finally {
      await probe.close();
    }
  }

  /// Membaca 100 byte pertama file (panjang kepala file SQLite).
  Future<Uint8List> _readHeader(File file) async {
    final handle = await file.open();
    try {
      return await handle.read(100);
    } finally {
      await handle.close();
    }
  }

  /// File kecil berisi waktu backup terakhir, disimpan di samping database.
  /// Sengaja BUKAN di dalam database, supaya tidak ikut berubah saat restore.
  Future<File> _lastBackupFile() async {
    final databaseFile = File(await resolveDatabasePath());
    return File(
      '${databaseFile.parent.path}${Platform.pathSeparator}last_backup.txt',
    );
  }

  Future<void> _writeLastBackupTime(DateTime moment) async {
    final file = await _lastBackupFile();
    await file.writeAsString(moment.toIso8601String());
  }
}
