import 'package:flutter/material.dart';

/// Warna yang dipakai di seluruh aplikasi.
class AppColors {
  const AppColors._();

  /// Warna utama aplikasi (biru es).
  static const Color primary = Color(0xFF0D47A1);

  /// Warna untuk uang masuk.
  static const Color income = Color(0xFF1B5E20);

  /// Warna untuk uang keluar.
  static const Color expense = Color(0xFFB71C1C);

  /// Warna latar layar.
  static const Color background = Color(0xFFFFFFFF);

  /// Warna teks utama (hitam pekat supaya mudah dibaca).
  static const Color text = Color(0xFF111111);

  /// Warna teks untuk item yang tidak aktif (abu-abu tua, masih terbaca).
  static const Color disabled = Color(0xFF616161);
}

/// Ukuran yang dipakai di seluruh aplikasi.
class AppSizes {
  const AppSizes._();

  /// Ukuran huruf teks biasa (minimal 18).
  static const double bodyFont = 18;

  /// Ukuran huruf judul layar.
  static const double titleFont = 24;

  /// Tinggi minimal tombol (minimal 56) supaya mudah ditekan.
  static const double buttonHeight = 56;

  /// Jarak standar antar elemen.
  static const double spacing = 16;

  /// Ukuran huruf angka saldo besar di Beranda.
  static const double balanceFont = 32;

  /// Ukuran ikon pada tombol ikon (cukup besar untuk ditekan).
  static const double iconButton = 40;
}

/// Tema aplikasi: huruf besar, kontras tinggi, tombol besar.
class AppTheme {
  const AppTheme._();

  /// Tema terang yang dipakai oleh `MaterialApp`.
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(
          fontSize: AppSizes.bodyFont,
          color: AppColors.text,
        ),
        bodyMedium: TextStyle(
          fontSize: AppSizes.bodyFont,
          color: AppColors.text,
        ),
        titleLarge: TextStyle(
          fontSize: AppSizes.titleFont,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontSize: AppSizes.titleFont,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStateProperty.all(const IconThemeData(size: 32)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
          textStyle: const TextStyle(
            fontSize: AppSizes.bodyFont,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
