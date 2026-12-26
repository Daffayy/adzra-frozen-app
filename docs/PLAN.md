# Rencana Implementasi - Aplikasi Pembukuan Frozen Food

Aplikasi Flutter (Android, offline) untuk menggantikan buku kas tulis milik owner toko frozen food (usia 50 tahun). Satu pengguna, tanpa login, tanpa backend. Data disimpan lokal di perangkat.

## Status Task

- [x] Task 1: Fondasi proyek, tema ramah pengguna, dan penyimpanan plan
- [x] Task 2: Database dan model data
- [x] Task 3: Saldo awal per periode dan Buku Kas
- [x] Task 4: Uang keluar dan tambah modal (nominal)
- [x] Task 5: Produk dan stok
- [x] Task 6: Penjualan per produk
- [x] Task 7: Pembelian dari supplier yang menambah stok
- [x] Task 8: Laporan dan grafik
- [x] Task 9: Ekspor PDF dan Excel
- [x] Task 10: Backup dan restore
- [x] Task 11: Penyempurnaan dan pengujian akhir

## Kebutuhan

- Pengguna tunggal, tanpa login dan tanpa peran. Satu ponsel Android.
- Uang masuk:
  - Penjualan dipilih per produk dan jumlah. Total dihitung otomatis dan stok berkurang.
  - Stok tidak boleh minus. Penjualan ditolak kalau stok kurang.
  - Tambah modal dicatat sebagai uang masuk.
- Uang keluar:
  - Pembelian dari supplier (contoh: NSS, Pecheese, Cinta Fahim, Panca Dimas). Pembelian ini bisa menambah stok.
  - Biaya lain, seperti listrik.
  - Keterangan ditulis bebas, dengan saran otomatis dari nama yang pernah dipakai.
- Saldo awal diatur per periode (bulanan). Saldo berjalan dihitung seperti buku sekarang. Saldo awal bulan baru terisi otomatis dari saldo akhir bulan lalu dan bisa diubah.
- Pembatalan atau penghapusan transaksi mengembalikan stok.
- Laporan harian, mingguan, dan bulanan dengan grafik. Ekspor ke PDF dan Excel.
- Backup dan restore data.
- UI dan UX mudah untuk pengguna usia 50 tahun.
- **Di luar versi pertama (JANGAN dibuat):** harga modal per produk, metode pembayaran, piutang, peringatan stok, login, sinkronisasi, iOS.

## Aturan Kode (wajib dipatuhi di semua task)

1. Kerjakan HANYA yang tertulis di task. Jangan menambah fitur, layar, paket, atau refactor di luar plan. Kalau ada hal yang tidak jelas, pilih opsi paling sederhana dan catat asumsinya di komentar singkat atau di file ini.
2. Pakai hanya paket ini: flutter_riverpod, drift (+ drift_flutter, drift_dev, build_runner), fl_chart, pdf, excel, share_plus, file_picker, intl, path_provider. Tidak boleh menambah paket lain tanpa izin user.
3. Struktur folder tetap: `lib/core/` (tema, formatter, konstanta), `lib/data/` (database drift dan repository), `lib/features/<nama_fitur>/` (berisi `screens/`, `widgets/`, `providers/`). Satu file untuk satu tanggung jawab. Tidak ada file lebih dari sekitar 200 baris.
4. Penamaan: file `snake_case.dart`, kelas `PascalCase`, variabel dan fungsi `camelCase`. Nama dalam kode memakai bahasa Inggris yang jelas. Teks yang tampil di layar memakai bahasa Indonesia dan dikumpulkan di `lib/core/app_strings.dart`.
5. Uang selalu `int` (rupiah), tidak pernah `double`. Format tampilan hanya lewat `formatRupiah` di `lib/core/formatters.dart`.
6. Satu cara untuk satu hal: state management hanya Riverpod, akses data hanya lewat repository (layar tidak boleh memanggil database langsung), perhitungan saldo hanya di satu tempat (satu kelas yang diuji).
7. Setiap kelas dan fungsi publik punya komentar dokumentasi singkat (`///`) berbahasa Indonesia sederhana. Beri komentar "kenapa" untuk logika yang tidak jelas. Pilih kode yang panjang tapi mudah dibaca daripada kode ringkas yang sulit dipahami.
8. Gunakan widget kecil dan bernama jelas. Gunakan `const` bila bisa. Warna dan ukuran hanya diambil dari `lib/core/app_theme.dart`.
9. Tangani error dan data kosong dengan pesan ramah berbahasa Indonesia. Jangan ada `print`, `TODO` tanpa penjelasan, atau kode yang dikomentari dan ditinggalkan.
10. Test-driven: tulis test untuk logika (saldo, stok, agregasi laporan). `flutter analyze` harus bersih dan `flutter test` harus lulus sebelum task dinyatakan selesai.
11. Setiap task meninggalkan aplikasi dalam kondisi bisa dijalankan. Selesaikan satu task penuh, lalu berhenti dan laporkan sebelum lanjut.
12. Perbarui file ini dengan centang status task dan catatan struktur folder.

## Rancangan UI (ramah usia 50 tahun)

- Bahasa Indonesia penuh. Format uang "Rp 1.234.000".
- Huruf besar (minimal 18sp), kontras tinggi, dan tombol minimal 56dp.
- Empat tab di bawah dengan ikon dan teks: Beranda, Catat, Laporan, Lainnya.
- Dua tombol besar di Beranda: "Uang Masuk" (hijau) dan "Uang Keluar" (merah).
- Satu tindakan per layar, keypad angka, dan konfirmasi sebelum hapus.
- Tampilan Buku Kas meniru buku tulis: tanggal, keterangan, masuk, keluar, saldo.

## Arsitektur

Layar Flutter -> Riverpod providers -> Repository -> drift (SQLite).
Modul ekspor PDF/Excel dan backup/restore (salin file database) memakai provider yang sama.

## Struktur Folder (saat ini)

```
lib/
  main.dart                 Titik awal: memuat data tanggal Indonesia, menjalankan App
  app.dart                  MaterialApp: tema, bahasa Indonesia, layar awal
  core/
    app_strings.dart        Semua teks UI
    app_theme.dart          Warna (AppColors), ukuran (AppSizes), tema (AppTheme)
    formatters.dart         formatRupiah, formatMonthYear, formatDate, formatWeekdayShort
    describe_transaction.dart  describeTransaction: teks keterangan transaksi (Buku Kas dan ekspor)
    report_period_label.dart  reportPeriodLabel: nama periode laporan
    validators.dart         parseAmount (nominal > 0) dan parseStock (stok >= 0, kosong = 0)
    widgets/                Widget yang dipakai lebih dari satu fitur
      coming_soon_screen.dart   Layar sementara untuk halaman yang belum dibuat
      date_field.dart           Kolom tanggal dan pemilih tanggal (pickTransactionDate)
      confirm_delete_dialog.dart  Dialog konfirmasi hapus
      form_text_field.dart      Kolom isian form (teks atau angka)
      labeled_amount.dart       Baris label + nominal yang turun baris kalau layar sempit atau huruf besar
      period_selector.dart      Pemilih periode (mundur, nama periode, maju): Buku Kas dan Laporan
      product_picker_sheet.dart Daftar produk untuk dipilih (dipakai penjualan dan beli stok)
  data/
    database/
      tables.dart           Definisi tabel (Products, CashTransactions, TransactionItems, PeriodBalances)
      app_database.dart     Kelas database drift
      app_database.g.dart   File HASIL GENERATE, jangan diedit tangan
      database_location.dart  Lokasi file database di ponsel (frozen_food.sqlite)
    repositories/
      product_repository.dart          Simpan dan baca produk
      transaction_repository.dart      Simpan dan baca transaksi beserta rincian produk
      sale_repository.dart             Penjualan: tambah, ubah, hapus (stok berkurang/kembali)
      cash_entry_repository.dart       Uang keluar dan tambah modal, termasuk pembelian stok opsional
      stock_adjuster.dart              SATU-SATUNYA tempat menambah/mengurangi stok (stok tidak boleh minus)
      period_balance_repository.dart   Simpan dan baca saldo awal per bulan
    providers/
      data_providers.dart   Provider Riverpod untuk database, repository, dan CashBookService
    exporters/
      export_table.dart         Susunan baris tabel ekspor (dipakai PDF dan Excel, isinya selalu sama)
      export_file_name.dart     Nama file ekspor, contoh buku_kas_bulanan_2026-10.pdf
      report_pdf_builder.dart   Membuat file PDF
      report_excel_builder.dart Membuat file Excel (kolom uang berisi angka)
      file_sharer.dart          Pengirim file lewat menu bagikan (share_plus), bisa diganti tiruan di test
    calculators/
      balance_calculator.dart   SATU-SATUNYA tempat perhitungan saldo (saldo awal + masuk - keluar)
      report_calculator.dart    Membagi transaksi ke kelompok batang grafik (harian/mingguan/bulanan)
    models/
      ledger_models.dart    LedgerRow (satu baris Buku Kas) dan CashBookMonth (isi satu bulan)
      report_models.dart    ReportPeriodType, ReportPeriod, ReportBucket, ReportData
      export_ledger.dart    ExportLedger: isi Buku Kas satu periode untuk diekspor
      transaction_line.dart TransactionLine: rincian produk satu transaksi beserta produknya
    services/
      cash_book_service.dart    Menyusun Buku Kas satu bulan, termasuk saldo awal otomatis
      report_service.dart       Menyusun laporan harian, mingguan, bulanan (total dan saldo akhir)
      report_exporter.dart      Membuat file laporan lalu mengirimnya lewat menu bagikan
      intro_service.dart        Mencatat apakah petunjuk layar pertama sudah dilihat (file intro_seen.txt)
      backup_service.dart       Backup (VACUUM INTO) dan restore (periksa file lalu tukar database)
      backup_file_picker.dart   Pemilih file backup (file_picker), bisa diganti tiruan di test
  features/
    shell/screens/main_shell_screen.dart   Kerangka dengan 4 tab di bawah
    home/                                  Tab Beranda: saldo saat ini, ringkasan hari ini
      screens/home_screen.dart
      widgets/home_summary.dart
    cash_book/                             Layar Buku Kas (dibuka dari tombol di Beranda)
      providers/cash_book_providers.dart   Bulan yang dipilih dan isi Buku Kas per bulan
      providers/refresh_money_data.dart    refreshMoneyData: muat ulang Buku Kas, Beranda, dan Laporan
      screens/cash_book_screen.dart
      widgets/                             month_selector, opening_balance_card,
                                           edit_opening_balance_dialog, ledger_row_tile,
                                           cash_book_content
    record/                                Tab Catat dan form catat transaksi
      providers/record_providers.dart      Saran keterangan dari nama yang pernah dipakai
      screens/record_screen.dart           Tab Catat: tombol Penjualan, Uang Keluar, dan Tambah Modal
      screens/transaction_form_screen.dart Form catat, ubah, dan hapus (nominal)
      widgets/                             transaction_form_body (tampilan form), note_field,
                                           stock_purchase_section, stock_purchase_draft
    report/                                Tab Laporan
      providers/report_providers.dart      Periode yang dipilih dan isi laporan
      screens/report_screen.dart           Tab Laporan: pilih periode, ringkasan, grafik
      widgets/                             period_type_selector, report_summary, report_bar_chart,
                                           period_labels (label batang), export_buttons (Kirim PDF/Excel)
    more/screens/more_screen.dart          Tab Lainnya: menu Daftar Produk dan Backup
    intro/                                 Petunjuk singkat di layar pertama
      providers/intro_providers.dart       introSeenProvider
      screens/intro_gate.dart              Pintu masuk: petunjuk (kalau pertama kali) atau layar utama
      screens/intro_screen.dart            Lima langkah singkat dan tombol Mengerti, Mulai
      widgets/intro_step.dart
    backup/                                Backup dan pulihkan data
      providers/backup_providers.dart      lastBackupProvider (waktu backup terakhir)
      screens/backup_screen.dart           Tombol Backup Sekarang dan Pulihkan dari Backup
      widgets/                             backup_status_card (tanggal dan pengingat),
                                           confirm_restore_dialog
    product/                               Daftar produk dan stok
      providers/product_providers.dart     productsProvider (semua produk)
      screens/product_list_screen.dart     Daftar produk dengan stok dan harga
      screens/product_form_screen.dart     Tambah, ubah, nonaktifkan produk
      widgets/product_tile.dart
    sale/                                  Form penjualan per produk
      screens/sale_form_screen.dart        Logika form: simpan, ubah, hapus penjualan
      widgets/                             sale_form_body (tampilan), sale_line_card,
                                           sale_line_draft (isian satu produk),
                                           order_type_selector (datang ke toko / diantar)
test/
  core/formatters_test.dart   Test formatter Rupiah dan tanggal
  widget_test.dart            Test navigasi 4 tab
  data/repositories_test.dart Test repository dengan database di memori
  data/balance_calculator_test.dart   Test perhitungan saldo
  data/cash_book_service_test.dart    Test Buku Kas bulanan dan saldo awal otomatis
  features/cash_book_screen_test.dart Test layar Beranda dan Buku Kas
  features/transaction_form_test.dart Test form catat, ubah, hapus, dan saran keterangan
  core/validators_test.dart   Test parseAmount dan parseStock
  features/product_test.dart  Test daftar dan form produk
  features/sale_form_test.dart Test form penjualan
  data/sale_repository_test.dart Test penjualan dan aturan stok
  data/cash_entry_repository_test.dart Test uang keluar, tambah modal, dan pembelian stok
  data/report_test.dart       Test periode, kelompok grafik, dan laporan
  data/order_type_test.dart   Test jenis pesanan, tampilannya, dan migrasi database v1 ke v2
  data/export_test.dart       Test isi file PDF/Excel, nama file, dan pengiriman
  data/backup_service_test.dart Test backup, restore, dan penolakan file yang salah
  features/backup_screen_test.dart Test layar backup (dengan layanan tiruan)
  helpers/fake_file_sharer.dart Pengirim file tiruan untuk test
  helpers/fake_backup.dart    Layanan backup dan pemilih file tiruan untuk test
  data/intro_service_test.dart Test pencatat petunjuk
  features/intro_test.dart    Test petunjuk layar pertama
  accessibility/large_text_test.dart Semua layar di layar sempit (360) dengan huruf 2x
  integration/main_flow_test.dart Alur harian owner dari petunjuk sampai backup
  features/report_screen_test.dart Test tab Laporan
  features/stock_purchase_test.dart Test beli stok di form uang keluar
  helpers/test_app.dart       Membuat aplikasi dengan database di memori untuk test layar
```

### Cara membuat ulang file generate drift

Setiap kali `tables.dart` atau `app_database.dart` diubah, jalankan:

```bash
dart run build_runner build
```

Folder `data/`, `widgets/`, dan `providers/` per fitur dibuat saat dibutuhkan (mulai Task 2), supaya tidak ada folder kosong.

## Asumsi dan Catatan

- Harga jual di produk adalah harga default. Harga bisa diubah saat transaksi, dan harga yang terpakai disimpan di transaksi.
- Pembelian stok boleh tanpa memilih produk, kalau owner hanya ingin mencatat uang keluar.
- `flutter_localizations` (paket bawaan Flutter SDK, bukan paket pihak ketiga) ditambahkan di Task 1 supaya komponen bawaan seperti pemilih tanggal tampil berbahasa Indonesia.
- Task 1: layar tab masih berupa `ComingSoonScreen` dan akan diganti di task berikutnya.
- Task 1: `ProviderScope` Riverpod sudah dipasang di `main.dart`.
- Task 2: kelas data transaksi bernama `CashTransaction` (bukan `Transaction`) supaya tidak tertukar dengan istilah "transaction" milik database.
- Task 2: repository baru menyimpan dan membaca data. Aturan stok (tolak stok minus, kembalikan stok) ditambahkan di Task 6 dan 7.
- Task 2: provider repository belum dipakai layar mana pun. Layar pertama yang memakainya dibuat di Task 3. Karena itu "demo" Task 2 dibuktikan lewat test (`test/data/repositories_test.dart`), bukan lewat layar.
- Task 3: saldo awal otomatis tidak disimpan. Nilainya dihitung setiap kali dari bulan terakhir yang saldo awalnya diisi owner, lalu dihitung maju. Saldo awal yang diisi owner selalu menang.
- Task 3: "Saldo Saat Ini" di Beranda adalah saldo akhir bulan berjalan (semua transaksi bulan ini, termasuk yang bertanggal ke depan).
- Task 3: saldo awal hanya boleh angka bulat 0 atau lebih (maksimal 12 digit). Belum ada layar untuk mencatat transaksi, jadi Buku Kas baru terisi setelah Task 4.
- Task 4: tombol Penjualan di tab Catat ditambahkan di Task 6. Beranda belum diberi tombol Uang Masuk dan Uang Keluar.
- Task 4: keterangan boleh kosong. Kalau kosong, Buku Kas menampilkan nama jenis ("Pengeluaran" atau "Tambah modal").
- Task 4: transaksi diubah atau dihapus dengan menekan barisnya di Buku Kas. Baris penjualan belum bisa ditekan sampai Task 6.
- Task 4: jenis transaksi tidak bisa diubah saat edit. Kalau salah jenis, hapus lalu catat ulang.
- Task 4: tanggal disimpan tanpa jam. Pemilih tanggal membatasi dari 2020 sampai akhir tahun depan.
- Task 5: produk tidak pernah dihapus, hanya dinonaktifkan, supaya riwayat transaksi tetap utuh. Produk nonaktif tetap tampil di daftar dengan tulisan "Nonaktif" dan tidak akan muncul di pilihan penjualan (Task 6).
- Task 5: stok bisa dikoreksi langsung lewat form ubah produk.
- Task 5: nama produk yang sama dua kali belum dicegah (tidak diminta di plan).
- Task 5: satuan terisi "pcs" sebagai isian awal. Harga wajib lebih dari 0. Stok awal yang dikosongkan dianggap 0.
- Task 6: SEMUA perubahan penjualan wajib lewat `SaleRepository`. `TransactionRepository.updateTransaction` dan `deleteTransaction` sengaja melempar error kalau dipakai untuk penjualan, supaya stok tidak lupa diatur.
- Task 6: penjualan, perubahan, dan penghapusan berjalan dalam satu paket database. Kalau stok kurang, semuanya dibatalkan.
- Task 6: saat penjualan diubah, stok lama dikembalikan lebih dulu baru stok baru dikurangi. Jadi menaikkan jumlah boleh sampai batas stok yang tersedia termasuk stok yang dikembalikan.
- Task 6: penjualan tidak punya kolom keterangan. Di Buku Kas ditampilkan tulisan "Penjualan".
- Task 6: daftar pilihan produk hanya berisi produk aktif yang belum dipilih di penjualan itu. Produk nonaktif yang sudah ada di penjualan lama tetap tampil saat penjualan itu diubah.
- Task 6: harga satuan terisi dari harga jual produk dan bisa diubah per penjualan. Harga yang dipakai disimpan di rincian.
- Task 6: `FormTextField`, `DateField`, dan `confirmDelete` dipindah ke `lib/core/widgets/` karena dipakai lebih dari satu fitur.
- Task 7: uang keluar boleh menyertakan SATU produk dan jumlahnya. Nominal tetap diisi owner (tidak dihitung dari harga produk). Harga satuan yang tersimpan di rincian hanya catatan: nominal dibagi jumlah, dibulatkan ke bawah.
- Task 7: uang keluar dan tambah modal sekarang lewat `CashEntryRepository`. `updateTransaction` dan `deleteTransaction` dihapus dari `TransactionRepository` supaya hanya ada satu jalur (tidak ada kode yatim).
- Task 7: saat pembelian diubah, stok dihitung dari SELISIH per produk. Jadi menaikkan jumlah tetap boleh walau sebagian barang lama sudah terjual. Menurunkan atau menghapus pembelian ditolak kalau membuat stok minus.
- Task 7: logika tambah dan kurang stok dipindah ke `StockAdjuster` dan dipakai bersama oleh penjualan dan pembelian. `InsufficientStockException` ikut pindah ke file itu.
- Task 7: `SaleLine` diganti nama menjadi `TransactionLine`, dan `getSaleLines` menjadi `TransactionRepository.getLinesOfTransaction`, karena dipakai juga oleh pembelian stok.
- Task 7: tambah modal tidak punya bagian pembelian stok.
- Task 8: minggu dimulai hari Senin dan berakhir hari Minggu.
- Task 8: kelompok grafik: harian satu kelompok, mingguan tujuh kelompok (per hari), bulanan per minggu dalam bulan (tanggal 1-7, 8-14, 15-21, 22-28, 29 sampai akhir bulan).
- Task 8: "Saldo Akhir" laporan adalah saldo pada akhir hari terakhir periode, dihitung dari saldo awal bulan tempat hari itu berada. Minggu yang melewati pergantian bulan tetap benar. Selisih = total masuk - total keluar dan bisa negatif.
- Task 8: grafik tidak punya angka di sumbu kiri. Nominal tiap batang tampil saat batang disentuh, dan angka totalnya ada di ringkasan di atas grafik.
- Task 8: laporan kosong menampilkan ringkasan bernilai 0 dan pesan, tanpa grafik.
- Task 8: `MonthSelector` diganti `PeriodSelector` (di `core/widgets`) agar dipakai Buku Kas dan Laporan. Semua layar yang mengubah uang memanggil `refreshMoneyData(ref)` supaya Buku Kas, Beranda, dan Laporan ikut dimuat ulang.
- Task 8 (rapi-rapi): isi form uang keluar dipisah ke `transaction_form_body.dart` supaya file layarnya lebih pendek.
- Task 9: isi ekspor meniru Buku Kas: baris Saldo awal periode, semua transaksi (tanggal, keterangan, masuk, keluar, saldo), baris Total, dan baris Saldo akhir. PDF dan Excel memakai `ExportTable` yang sama.
- Task 9: kolom uang di Excel berisi angka (bukan teks) supaya bisa dihitung ulang. Di PDF ditulis "Rp 1.234.000".
- Task 9: file tidak disimpan permanen. File dibuat di memori lalu dikirim lewat menu bagikan Android (`XFile.fromData`). Nama file diberikan lewat `fileNameOverrides`.
- Task 9: tombol Kirim PDF dan Kirim Excel tidak aktif kalau periode tidak punya transaksi.
- Task 9: Saldo awal periode ekspor dihitung dari saldo awal bulan tempat hari pertama periode berada. Kalau owner mengisi manual saldo awal bulan berikutnya dengan nilai yang berbeda dari hasil hitungan, pada minggu yang melewati pergantian bulan saldo berjalan di ekspor mengikuti hitungan transaksi, bukan nilai manual itu.
- Task 9: APK debug sudah dicoba dibangun (`flutter build apk --debug`) dan berhasil. Menu bagikan di ponsel sungguhan belum dicoba.
- Task 10: backup adalah salinan utuh file database, dibuat dengan `VACUUM INTO` supaya konsisten walau database sedang dipakai. File dikirim lewat menu bagikan dan diberi nama `buku_kas_backup_2026-10-17.sqlite`.
- Task 10: tanggal backup terakhir disimpan di file `last_backup.txt` di samping database, BUKAN di dalam database, supaya tidak ikut berubah saat restore. Waktu dicatat setelah menu bagikan berhasil dibuka. Aplikasi tidak bisa memastikan file benar-benar disimpan atau terkirim.
- Task 10: pengingat muncul kalau belum pernah backup atau backup terakhir lebih dari 7 hari lalu (`BackupStatusCard.reminderAfterDays`).
- Task 10: restore memeriksa salinan file lebih dulu: (1) tulisan awal "SQLite format 3", (2) nomor versi di kepala file harus 1 sampai versi aplikasi, (3) pemeriksaan keutuhan SQLite harus "ok" dan keempat tabel harus ada. Kalau ada yang gagal, data lama tidak disentuh. File yang lolos menggantikan database lewat rename, setelah database lama ditutup.
- Task 10: sebelum memilih file, owner selalu diminta konfirmasi bahwa semua catatan akan DIGANTI.
- Task 10: setelah restore berhasil, `databaseProvider` di-invalidate. Layar yang sedang tidak terlihat dijeda oleh Riverpod 3 dan baru memuat database baru saat dibuka lagi.
- Task 10: lokasi database sekarang ditentukan eksplisit lewat `databaseFilePath()`. Nilainya sama dengan lokasi bawaan drift_flutter, jadi data yang sudah ada tetap terbaca.
- Task 10: uji restore dengan file asli dilakukan di `backup_service_test.dart` (file di folder sementara). Test layar memakai layanan tiruan karena operasi file asli tidak berjalan di `testWidgets`. Backup dan restore di ponsel sungguhan belum dicoba.
- Task 11: petunjuk layar pertama berisi lima langkah singkat (produk, saldo awal, catat, laporan, backup). Statusnya disimpan di file `intro_seen.txt` di samping database. Kalau status tidak terbaca, petunjuk dilewati dan layar utama langsung dibuka.
- Task 11: test alur utama ditulis sebagai widget test biasa (`test/integration/main_flow_test.dart`), bukan paket `integration_test`, karena paket itu butuh ponsel atau emulator dan tidak ada di daftar paket yang diizinkan. Database di memori dan pengirim file serta backup tiruan dipakai, jadi cukup `flutter test`.
- Task 11: audit huruf besar: semua layar diuji pada lebar 360 dp dengan huruf 2 kali. Baris "label di kiri, nominal di kanan" memakai `LabeledAmount` (turun baris, tidak terpotong). Baris dengan Row biasa yang bisa meluap diganti `Wrap` atau `Flexible`.
- Task 11: pesan sementara (snackbar) dihapus saat pindah tab, karena sebelumnya bisa menutupi tombol di layar baru.
- Ikon aplikasi: logo Adzra Frozen dipakai utuh. Sumbernya `assets/icon/app_icon.png` (dikonversi dari JPEG 640x640 asli yang juga masih ada di folder itu). Semua ukuran dibuat oleh `tools/generate_app_icons.py` (butuh Python 3 dan Pillow, bukan bagian dari paket aplikasi). Ikon biasa berbentuk lingkaran penuh. Ikon adaptif (Android 8 ke atas) memakai logo bulat yang diperkecil ke area aman 66/108 di atas latar `#241A18`, supaya tulisan "ADZRA FROZEN" tidak terpotong oleh bentuk ikon di ponsel. Untuk mengganti logo: timpa `app_icon.png`, lalu jalankan `python3 tools/generate_app_icons.py`.
- Tanda tangan rilis: kunci PKCS12 (RSA 2048, berlaku 10.000 hari, alias `adzra-frozen`) dibuat di `~/keystores/adzra-frozen-release.jks`. Passwordnya acak dan hanya ada di `android/key.properties`. Keduanya di luar GitHub. `build.gradle.kts` memakai kunci rilis kalau `key.properties` ada, kalau tidak jatuh ke kunci debug. Tanda tangan APK sudah diperiksa dengan `apksigner` dan sidik jarinya (SHA-256) cocok dengan kunci. APK yang sebelumnya dibuat dengan kunci debug TIDAK bisa ditimpa oleh APK ini: ponsel yang sudah memasangnya harus dihapus dulu (backup dulu).
- Task 11: nama aplikasi di ponsel diubah menjadi "Buku Kas Frozen Food" (`android:label`).
- Task 2: kebenaran "data tetap ada setelah restart" mengandalkan SQLite di ponsel lewat `AppDatabase.persistent()`. Ini baru bisa dilihat langsung di layar mulai Task 3.

## Status Akhir dan Batasan yang Diketahui

Semua task selesai. `flutter analyze` bersih dan `flutter test` lulus.

Yang BELUM diuji di ponsel sungguhan (hanya diuji lewat test otomatis dan build):

- Menu bagikan Android untuk PDF, Excel, dan backup (di test dipakai pengirim tiruan).
- Pemilih file untuk restore (di test dipakai pemilih tiruan).
- Membuka file PDF dan Excel hasil ekspor di aplikasi pembacanya.
- Tampilan di berbagai ukuran layar nyata (test memakai lebar 360 dp).

Batasan desain (sengaja, sesuai kebutuhan):

- Satu pengguna dan satu ponsel. Tidak ada login dan tidak ada sinkronisasi antar ponsel.
- Backup manual. Aplikasi hanya mengingatkan kalau sudah lebih dari 7 hari.
- Satu pembelian stok hanya untuk satu produk.
- Tidak ada harga modal, metode pembayaran, piutang, dan peringatan stok.
- APK ditandatangani dengan kunci rilis sendiri (lihat README). Belum disiapkan untuk Google Play Store: nama paket masih `com.frozenfood.frozen_food_app` dan belum ada kebijakan privasi.

File yang masih di atas batas sekitar 200 baris (masing-masing satu tanggung jawab):
`transaction_form_screen.dart`, `sale_form_screen.dart`, `backup_service.dart`,
`cash_entry_repository.dart`, `product_form_screen.dart`.

## Pembaruan Setelah Rilis Pertama

### Versi 1.1.0 (build 2): jenis pesanan pada penjualan

Permintaan owner: saat mencatat penjualan, pilih apakah pesanan **datang ke toko** atau **diantar (delivery)**.

- Form penjualan punya pilihan "Jenis pesanan" (dua tombol besar). Isian awalnya "Datang ke toko". Pilihan ini wajib ada, jadi setiap penjualan baru pasti punya jenis pesanan.
- Disimpan di kolom baru `order_type` pada tabel `cash_transactions` (boleh kosong). Database naik ke **schemaVersion 2** dengan migrasi `addColumn`. Penjualan, uang keluar, dan tambah modal yang sudah ada tidak berubah, dan jenis pesanan penjualan lama dibiarkan kosong.
- Penjualan lama yang dibuka untuk diubah ditampilkan dengan pilihan "Datang ke toko" (nilai awal). Jenis pesanan baru tersimpan hanya kalau owner menyimpan perubahannya.
- Buku Kas dan ekspor PDF/Excel menulis jenis pesanan di keterangan penjualan, contoh: "Penjualan (Diantar (delivery))". Kalau owner mengisi keterangan sendiri (belum ada kolomnya di form penjualan), keterangan itu yang dipakai. Penjualan lama tetap tertulis "Penjualan".
- File backup versi 1 tetap bisa dipulihkan ke aplikasi versi 2 (migrasi berjalan pada salinan file saat dipulihkan, dan sudah diuji). File backup versi 2 TIDAK bisa dipulihkan ke aplikasi versi 1, dan akan ditolak dengan pesan "dibuat oleh versi aplikasi yang lebih baru".
- Laporan belum memisahkan total berdasarkan jenis pesanan. Ini belum diminta.
- Nomor versi aplikasi naik ke `1.1.0+2`. Pada APK per arsitektur, Flutter menambah angka tersendiri di nomor build (arm64 menjadi 2002, armeabi-v7a 1002), jadi tetap lebih besar dari APK 1.0.0 yang lama.
