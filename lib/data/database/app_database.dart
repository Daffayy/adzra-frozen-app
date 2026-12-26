import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'database_location.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Database SQLite aplikasi.
///
/// Hanya repository yang boleh memakai kelas ini. Layar tidak boleh
/// memanggilnya langsung.
@DriftDatabase(
  tables: [Products, CashTransactions, TransactionItems, PeriodBalances],
)
class AppDatabase extends _$AppDatabase {
  /// Membuat database dengan koneksi tertentu (dipakai oleh test).
  AppDatabase(super.connection);

  /// Membuat database yang tersimpan permanen di ponsel.
  AppDatabase.persistent()
    : super(
        driftDatabase(
          name: 'frozen_food',
          // Lokasi file ditentukan di sini (bukan oleh drift) karena backup
          // dan restore perlu tahu persis file mana yang dipakai.
          native: DriftNativeOptions(databasePath: databaseFilePath),
        ),
      );

  /// Naikkan angka ini setiap kali bentuk tabel berubah.
  @override
  ///
  /// Riwayat versi:
  /// - 1: versi pertama.
  /// - 2: kolom `order_type` (jenis pesanan) di tabel `cash_transactions`.
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (migrator, from, to) async {
        // Data lama dipertahankan. Penjualan lama jenis pesanannya kosong.
        if (from < 2) {
          await migrator.addColumn(
            cashTransactions,
            cashTransactions.orderType,
          );
        }
      },
      beforeOpen: (details) async {
        // SQLite tidak menjalankan aturan relasi antar tabel kalau tidak diaktifkan.
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
