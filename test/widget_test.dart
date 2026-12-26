import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/core/app_strings.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers/test_app.dart';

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

  /// Mencari teks judul di AppBar (supaya tidak tertukar dengan label tab).
  Finder appBarTitle(String title) {
    return find.descendant(of: find.byType(AppBar), matching: find.text(title));
  }

  /// Mencari label tab di NavigationBar.
  Finder tabLabel(String label) {
    return find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );
  }

  /// Menekan label tab di NavigationBar.
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(tabLabel(label));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan empat tab berbahasa Indonesia', (tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();

    for (final label in [
      AppStrings.tabHome,
      AppStrings.tabRecord,
      AppStrings.tabReport,
      AppStrings.tabMore,
    ]) {
      expect(tabLabel(label), findsOneWidget);
    }
  });

  testWidgets('pindah antar tab menampilkan layar yang sesuai', (tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();

    // Tab pertama yang terbuka adalah Beranda.
    expect(appBarTitle(AppStrings.tabHome), findsOneWidget);

    await tapTab(tester, AppStrings.tabRecord);
    expect(appBarTitle(AppStrings.tabRecord), findsOneWidget);

    await tapTab(tester, AppStrings.tabReport);
    expect(appBarTitle(AppStrings.tabReport), findsOneWidget);

    await tapTab(tester, AppStrings.tabMore);
    expect(appBarTitle(AppStrings.tabMore), findsOneWidget);
  });

  testWidgets('pesan sementara hilang saat pindah tab', (tester) async {
    await tester.pumpWidget(buildTestApp(database));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(NavigationBar)))
        .showSnackBar(const SnackBar(content: Text('Catatan tersimpan.')));
    await tester.pump();
    expect(find.text('Catatan tersimpan.'), findsOneWidget);

    await tapTab(tester, AppStrings.tabRecord);

    expect(find.text('Catatan tersimpan.'), findsNothing);
  });
}
