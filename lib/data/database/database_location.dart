import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Nama file database di ponsel.
///
/// Sama dengan nama bawaan `drift_flutter` untuk database "frozen_food",
/// supaya data yang sudah tersimpan sebelumnya tetap terbaca.
const String databaseFileName = 'frozen_food.sqlite';

/// Lokasi lengkap file database di ponsel.
Future<String> databaseFilePath() async {
  final directory = await getApplicationDocumentsDirectory();
  return '${directory.path}${Platform.pathSeparator}$databaseFileName';
}
