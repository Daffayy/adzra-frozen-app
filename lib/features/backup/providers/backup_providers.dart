import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/data_providers.dart';

/// Waktu backup terakhir. `null` kalau belum pernah backup.
///
/// Setelah backup berhasil, panggil `ref.invalidate(lastBackupProvider)`.
final lastBackupProvider = FutureProvider.autoDispose<DateTime?>((ref) {
  return ref.watch(backupServiceProvider).getLastBackupTime();
});
