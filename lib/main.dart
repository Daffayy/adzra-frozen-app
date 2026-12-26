import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';

/// Titik awal aplikasi.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Memuat data nama bulan dan hari dalam bahasa Indonesia.
  await initializeDateFormatting('id_ID');
  // ProviderScope dibutuhkan oleh Riverpod (dipakai mulai Task 2).
  runApp(const ProviderScope(child: App()));
}
