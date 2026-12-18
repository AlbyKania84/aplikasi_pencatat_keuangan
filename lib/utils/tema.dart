import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/animasi.dart';

/// Huruf utama aplikasi (gaya Opsi B). File font ada di assets/fonts/.
const String hurufUtama = 'SpaceGrotesk';

/// Huruf untuk angka rupiah: lebar tiap angka sama, jadi saldo rapi sejajar.
const String hurufAngka = 'JetBrainsMono';

/// Gaya bar status (atas) dan bar navigasi sistem Android (bawah).
/// Latarnya transparan supaya menyatu dengan aplikasi; ikonnya gelap di
/// mode terang dan terang di mode gelap.
SystemUiOverlayStyle gayaBarSistem(bool gelap) => SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: gelap ? Brightness.light : Brightness.dark,
      statusBarBrightness: gelap ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          gelap ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );

/// Warna "keluar / pengeluaran" yang serasi dengan tema saat ini.
Color warnaKeluarDari(BuildContext context) {
  final gelap = Theme.of(context).brightness == Brightness.dark;
  return gelap ? const Color(0xFFFF8A7A) : Theme.of(context).colorScheme.error;
}

/// Warna "hampir habis" (mis. anggaran >= 80%).
Color warnaWaspadaDari(BuildContext context) {
  final gelap = Theme.of(context).brightness == Brightness.dark;
  return gelap ? const Color(0xFFFFB547) : const Color(0xFFB45309);
}

/// Latar kartu gaya Opsi B (hitam sedikit terangkat di mode gelap).
Color latarKartuDari(BuildContext context) {
  final gelap = Theme.of(context).brightness == Brightness.dark;
  return gelap
      ? const Color(0xFF111111)
      : Theme.of(context).colorScheme.surfaceContainerLow;
}

/// Membuat tema dari warna aksen.
/// [amoled] = true menghasilkan latar hitam pekat (hemat baterai di layar
/// AMOLED) dengan lapisan kartu abu sangat gelap supaya tetap terbaca.
/// Di mode AMOLED warna aksen dipakai apa adanya (neon), bukan versi pucatnya.
///
/// Gaya semua komponen (judul halaman, kolom isian, tombol, chip, dialog,
/// lembar bawah, snackbar, kartu) diatur di sini, jadi seluruh halaman
/// otomatis serasi dengan gaya Opsi B.
ThemeData buatTema({
  required Color aksen,
  required Brightness kecerahan,
  bool amoled = false,
}) {
  var skema = ColorScheme.fromSeed(seedColor: aksen, brightness: kecerahan);
  final gelap = kecerahan == Brightness.dark;

  if (amoled) {
    skema = skema.copyWith(
      surface: Colors.black,
      surfaceDim: Colors.black,
      surfaceBright: const Color(0xFF222222),
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: const Color(0xFF101010),
      surfaceContainer: const Color(0xFF151515),
      surfaceContainerHigh: const Color(0xFF1C1C1C),
      surfaceContainerHighest: const Color(0xFF262626),
      onSurface: const Color(0xFFF5F5F5),
      onSurfaceVariant: const Color(0xFFA3A3A3),
      outline: const Color(0xFF525252),
      outlineVariant: const Color(0xFF262626),
    );

    // Aksen terang (mis. hijau neon) langsung jadi warna utama.
    // Aksen yang terlalu gelap tetap memakai versi dari fromSeed supaya
    // terbaca di atas hitam.
    if (aksen.computeLuminance() > 0.15) {
      final diAtasAksen =
          aksen.computeLuminance() > 0.4 ? Colors.black : Colors.white;
      skema = skema.copyWith(
        primary: aksen,
        onPrimary: diAtasAksen,
        primaryContainer: Color.lerp(Colors.black, aksen, 0.22),
        onPrimaryContainer: Color.lerp(aksen, Colors.white, 0.25),
      );
    }
  }

  final latarKartu = gelap ? const Color(0xFF111111) : skema.surfaceContainerLow;
  final latarLembar = gelap ? const Color(0xFF0D0D0D) : skema.surfaceContainerLow;
  final garis = BorderSide(color: skema.outlineVariant);
  RoundedRectangleBorder bulat(double r, {BorderSide side = BorderSide.none}) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r), side: side);

  const transisi = TransisiHalus();

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    fontFamily: hurufUtama,
    scaffoldBackgroundColor: amoled ? Colors.black : skema.surface,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: transisi,
        TargetPlatform.iOS: transisi,
        TargetPlatform.windows: transisi,
        TargetPlatform.linux: transisi,
        TargetPlatform.macOS: transisi,
      },
    ),

    // ---------- Judul halaman ----------
    appBarTheme: AppBarThemeData(
      backgroundColor: skema.surface,
      foregroundColor: skema.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: gayaBarSistem(gelap),
      titleTextStyle: TextStyle(
        fontFamily: hurufUtama,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: skema.onSurface,
      ),
    ),

    // ---------- Kartu ----------
    cardTheme: CardThemeData(
      elevation: 0,
      color: latarKartu,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: bulat(20, side: garis),
    ),

    // ---------- Kolom isian ----------
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: latarKartu,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: garis,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: garis,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: skema.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: skema.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: skema.error, width: 1.6),
      ),
      labelStyle: TextStyle(color: skema.onSurfaceVariant),
      floatingLabelStyle: TextStyle(color: skema.primary),
      hintStyle: TextStyle(color: skema.onSurfaceVariant.withValues(alpha: 0.7)),
    ),

    // ---------- Tombol ----------
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: bulat(16),
        textStyle: const TextStyle(
          fontFamily: hurufUtama,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: bulat(16),
        side: BorderSide(color: skema.outline),
        textStyle: const TextStyle(
          fontFamily: hurufUtama,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: bulat(14),
        textStyle: const TextStyle(
          fontFamily: hurufUtama,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: skema.primary,
      foregroundColor: skema.onPrimary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: bulat(18),
    ),

    // ---------- Pilihan (segmen & chip) ----------
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? skema.primary : latarKartu,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? skema.onPrimary
              : skema.onSurfaceVariant,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? skema.onPrimary
              : skema.onSurfaceVariant,
        ),
        side: WidgetStatePropertyAll(garis),
        shape: WidgetStatePropertyAll(bulat(14)),
        minimumSize: const WidgetStatePropertyAll(Size(48, 46)),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontFamily: hurufUtama, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? skema.primary : latarKartu,
      ),
      side: garis,
      shape: bulat(20, side: garis),
      showCheckmark: false,
      labelStyle: TextStyle(
        fontFamily: hurufUtama,
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? skema.onPrimary
              : skema.onSurface,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    ),

    // ---------- Dialog, lembar bawah, menu, snackbar ----------
    dialogTheme: DialogThemeData(
      backgroundColor: latarKartu,
      surfaceTintColor: Colors.transparent,
      shape: bulat(28, side: garis),
      titleTextStyle: TextStyle(
        fontFamily: hurufUtama,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: skema.onSurface,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: latarLembar,
      modalBackgroundColor: latarLembar,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: skema.outline,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        side: garis,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: latarKartu,
      surfaceTintColor: Colors.transparent,
      shape: bulat(16, side: garis),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: gelap ? const Color(0xFF1C1C1C) : skema.inverseSurface,
      contentTextStyle: TextStyle(
        fontFamily: hurufUtama,
        color: gelap ? skema.onSurface : skema.onInverseSurface,
      ),
      actionTextColor: skema.primary,
      shape: bulat(16, side: gelap ? garis : BorderSide.none),
    ),

    // ---------- Daftar, garis, progres ----------
    listTileTheme: ListTileThemeData(
      iconColor: skema.onSurfaceVariant,
      shape: bulat(16),
    ),
    dividerTheme: DividerThemeData(color: skema.outlineVariant, thickness: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: skema.primary,
      linearTrackColor: skema.surfaceContainerHighest,
    ),
  );
}
