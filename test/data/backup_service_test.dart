import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/database/tables.dart';
import 'package:frozen_food_app/data/repositories/product_repository.dart';
import 'package:frozen_food_app/data/repositories/transaction_repository.dart';
import 'package:frozen_food_app/data/services/backup_service.dart';

import '../helpers/fake_file_sharer.dart';

void main() {
  late Directory workDirectory;
  late String databasePath;
  late AppDatabase database;
  late FakeFileSharer sharer;
  late BackupService service;

  /// Membuka database di file [path]. Dipakai untuk membuka ulang setelah restore.
  AppDatabase openDatabase(String path) {
    return AppDatabase(NativeDatabase(File(path)));
  }

  setUp(() {
    workDirectory = Directory.systemTemp.createTempSync('buku_kas_backup_test');
    databasePath = '${workDirectory.path}/frozen_food.sqlite';
    database = openDatabase(databasePath);
    sharer = FakeFileSharer();
    service = BackupService(
      database: database,
      resolveDatabasePath: () async => databasePath,
      resolveTempDirectory: () async => workDirectory,
      fileSharer: sharer,
      now: () => DateTime(2026, 10, 17, 9, 30),
    );
  });

  tearDown(() async {
    await database.close();
    workDirectory.deleteSync(recursive: true);
  });

  /// Mengisi database dengan satu produk dan satu transaksi.
  Future<void> seed(AppDatabase target) async {
    await ProductRepository(target)
        .addProduct(name: 'Nugget', unit: 'pcs', sellPrice: 25000, stock: 20);
    await TransactionRepository(target).addTransaction(
      type: TransactionType.expense,
      date: DateTime(2026, 10, 17),
      amount: 142000,
      note: 'Listrik',
    );
  }

  /// Menyimpan hasil backup ke file dan mengembalikan lokasinya.
  String saveSharedBackup(String fileName) {
    final file = File('${workDirectory.path}/$fileName');
    file.writeAsBytesSync(sharer.shared.single.bytes);
    return file.path;
  }

  group('createBackup', () {
    test('mengirim file SQLite dengan nama dan jenis yang benar', () async {
      await seed(database);

      await service.createBackup();

      final file = sharer.shared.single;
      expect(file.fileName, 'buku_kas_backup_2026-10-17.sqlite');
      expect(file.mimeType, BackupService.mimeType);
      expect(ascii.decode(file.bytes.sublist(0, 15)), 'SQLite format 3');
    });

    test('file sementara dihapus setelah dikirim', () async {
      await service.createBackup();

      expect(
        File('${workDirectory.path}/buku_kas_backup_2026-10-17.sqlite')
            .existsSync(),
        false,
      );
    });

    test('mencatat waktu backup terakhir', () async {
      expect(await service.getLastBackupTime(), isNull);

      await service.createBackup();

      expect(await service.getLastBackupTime(), DateTime(2026, 10, 17, 9, 30));
    });

    test('backup dua kali di hari yang sama tidak gagal', () async {
      await service.createBackup();
      await service.createBackup();

      expect(sharer.shared, hasLength(2));
    });

    test('waktu backup tidak dicatat kalau pengiriman gagal', () async {
      sharer.shouldFail = true;

      await expectLater(service.createBackup(), throwsA(isA<StateError>()));

      expect(await service.getLastBackupTime(), isNull);
    });
  });

  group('restoreFrom', () {
    test('backup lalu restore mengembalikan data yang sama', () async {
      await seed(database);
      await service.createBackup();
      final backupPath = saveSharedBackup('backup.sqlite');

      // Setelah backup, data diubah: transaksi dihapus dan produk baru ditambah.
      final transactionRepository = TransactionRepository(database);
      final saved = (await transactionRepository.getAllTransactions()).single;
      await database.customStatement(
        'DELETE FROM cash_transactions WHERE id = ${saved.id}',
      );
      await ProductRepository(database)
          .addProduct(name: 'Produk Baru', unit: 'pcs', sellPrice: 1000);

      await service.restoreFrom(backupPath);

      final restored = openDatabase(databasePath);
      addTearDown(restored.close);
      final transactions = await TransactionRepository(restored)
          .getAllTransactions();
      final products = await ProductRepository(restored).getAllProducts();
      expect(transactions.single.note, 'Listrik');
      expect(transactions.single.amount, 142000);
      expect(products.map((product) => product.name), ['Nugget']);
      expect(products.single.stock, 20);
    });

    test('file sementara tidak tertinggal setelah restore', () async {
      await seed(database);
      await service.createBackup();
      final backupPath = saveSharedBackup('backup.sqlite');

      await service.restoreFrom(backupPath);

      expect(File('$databasePath.restore_tmp').existsSync(), false);
    });

    /// Memastikan file ditolak dan data lama tetap utuh dan bisa dipakai.
    Future<void> expectRejected(
      String sourcePath,
      InvalidBackupReason reason,
    ) async {
      await expectLater(
        service.restoreFrom(sourcePath),
        throwsA(
          isA<InvalidBackupException>().having(
            (error) => error.reason,
            'reason',
            reason,
          ),
        ),
      );

      // Database lama belum ditutup dan isinya tidak berubah.
      final products = await ProductRepository(database).getAllProducts();
      expect(products.map((product) => product.name), ['Nugget']);
      expect(File('$databasePath.restore_tmp').existsSync(), false);
    }

    test('menolak file teks biasa', () async {
      await seed(database);
      final file = File('${workDirectory.path}/catatan.txt')
        ..writeAsStringSync('ini bukan database ' * 20);

      await expectRejected(file.path, InvalidBackupReason.notDatabase);
    });

    test('menolak file kosong dan file yang terlalu pendek', () async {
      await seed(database);
      final empty = File('${workDirectory.path}/kosong.sqlite')
        ..writeAsBytesSync(Uint8List(0));
      final tiny = File('${workDirectory.path}/pendek.sqlite')
        ..writeAsStringSync('SQLite format 3');

      await expectRejected(empty.path, InvalidBackupReason.notDatabase);
      await expectRejected(tiny.path, InvalidBackupReason.notDatabase);
    });

    test('menolak database yang bukan milik aplikasi ini', () async {
      await seed(database);
      // Meniru database lain: nomor versinya 0 (tidak pernah diatur aplikasi ini).
      await service.createBackup();
      final foreignPath = saveSharedBackup('asing.sqlite');
      final foreign = openDatabase(foreignPath);
      await foreign.customStatement('PRAGMA user_version = 0');
      await foreign.close();

      await expectRejected(foreignPath, InvalidBackupReason.notFromThisApp);
    });

    test('menolak database yang tabelnya tidak lengkap', () async {
      await seed(database);
      await service.createBackup();
      final incompletePath = saveSharedBackup('tidak_lengkap.sqlite');
      final incomplete = openDatabase(incompletePath);
      await incomplete.customStatement('DROP TABLE period_balances');
      await incomplete.close();

      await expectRejected(incompletePath, InvalidBackupReason.notFromThisApp);
    });

    test('menolak backup dari versi aplikasi yang lebih baru', () async {
      await seed(database);
      await service.createBackup();
      final newerPath = saveSharedBackup('baru.sqlite');
      final newer = openDatabase(newerPath);
      await newer.customStatement('PRAGMA user_version = 99');
      await newer.close();

      await expectRejected(newerPath, InvalidBackupReason.newerVersion);
    });

    test('menolak file backup yang terpotong (rusak)', () async {
      await seed(database);
      await service.createBackup();
      final bytes = sharer.shared.single.bytes;
      final truncated = File('${workDirectory.path}/rusak.sqlite')
        ..writeAsBytesSync(bytes.sublist(0, 4096 + 100));

      await expectRejected(truncated.path, InvalidBackupReason.damaged);
    });

    test('file yang tidak ada ditolak tanpa mengubah data', () async {
      await seed(database);

      await expectLater(
        service.restoreFrom('${workDirectory.path}/tidak_ada.sqlite'),
        throwsA(isA<FileSystemException>()),
      );

      final products = await ProductRepository(database).getAllProducts();
      expect(products, hasLength(1));
    });
  });
}
