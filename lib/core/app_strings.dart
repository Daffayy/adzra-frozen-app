/// Semua teks yang tampil di layar dikumpulkan di sini.
///
/// Kalau ingin mengubah tulisan di aplikasi, cukup ubah di file ini.
/// Jangan menulis teks UI langsung di dalam widget.
class AppStrings {
  const AppStrings._();

  /// Nama aplikasi.
  static const String appName = 'Buku Kas Frozen Food';

  // Nama empat tab di navigasi bawah.
  static const String tabHome = 'Beranda';
  static const String tabRecord = 'Catat';
  static const String tabReport = 'Laporan';
  static const String tabMore = 'Lainnya';

  /// Teks sementara untuk layar yang belum dibuat.
  static const String comingSoon = 'Halaman ini sedang disiapkan.';

  // Umum.
  static const String save = 'Simpan';
  static const String cancel = 'Batal';
  static const String loadError =
      'Data tidak bisa dimuat. Coba tutup lalu buka aplikasi lagi.';

  // Beranda.
  static const String currentBalance = 'Saldo Saat Ini';
  static const String todayMoneyIn = 'Uang Masuk Hari Ini';
  static const String todayMoneyOut = 'Uang Keluar Hari Ini';
  static const String openCashBook = 'Lihat Buku Kas';

  // Buku Kas.
  static const String cashBookTitle = 'Buku Kas';
  static const String previousMonth = 'Bulan sebelumnya';
  static const String nextMonth = 'Bulan berikutnya';
  static const String openingBalance = 'Saldo Awal';
  static const String openingBalanceAuto =
      'Terisi otomatis dari saldo akhir bulan lalu';
  static const String openingBalanceManual = 'Diisi oleh Anda';
  static const String changeButton = 'Ubah';
  static const String closingBalance = 'Saldo Akhir';
  static const String emptyMonth = 'Belum ada transaksi di bulan ini.';
  static const String moneyInLabel = 'Masuk';
  static const String moneyOutLabel = 'Keluar';
  static const String balanceLabel = 'Saldo';

  // Nama jenis transaksi (dipakai kalau keterangan kosong).
  static const String typeSale = 'Penjualan';
  static const String typeCapital = 'Tambah modal';
  static const String typeExpense = 'Pengeluaran';

  // Laporan.
  static const String periodDaily = 'Harian';
  static const String periodWeekly = 'Mingguan';
  static const String periodMonthly = 'Bulanan';
  static const String previousPeriod = 'Periode sebelumnya';
  static const String nextPeriod = 'Periode berikutnya';
  static const String reportTotalIn = 'Total Uang Masuk';
  static const String reportTotalOut = 'Total Uang Keluar';
  static const String reportDifference = 'Selisih (Masuk - Keluar)';
  static const String reportClosingBalance = 'Saldo Akhir';
  static const String reportEmpty = 'Belum ada transaksi di periode ini.';
  static const String chartTitle = 'Grafik Uang Masuk dan Keluar';
  static const String chartLegendIn = 'Hijau: uang masuk';
  static const String chartLegendOut = 'Merah: uang keluar';

  // Petunjuk layar pertama.
  static const String introTitle = 'Selamat Datang';
  static const String introWelcome =
      'Aplikasi ini menggantikan buku kas tulis Anda. Ikuti langkah singkat '
      'ini supaya siap dipakai.';
  static const String introStepProductsTitle = '1. Isi daftar produk';
  static const String introStepProducts =
      'Buka tab Lainnya, pilih Daftar Produk, lalu tambahkan produk beserta '
      'harga dan stoknya.';
  static const String introStepBalanceTitle = '2. Isi saldo awal';
  static const String introStepBalance =
      'Di Beranda, tekan Lihat Buku Kas, lalu tekan Ubah pada Saldo Awal dan '
      'isi sesuai uang di buku Anda.';
  static const String introStepRecordTitle = '3. Catat setiap hari';
  static const String introStepRecord =
      'Buka tab Catat untuk mencatat penjualan, uang keluar, atau tambah modal.';
  static const String introStepReportTitle = '4. Lihat laporan';
  static const String introStepReport =
      'Buka tab Laporan untuk melihat total harian, mingguan, atau bulanan, '
      'dan kirim sebagai PDF atau Excel.';
  static const String introStepBackupTitle = '5. Backup tiap minggu';
  static const String introStepBackup =
      'Data hanya ada di ponsel ini. Buka tab Lainnya, pilih Backup dan '
      'Pulihkan Data, lalu kirim file backup ke WhatsApp atau Google Drive.';
  static const String introStart = 'Mengerti, Mulai';

  // Backup dan pulihkan data.
  static const String backupMenu = 'Backup dan Pulihkan Data';
  static const String backupTitle = 'Backup dan Pulihkan Data';
  static const String backupNow = 'Backup Sekarang';
  static const String restoreNow = 'Pulihkan dari Backup';
  static const String lastBackupLabel = 'Backup terakhir';
  static const String neverBackedUp = 'Belum pernah backup';
  static const String backupReminderNever =
      'Data hanya ada di ponsel ini. Lakukan backup supaya data tetap aman '
      'kalau ponsel hilang atau rusak.';
  static const String backupReminderOld =
      'Sudah lebih dari 7 hari sejak backup terakhir. Lakukan backup sekarang.';
  static const String backupHint =
      'Kirim file backup ke WhatsApp, Google Drive, atau email milik Anda '
      'untuk disimpan.';
  static const String backupError = 'Backup gagal dibuat. Coba lagi.';
  static const String restoreConfirmTitle = 'Pulihkan data?';
  static const String restoreConfirmMessage =
      'Semua catatan di ponsel ini akan DIGANTI dengan isi file backup. '
      'Catatan yang dibuat setelah backup itu akan hilang.';
  static const String restoreConfirmYes = 'Ya, Pulihkan';
  static const String restoreSuccess = 'Data berhasil dipulihkan.';
  static const String restoreInvalidFile =
      'File ini bukan backup Buku Kas yang benar.';
  static const String restoreNewerVersion =
      'File backup ini dibuat oleh versi aplikasi yang lebih baru. '
      'Perbarui aplikasi dulu.';
  static const String restoreDamaged =
      'File backup rusak dan tidak bisa dipakai.';
  static const String restoreError =
      'Data gagal dipulihkan. Data lama tidak diubah.';

  // Ekspor laporan.
  static const String exportPdf = 'Kirim PDF';
  static const String exportExcel = 'Kirim Excel';
  static const String exportError =
      'Laporan gagal dibuat atau dikirim. Coba lagi.';
  static const String descriptionLabel = 'Keterangan';
  static const String totalLabel = 'Total';

  // Tab Catat.
  static const String recordExpense = 'Uang Keluar';
  static const String recordCapital = 'Tambah Modal';

  // Form catat dan ubah transaksi.
  static const String expenseFormTitle = 'Catat Uang Keluar';
  static const String capitalFormTitle = 'Catat Tambah Modal';
  static const String editExpenseTitle = 'Ubah Uang Keluar';
  static const String editCapitalTitle = 'Ubah Tambah Modal';
  static const String dateLabel = 'Tanggal';
  static const String amountLabel = 'Jumlah uang';
  static const String noteLabel = 'Keterangan (boleh dikosongkan)';
  static const String amountInvalid = 'Masukkan jumlah uang lebih dari 0.';
  static const String saved = 'Catatan tersimpan.';
  static const String deleted = 'Catatan dihapus.';
  static const String saveTransactionError =
      'Catatan gagal disimpan. Coba lagi.';
  static const String deleteTransactionError =
      'Catatan gagal dihapus. Coba lagi.';
  static const String delete = 'Hapus';
  static const String deleteConfirmTitle = 'Hapus catatan ini?';
  static const String deleteConfirmMessage =
      'Catatan akan dihapus dan saldo dihitung ulang.';

  // Tab Lainnya.
  static const String productMenu = 'Daftar Produk';

  // Penjualan.
  static const String orderTypeLabel = 'Jenis pesanan';
  static const String orderTypeWalkIn = 'Datang ke toko';
  static const String orderTypeDelivery = 'Diantar (delivery)';
  static const String recordSale = 'Penjualan';
  static const String saleFormTitle = 'Catat Penjualan';
  static const String editSaleTitle = 'Ubah Penjualan';
  static const String addSaleProduct = 'Tambah Produk';
  static const String selectProductTitle = 'Pilih Produk';
  static const String noActiveProducts =
      'Belum ada produk aktif. Tambahkan produk di menu Lainnya.';
  static const String allProductsAdded = 'Semua produk sudah dipilih.';
  static const String saleQuantityLabel = 'Jumlah';
  static const String saleUnitPriceLabel = 'Harga satuan';
  static const String saleSubtotal = 'Subtotal';
  static const String saleTotal = 'Total';
  static const String removeLine = 'Keluarkan produk dari daftar';
  static const String noSaleItems = 'Pilih minimal satu produk.';
  static const String saleLineInvalid =
      'Isi jumlah dan harga setiap produk dengan benar.';

  /// Pesan kalau stok produk tidak cukup untuk penjualan.
  static String insufficientStock(String name, int available, String unit) {
    return 'Stok $name tidak cukup. Sisa stok: $available $unit.';
  }

  // Produk.
  static const String productListTitle = 'Daftar Produk';
  static const String addProduct = 'Tambah Produk';
  static const String addProductTitle = 'Tambah Produk';
  static const String editProductTitle = 'Ubah Produk';
  static const String emptyProducts =
      'Belum ada produk. Tekan "Tambah Produk" untuk mulai.';
  static const String productNameLabel = 'Nama produk';
  static const String productUnitLabel = 'Satuan (contoh: pcs, pack)';
  static const String productPriceLabel = 'Harga jual';
  static const String initialStockLabel = 'Stok awal';
  static const String currentStockLabel = 'Stok saat ini';
  static const String nameInvalid = 'Nama produk tidak boleh kosong.';
  static const String unitInvalid = 'Satuan tidak boleh kosong.';
  static const String priceInvalid = 'Masukkan harga lebih dari 0.';
  static const String stockInvalid = 'Masukkan jumlah stok yang benar.';
  static const String stockText = 'Stok';
  static const String inactiveLabel = 'Nonaktif';
  static const String deactivateProduct = 'Nonaktifkan Produk';
  static const String activateProduct = 'Aktifkan Kembali Produk';
  static const String productSaved = 'Produk tersimpan.';
  static const String productSaveError = 'Produk gagal disimpan. Coba lagi.';

  // Pembelian stok dari supplier (di form uang keluar).
  static const String purchaseSectionTitle =
      'Beli stok barang (boleh dikosongkan)';
  static const String purchasePickProduct = 'Pilih Produk';
  static const String purchaseQuantityLabel = 'Jumlah barang yang dibeli';
  static const String purchaseQuantityInvalid =
      'Masukkan jumlah barang lebih dari 0.';
  static const String purchaseRemoveProduct = 'Batalkan pilihan produk';
  static const String noProductsToPick =
      'Belum ada produk aktif. Tambahkan produk di menu Lainnya.';

  /// Pesan kalau perubahan pembelian stok membuat stok minus.
  static String cannotReverseStock(String name, int available, String unit) {
    return 'Stok $name sekarang $available $unit. Tidak cukup untuk '
        'membatalkan atau mengurangi pembelian ini karena sebagian barangnya '
        'sudah terjual.';
  }

  // Ubah saldo awal.
  static const String editOpeningTitle = 'Ubah Saldo Awal';
  static const String openingBalanceHint = 'Masukkan saldo awal (angka saja)';
  static const String invalidNumber = 'Masukkan angka yang benar.';
  static const String saveError = 'Saldo awal gagal disimpan. Coba lagi.';
}
