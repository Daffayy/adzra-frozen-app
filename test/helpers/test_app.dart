import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frozen_food_app/app.dart';
import 'package:frozen_food_app/data/database/app_database.dart';
import 'package:frozen_food_app/data/exporters/file_sharer.dart';
import 'package:frozen_food_app/data/providers/data_providers.dart';
import 'package:frozen_food_app/features/intro/providers/intro_providers.dart';

/// Membuat aplikasi untuk test dengan database di memori (bukan database asli).
///
/// Kalau [fileSharer] diisi, dipakai sebagai pengganti menu bagikan asli.
Widget buildTestApp(AppDatabase database, {FileSharer? fileSharer}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(database),
      // Petunjuk layar pertama dianggap sudah dilihat, kecuali test menggantinya.
      introSeenProvider.overrideWith((ref) => true),
      if (fileSharer != null) fileSharerProvider.overrideWithValue(fileSharer),
    ],
    child: const App(),
  );
}
