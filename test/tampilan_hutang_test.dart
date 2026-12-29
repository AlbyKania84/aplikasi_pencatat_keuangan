import 'dart:io';

import 'package:aplikasi_pencatat_keuangan/data/database.dart';
import 'package:aplikasi_pencatat_keuangan/screens/kerangka_utama.dart';
import 'package:aplikasi_pencatat_keuangan/utils/tema.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Memakai waktu nyata karena database berjalan di isolate sendiri.
void main() {
  LiveTestWidgetsFlutterBinding();

  testWidgets('menu titik tiga di atas dan alur halaman Hutang', (t) async {
    final temp = Directory.systemTemp.createTempSync('uji_tampilan');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id_ID');
    for (final (nama, file) in const [
      (hurufUtama, 'assets/fonts/SpaceGrotesk-Bold.ttf'),
      (hurufAngka, 'assets/fonts/JetBrainsMono-Bold.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(nama)..addFont(rootBundle.load(file))).load();
    }
    await t.binding.setSurfaceSize(const Size(360, 720)); // ukuran HP kecil

    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buatTema(
          aksen: const Color(0xFF39FF14),
          kecerahan: Brightness.dark,
          amoled: true,
        ),
        home: const KerangkaUtama(),
      ),
    );

    // Beberapa frame: data database tiba di antara frame
    Future<void> tunggu() async {
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 160));
      }
    }

    await tunggu();
    await tunggu();

    // ---------- Menu titik tiga ----------
    await t.tap(find.byTooltip('Menu dan ekspor'));
    await tunggu();
    expect(find.text('Tampilan & tema'), findsOneWidget);
    expect(find.text('Tentang aplikasi'), findsOneWidget);
    // Ketuk area kosong di kiri kapsul -> menu tertutup
    await t.tapAt(const Offset(8, 400));
    await tunggu();
    expect(find.text('Tampilan & tema'), findsNothing);

    await t.tap(find.byTooltip('Menu dan ekspor'));
    await tunggu();
    await t.tap(find.text('Ekspor spreadsheet'));
    await tunggu();
    expect(find.text('Ekspor & bagikan'), findsOneWidget);
    Navigator.of(t.element(find.text('Ekspor & bagikan'))).pop();
    await tunggu();

    // ---------- Tambah catatan ----------
    await t.tap(find.text('Hutang'));
    await tunggu();
    expect(find.text('Hutang & Piutang'), findsOneWidget);
    await t.tap(find.text('Tambah'));
    await tunggu();
    await t.tap(find.text('Simpan'));
    await tunggu();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    await t.enterText(find.byType(TextField).at(0), 'Budi');
    await tunggu();
    expect(find.text('Nama wajib diisi'), findsNothing);
    await t.enterText(find.byType(TextField).at(1), '1500000');
    await tunggu();
    await t.tap(find.text('Simpan'));
    await tunggu();
    expect(find.text('Budi'), findsOneWidget);
    await database.simpanHutang(
      HutangCompanion.insert(
        jenis: 'piutang',
        nama: 'Ani',
        jumlah: 250000,
        tanggal: DateTime(2026, 11, 1),
      ),
    );

    // ---------- Cicil lalu lunasi ----------
    await t.tap(find.text('Budi'));
    await tunggu();
    await t.tap(find.text('Catat pembayaran'));
    await tunggu();
    await t.enterText(find.byType(TextField), '500000');
    await t.tap(find.text('Simpan'));
    await tunggu();
    expect(find.text('Rp1.000.000'), findsOneWidget);
    await t.pageBack();
    await tunggu();
    await t.tap(find.text('Budi'));
    await tunggu();
    await t.tap(find.text('Catat pembayaran')); // nominal awal = sisa
    await tunggu();
    await t.tap(find.text('Simpan'));
    await tunggu();
    expect(find.text('Lunas'), findsOneWidget);
    expect(find.text('Catat pembayaran'), findsNothing);

    await t.pumpWidget(const SizedBox());
    await database.close();
    temp.deleteSync(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 1)));
}
