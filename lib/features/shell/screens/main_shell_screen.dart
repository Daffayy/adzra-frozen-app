import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../home/screens/home_screen.dart';
import '../../more/screens/more_screen.dart';
import '../../record/screens/record_screen.dart';
import '../../report/screens/report_screen.dart';

/// Kerangka utama aplikasi: satu layar dengan empat tab di bagian bawah.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  /// Nomor tab yang sedang dibuka (0 = Beranda).
  int _selectedIndex = 0;

  /// Layar untuk tiap tab. Urutannya harus sama dengan `_destinations`.
  static const List<Widget> _screens = [
    HomeScreen(),
    RecordScreen(),
    ReportScreen(),
    MoreScreen(),
  ];

  /// Tombol tab di bagian bawah. Setiap tab punya ikon dan teks.
  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: AppStrings.tabHome,
    ),
    NavigationDestination(
      icon: Icon(Icons.edit_note_outlined),
      selectedIcon: Icon(Icons.edit_note),
      label: AppStrings.tabRecord,
    ),
    NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: AppStrings.tabReport,
    ),
    NavigationDestination(
      icon: Icon(Icons.menu),
      selectedIcon: Icon(Icons.menu_open),
      label: AppStrings.tabMore,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga isi tiap tab tetap ada saat pindah tab.
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        destinations: _destinations,
        onDestinationSelected: (index) {
          // Pesan lama (misalnya "Catatan tersimpan.") dihapus saat pindah tab,
          // supaya tidak menutupi tombol di layar yang baru.
          ScaffoldMessenger.of(context).clearSnackBars();
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}
