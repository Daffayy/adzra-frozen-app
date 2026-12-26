# Buku Kas Frozen Food

[![CI](https://github.com/Daffayy/adzra-frozen-app/actions/workflows/ci.yml/badge.svg)](https://github.com/Daffayy/adzra-frozen-app/actions/workflows/ci.yml)

Aplikasi Android untuk mencatat kas harian toko frozen food. Menggantikan buku kas tulis: mencatat penjualan, uang keluar, tambah modal, dan stok barang, lalu menampilkan saldo, laporan, dan grafik.

- Satu pengguna, tanpa login, tanpa internet, tanpa server.
- Semua data tersimpan di ponsel (database SQLite).
- Tampilan dibuat besar dan sederhana untuk pengguna usia 50 tahun, dan tetap rapi saat huruf diperbesar di pengaturan ponsel.

Rencana lengkap, aturan kode, keputusan desain, dan status pengerjaan ada di [docs/PLAN.md](docs/PLAN.md). Baca file itu dulu sebelum mengubah kode.

## Fitur

| Tab / layar | Isi |
| --- | --- |
| Beranda | Saldo saat ini, uang masuk dan keluar hari ini, tombol ke Buku Kas |
| Buku Kas | Isi kas satu bulan seperti buku tulis, saldo awal, ubah dan hapus catatan |
| Catat | Penjualan per produk, uang keluar (bisa sekaligus beli stok dari supplier), tambah modal |
| Laporan | Harian, mingguan, bulanan dengan grafik batang, kirim sebagai PDF atau Excel |
| Lainnya | Daftar produk dan stok, backup dan pulihkan data |

## Cara menjalankan

Syarat: Flutter sudah terpasang, dan ponsel Android (atau emulator) tersambung.

```bash
flutter pub get      # mengunduh paket
flutter run          # menjalankan aplikasi di ponsel
```

## Cek kualitas kode

```bash
flutter analyze      # harus "No issues found!"
flutter test         # semua test harus lulus
```

Dua perintah itu juga dijalankan otomatis oleh GitHub Actions (`.github/workflows/ci.yml`) setiap ada push ke `main` dan pull request.

Test alur utama dari awal sampai akhir ada di `test/integration/main_flow_test.dart`.
Test itu berjalan tanpa ponsel (database di memori), jadi cukup dengan `flutter test`.

## Membuat file APK

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Salin file itu ke ponsel lalu pasang.

### Tanda tangan APK (penting)

APK rilis ditandatangani dengan **kunci rilis milik Adzra Frozen**. Android hanya mau memasang pembaruan di atas aplikasi lama kalau kuncinya sama. Kalau kunci hilang, APK baru tidak bisa menimpa yang lama, owner harus menghapus aplikasi dulu, dan data ikut hilang (kecuali sudah di-backup).

Dua file ini TIDAK ada di GitHub dan WAJIB disimpan di tempat aman (misalnya flash disk dan penyimpanan cloud pribadi):

| File | Isi |
| --- | --- |
| `~/keystores/adzra-frozen-release.jks` | Kunci tanda tangan |
| `android/key.properties` | Password kunci dan lokasi file di atas |

Cara kerjanya: `android/app/build.gradle.kts` membaca `android/key.properties`. Kalau file itu ada, APK rilis memakai kunci rilis. Kalau tidak ada (misalnya di komputer lain atau di GitHub Actions), build tetap berjalan memakai kunci debug, tetapi APK-nya tidak boleh dibagikan ke owner.

Untuk memakai kunci di komputer baru: salin kedua file di atas, lalu ubah `storeFile=` di `android/key.properties` ke lokasi file `.jks` yang baru.

## Kalau mengubah tabel database

Setiap kali `lib/data/database/tables.dart` diubah:

1. Naikkan `schemaVersion` di `lib/data/database/app_database.dart` dan tulis migrasinya.
2. Buat ulang file hasil generate: `dart run build_runner build`.

## Peta kode (untuk yang baru belajar)

Alur data selalu satu arah: **layar -> provider (Riverpod) -> repository/service -> database**.
Layar tidak boleh memanggil database langsung.

```
lib/
  core/        Hal yang dipakai bersama: tema, teks layar, format uang dan tanggal, widget umum
  data/        Semua yang berhubungan dengan data: database, repository, perhitungan, ekspor, backup
  features/    Satu folder per fitur: screens (layar), widgets (potongan layar), providers (state)
test/          Test otomatis, susunannya mengikuti folder lib/
docs/PLAN.md   Rencana, aturan kode, dan catatan keputusan
```

Beberapa aturan penting (lengkapnya di `docs/PLAN.md`):

- Uang selalu `int` (rupiah), tidak pernah `double`. Format tampilan hanya lewat `formatRupiah`.
- Semua teks yang tampil di layar ada di `lib/core/app_strings.dart`.
- Warna dan ukuran hanya dari `lib/core/app_theme.dart`.
- Saldo selalu dihitung ulang oleh `BalanceCalculator`, tidak pernah disimpan.
- Stok hanya diubah lewat `StockAdjuster`, dan tidak boleh minus.
