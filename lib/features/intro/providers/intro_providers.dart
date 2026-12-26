import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database_location.dart';
import '../../../data/services/intro_service.dart';

/// Pencatat status petunjuk layar pertama. Test mengganti ini dengan tiruan.
final introServiceProvider = Provider<IntroService>((ref) {
  return IntroService(resolveDatabasePath: databaseFilePath);
});

/// True kalau petunjuk layar pertama sudah pernah dilihat.
///
/// Setelah petunjuk ditutup, panggil `ref.invalidate(introSeenProvider)`.
final introSeenProvider = FutureProvider<bool>((ref) {
  return ref.watch(introServiceProvider).hasSeenIntro();
});
