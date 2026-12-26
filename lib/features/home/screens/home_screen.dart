import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../data/calculators/balance_calculator.dart';
import '../../../data/database/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../cash_book/providers/cash_book_providers.dart';
import '../../cash_book/screens/cash_book_screen.dart';
import '../widgets/home_summary.dart';

/// Tab Beranda: saldo saat ini, ringkasan hari ini, dan tombol ke Buku Kas.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Membuka layar Buku Kas.
  void _openCashBook(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CashBookScreen()));
  }

  /// Mengambil transaksi yang terjadi pada hari ini dari Buku Kas bulan ini.
  List<CashTransaction> _todayTransactions(CashBookMonth month) {
    final now = DateTime.now();
    return month.rows
        .map((row) => row.transaction)
        .where(
          (t) =>
              t.date.year == now.year &&
              t.date.month == now.month &&
              t.date.day == now.day,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final monthData = ref.watch(cashBookMonthProvider(thisMonth));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabHome)),
      body: monthData.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text(AppStrings.loadError)),
        data: (month) {
          final today = _todayTransactions(month);
          return ListView(
            padding: const EdgeInsets.all(AppSizes.spacing),
            children: [
              HomeSummary(
                currentBalance: month.closingBalance,
                todayMoneyIn: BalanceCalculator.totalMoneyIn(today),
                todayMoneyOut: BalanceCalculator.totalMoneyOut(today),
              ),
              const SizedBox(height: AppSizes.spacing * 2),
              ElevatedButton(
                onPressed: () => _openCashBook(context),
                child: const Text(AppStrings.openCashBook),
              ),
            ],
          );
        },
      ),
    );
  }
}
