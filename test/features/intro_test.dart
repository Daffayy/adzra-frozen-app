import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/app.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/providers/data_providers.dart';
import 'package:frozen_food_app/data/services/intro_service.dart';
import 'package:frozen_food_app/features/intro/providers/intro_providers.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Pencatat petunjuk tiruan: status disimpan di memori, bukan di file.
class FakeIntroService extends IntroService {
  FakeIntroService({this.seen = false})
    : super(resolveDatabasePath: () async => '');

  bool seen;

  @override
  Future<bool> hasSeenIntro() async => seen;

  @override
  Future<void> markIntroSeen() async {
    seen = true;
  }
}

/// Pencatat petunjuk yang selalu gagal membaca status.
class BrokenIntroService extends FakeIntroService {
  @override
  Future<bool> hasSeenIntro() async => throw StateError('tidak terbaca');
}

void main() {
  late AppDatabase database;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> openApp(WidgetTester tester, IntroService intro) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          introServiceProvider.overrideWithValue(intro),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('pertama kali dibuka: petunjuk tampil dengan lima langkah', (
    tester,
  ) async {
    await openApp(tester, FakeIntroService());

    expect(find.text(AppStrings.introTitle), findsOneWidget);
    for (final title in [
      AppStrings.introStepProductsTitle,
      AppStrings.introStepBalanceTitle,
      AppStrings.introStepRecordTitle,
      AppStrings.introStepReportTitle,
      AppStrings.introStepBackupTitle,
    ]) {
      // Daftar bisa menggulir, jadi digulir dulu sampai judul langkah terlihat.
      await tester.scrollUntilVisible(find.text(title), 200);
      expect(find.text(title), findsOneWidget);
    }
    // Layar utama belum tampil.
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('menekan Mengerti membuka layar utama dan mencatat statusnya', (
    tester,
  ) async {
    final intro = FakeIntroService();
    await openApp(tester, intro);

    await tester.tap(find.text(AppStrings.introStart));
    await tester.pumpAndSettle();

    expect(intro.seen, true);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(AppStrings.introTitle), findsNothing);
  });

  testWidgets('sudah pernah dilihat: langsung ke layar utama', (tester) async {
    await openApp(tester, FakeIntroService(seen: true));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(AppStrings.introTitle), findsNothing);
  });

  testWidgets(
    'status tidak terbaca: tidak menghalangi, langsung ke layar utama',
    (tester) async {
      await openApp(tester, BrokenIntroService());

      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );
}
