import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frozen_food_app/data/services/intro_service.dart';

void main() {
  late Directory workDirectory;
  late IntroService service;

  setUp(() {
    workDirectory = Directory.systemTemp.createTempSync('buku_kas_intro_test');
    service = IntroService(
      resolveDatabasePath: () async =>
          '${workDirectory.path}/frozen_food.sqlite',
    );
  });

  tearDown(() {
    workDirectory.deleteSync(recursive: true);
  });

  test('belum pernah dilihat pada awalnya', () async {
    expect(await service.hasSeenIntro(), false);
  });

  test('setelah ditandai, tercatat sudah dilihat', () async {
    await service.markIntroSeen();

    expect(await service.hasSeenIntro(), true);
  });

  test('menandai dua kali tidak menimbulkan masalah', () async {
    await service.markIntroSeen();
    await service.markIntroSeen();

    expect(await service.hasSeenIntro(), true);
  });
}
