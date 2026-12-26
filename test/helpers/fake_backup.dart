import 'dart:io';

import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/services/backup_file_picker.dart';
import 'package:frozen_food_app/data/services/backup_service.dart';

import 'fake_file_sharer.dart';

/// Layanan backup tiruan: tidak menyentuh file, hanya mencatat pemanggilan.
class FakeBackupService extends BackupService {
  FakeBackupService(AppDatabase database)
    : super(
        database: database,
        resolveDatabasePath: () async => '',
        resolveTempDirectory: () async => Directory.systemTemp,
        fileSharer: FakeFileSharer(),
      );

  DateTime? lastBackup;
  bool backupFails = false;
  int backupCalls = 0;
  final List<String> restoredPaths = [];

  /// Error yang dilempar saat restore. `null` berarti restore berhasil.
  Object? restoreError;

  @override
  Future<void> createBackup() async {
    backupCalls++;
    if (backupFails) {
      throw StateError('Backup gagal (tiruan).');
    }
    lastBackup = DateTime.now();
  }

  @override
  Future<DateTime?> getLastBackupTime() async => lastBackup;

  @override
  Future<void> restoreFrom(String sourcePath) async {
    restoredPaths.add(sourcePath);
    final error = restoreError;
    if (error != null) {
      throw error;
    }
  }
}

/// Pemilih file tiruan: mengembalikan lokasi yang sudah ditentukan.
class FakeBackupFilePicker implements BackupFilePicker {
  String? pickedPath = '/tmp/backup.sqlite';
  int calls = 0;

  @override
  Future<String?> pickBackupFile() async {
    calls++;
    return pickedPath;
  }
}
