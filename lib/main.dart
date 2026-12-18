import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/kerangka_utama.dart';
import 'screens/selamat_datang.dart';
import 'utils/pengaturan.dart';
import 'utils/profil.dart';
import 'utils/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Layar penuh sampai ke tepi: bar status dan bar navigasi sistem dibuat
  // transparan, jadi warnanya selalu mengikuti latar aplikasi (terang/gelap).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await initializeDateFormatting('id_ID');
  await pengaturan.muat(); // baca tema yang tersimpan sebelum aplikasi tampil
  final sudahLihat = await muatProfil(); // sudah pernah lihat sambutan?
  runApp(AplikasiKas(sudahLihatSambutan: sudahLihat));
}

class AplikasiKas extends StatelessWidget {
  const AplikasiKas({super.key, required this.sudahLihatSambutan});

  final bool sudahLihatSambutan;

  @override
  Widget build(BuildContext context) {
    // Setiap perubahan di layar Tampilan langsung menyegarkan seluruh aplikasi
    return ListenableBuilder(
      listenable: pengaturan,
      builder: (context, _) {
        final aksen = Color(pengaturan.aksen);
        final amoled = pengaturan.mode == ModeTema.amoled;

        final ThemeMode modeTema;
        switch (pengaturan.mode) {
          case ModeTema.sistem:
            modeTema = ThemeMode.system;
          case ModeTema.terang:
            modeTema = ThemeMode.light;
          case ModeTema.gelap:
          case ModeTema.amoled:
            modeTema = ThemeMode.dark;
        }

        return MaterialApp(
          title: 'Catatan Keuangan',
          debugShowCheckedModeBanner: false,
          theme: buatTema(aksen: aksen, kecerahan: Brightness.light),
          darkTheme: buatTema(
            aksen: aksen,
            kecerahan: Brightness.dark,
            amoled: amoled,
          ),
          themeMode: modeTema,
          // Warna & ikon bar sistem (atas dan bawah) mengikuti tema aktif
          builder: (context, child) {
            final gelap = Theme.of(context).brightness == Brightness.dark;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: gayaBarSistem(gelap),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: GerbangSambutan(
            sudahLihat: sudahLihatSambutan,
            utama: const KerangkaUtama(),
          ),
        );
      },
    );
  }
}
