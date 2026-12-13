import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/kerangka_utama.dart';
import 'utils/pengaturan.dart';
import 'utils/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await pengaturan.muat(); // baca tema yang tersimpan sebelum aplikasi tampil
  runApp(const AplikasiKas());
}

class AplikasiKas extends StatelessWidget {
  const AplikasiKas({super.key});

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
          home: const KerangkaUtama(),
        );
      },
    );
  }
}
