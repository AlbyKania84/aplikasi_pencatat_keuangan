import 'package:material_ui/material_ui.dart';

/// Membuat tema dari warna aksen.
/// [amoled] = true menghasilkan latar hitam pekat (hemat baterai di layar
/// AMOLED) dengan lapisan kartu abu sangat gelap supaya tetap terbaca.
ThemeData buatTema({
  required Color aksen,
  required Brightness kecerahan,
  bool amoled = false,
}) {
  var skema = ColorScheme.fromSeed(seedColor: aksen, brightness: kecerahan);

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
      onSurface: const Color(0xFFE8E8E8),
      onSurfaceVariant: const Color(0xFFB0B0B0),
      outlineVariant: const Color(0xFF2E2E2E),
    );
  }

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: amoled ? Colors.black : null,
  );
}
