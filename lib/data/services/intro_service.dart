import 'dart:io';

/// Mencatat apakah owner sudah melihat petunjuk singkat di layar pertama.
///
/// Statusnya disimpan di file kecil `intro_seen.txt` di samping database.
class IntroService {
  /// Mengambil lokasi file database. Folder yang sama dipakai untuk file status.
  final Future<String> Function() resolveDatabasePath;

  IntroService({required this.resolveDatabasePath});

  /// True kalau petunjuk sudah pernah dilihat dan ditutup.
  Future<bool> hasSeenIntro() async {
    return (await _statusFile()).exists();
  }

  /// Mencatat bahwa petunjuk sudah dilihat, supaya tidak muncul lagi.
  Future<void> markIntroSeen() async {
    await (await _statusFile()).writeAsString('seen');
  }

  Future<File> _statusFile() async {
    final databaseFile = File(await resolveDatabasePath());
    return File(
      '${databaseFile.parent.path}${Platform.pathSeparator}intro_seen.txt',
    );
  }
}
