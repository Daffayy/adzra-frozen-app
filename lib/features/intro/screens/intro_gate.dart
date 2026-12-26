import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shell/screens/main_shell_screen.dart';
import '../providers/intro_providers.dart';
import 'intro_screen.dart';

/// Pintu masuk aplikasi: menampilkan petunjuk kalau baru pertama kali dibuka,
/// selain itu langsung membuka layar utama.
class IntroGate extends ConsumerWidget {
  const IntroGate({super.key});

  /// Mencatat bahwa petunjuk sudah dilihat, lalu membuka layar utama.
  Future<void> _finishIntro(WidgetRef ref) async {
    await ref.read(introServiceProvider).markIntroSeen();
    ref.invalidate(introSeenProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = ref.watch(introSeenProvider);

    return seen.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      // Kalau status tidak terbaca, jangan menghalangi owner: langsung ke layar utama.
      error: (_, _) => const MainShellScreen(),
      data: (hasSeen) => hasSeen
          ? const MainShellScreen()
          : IntroScreen(onDone: () => _finishIntro(ref)),
    );
  }
}
