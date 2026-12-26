import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/app.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/core/formatters.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/providers/data_providers.dart';
import 'package:frozen_food_app/data/services/backup_service.dart';
import 'package:frozen_food_app/features/intro/providers/intro_providers.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fake_backup.dart';

void main() {
  late FakeBackupService service;
  late FakeBackupFilePicker picker;

  /// Berapa kali database dibuat. Naik menjadi 2 setelah restore berhasil.
  var databaseCreations = 0;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    databaseCreations = 0;
    service = FakeBackupService(AppDatabase(NativeDatabase.memory()));
    picker = FakeBackupFilePicker();
  });

  /// Membuka aplikasi, lalu layar Backup dan Pulihkan Data lewat tab Lainnya.
  Future<void> openBackupScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWith((ref) {
            databaseCreations++;
            final database = AppDatabase(NativeDatabase.memory());
            ref.onDispose(database.close);
            return database;
          }),
          introSeenProvider.overrideWith((ref) => true),
          backupServiceProvider.overrideWithValue(service),
          backupFilePickerProvider.overrideWithValue(picker),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(AppStrings.tabMore),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.backupMenu));
    await tester.pumpAndSettle();
  }

  /// Menekan Pulihkan dari Backup lalu menjawab dialog konfirmasi.
  Future<void> tapRestore(WidgetTester tester, {required bool confirm}) async {
    await tester.tap(find.text(AppStrings.restoreNow));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.restoreConfirmTitle), findsOneWidget);
    await tester.tap(
      find.text(confirm ? AppStrings.restoreConfirmYes : AppStrings.cancel),
    );
    await tester.pumpAndSettle();
  }

  group('status backup', () {
    testWidgets('belum pernah backup menampilkan pengingat', (tester) async {
      await openBackupScreen(tester);

      expect(find.text(AppStrings.neverBackedUp), findsOneWidget);
      expect(find.text(AppStrings.backupReminderNever), findsOneWidget);
    });

    testWidgets('backup baru menampilkan tanggal tanpa pengingat', (
      tester,
    ) async {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      service.lastBackup = twoDaysAgo;
      await openBackupScreen(tester);

      expect(find.text(formatDate(twoDaysAgo)), findsOneWidget);
      expect(find.text(AppStrings.backupReminderNever), findsNothing);
      expect(find.text(AppStrings.backupReminderOld), findsNothing);
    });

    testWidgets('backup lebih dari 7 hari lalu menampilkan pengingat', (
      tester,
    ) async {
      final tenDaysAgo = DateTime.now().subtract(const Duration(days: 10));
      service.lastBackup = tenDaysAgo;
      await openBackupScreen(tester);

      expect(find.text(formatDate(tenDaysAgo)), findsOneWidget);
      expect(find.text(AppStrings.backupReminderOld), findsOneWidget);
    });
  });

  group('backup sekarang', () {
    testWidgets('membuat backup dan memperbarui tanggal terakhir', (
      tester,
    ) async {
      await openBackupScreen(tester);

      await tester.tap(find.text(AppStrings.backupNow));
      await tester.pumpAndSettle();

      expect(service.backupCalls, 1);
      expect(find.text(formatDate(DateTime.now())), findsOneWidget);
      expect(find.text(AppStrings.backupReminderNever), findsNothing);
    });

    testWidgets('kegagalan menampilkan pesan ramah', (tester) async {
      service.backupFails = true;
      await openBackupScreen(tester);

      await tester.tap(find.text(AppStrings.backupNow));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.backupError), findsOneWidget);
      expect(find.text(AppStrings.neverBackedUp), findsOneWidget);
    });
  });

  group('pulihkan dari backup', () {
    testWidgets('membatalkan dialog tidak membuka pemilih file', (
      tester,
    ) async {
      await openBackupScreen(tester);

      await tapRestore(tester, confirm: false);

      expect(picker.calls, 0);
      expect(service.restoredPaths, isEmpty);
    });

    testWidgets('membatalkan pemilih file tidak mengubah data', (tester) async {
      picker.pickedPath = null;
      await openBackupScreen(tester);

      await tapRestore(tester, confirm: true);

      expect(picker.calls, 1);
      expect(service.restoredPaths, isEmpty);
      expect(databaseCreations, 1);
    });

    testWidgets('berhasil: file dipakai dan database dibuat ulang', (
      tester,
    ) async {
      picker.pickedPath = '/tmp/pilihan.sqlite';
      await openBackupScreen(tester);
      expect(databaseCreations, 1);

      await tapRestore(tester, confirm: true);

      expect(service.restoredPaths, ['/tmp/pilihan.sqlite']);
      expect(find.text(AppStrings.restoreSuccess), findsOneWidget);

      // Layar yang sedang tidak terlihat (seperti Beranda) dijeda oleh Riverpod
      // dan baru memuat ulang saat dibuka lagi. Saat itu database baru dibuka.
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(AppStrings.tabHome),
        ),
      );
      await tester.pumpAndSettle();
      expect(databaseCreations, 2);
    });

    testWidgets('file yang salah ditolak dengan pesan yang sesuai', (
      tester,
    ) async {
      final cases = {
        InvalidBackupReason.notDatabase: AppStrings.restoreInvalidFile,
        InvalidBackupReason.notFromThisApp: AppStrings.restoreInvalidFile,
        InvalidBackupReason.newerVersion: AppStrings.restoreNewerVersion,
        InvalidBackupReason.damaged: AppStrings.restoreDamaged,
      };

      for (final entry in cases.entries) {
        service.restoreError = InvalidBackupException(entry.key);
        await openBackupScreen(tester);

        await tapRestore(tester, confirm: true);

        expect(find.text(entry.value), findsOneWidget, reason: '${entry.key}');
        // Database tidak dibuat ulang karena data lama tidak diubah.
        expect(databaseCreations, 1, reason: '${entry.key}');

        // Mulai ulang aplikasi untuk kasus berikutnya.
        await tester.pumpWidget(const SizedBox());
        databaseCreations = 0;
      }
    });

    testWidgets('kegagalan lain menampilkan pesan umum', (tester) async {
      service.restoreError = const FileSystemException('disk penuh');
      await openBackupScreen(tester);

      await tapRestore(tester, confirm: true);

      expect(find.text(AppStrings.restoreError), findsOneWidget);
    });
  });
}
