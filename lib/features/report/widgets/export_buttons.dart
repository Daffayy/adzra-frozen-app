import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../data/models/report_models.dart';
import '../../../data/providers/data_providers.dart';
import '../../../data/services/report_exporter.dart';

/// Dua tombol besar untuk mengirim laporan sebagai PDF atau Excel.
///
/// Setelah file dibuat, menu bagikan terbuka (WhatsApp, email, dan lainnya).
class ExportButtons extends ConsumerStatefulWidget {
  /// Periode laporan yang dikirim.
  final ReportPeriod period;

  /// False kalau tombol tidak boleh ditekan (misalnya laporan kosong).
  final bool enabled;

  const ExportButtons({super.key, required this.period, required this.enabled});

  @override
  ConsumerState<ExportButtons> createState() => _ExportButtonsState();
}

class _ExportButtonsState extends ConsumerState<ExportButtons> {
  /// True selama file sedang dibuat. Mencegah tombol tertekan dua kali.
  bool _isBusy = false;

  /// Menjalankan satu aksi ekspor, dan menampilkan pesan kalau gagal.
  Future<void> _run(
    Future<void> Function(ReportExporter exporter) action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final exporter = ref.read(reportExporterProvider);

    setState(() => _isBusy = true);
    try {
      await action(exporter);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.exportError)),
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPress = widget.enabled && !_isBusy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: canPress
              ? () => _run((exporter) => exporter.sharePdf(widget.period))
              : null,
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text(AppStrings.exportPdf),
        ),
        const SizedBox(height: AppSizes.spacing),
        ElevatedButton.icon(
          onPressed: canPress
              ? () => _run((exporter) => exporter.shareExcel(widget.period))
              : null,
          icon: const Icon(Icons.table_chart),
          label: const Text(AppStrings.exportExcel),
        ),
      ],
    );
  }
}
