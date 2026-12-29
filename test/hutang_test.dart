import 'dart:io';

import 'package:aplikasi_pencatat_keuangan/data/database.dart';
import 'package:aplikasi_pencatat_keuangan/utils/export_excel.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

HutangCompanion catatan(
  String jenis,
  String nama,
  int jumlah,
  DateTime tgl, {
  DateTime? tempo,
}) => HutangCompanion.insert(
  jenis: jenis,
  nama: nama,
  jumlah: jumlah,
  tanggal: tgl,
  jatuhTempo: Value(tempo),
);

/// Isi semua sel sheet sebagai teks, per baris.
List<List<String>> bacaSheet(String path) {
  final x = Excel.decodeBytes(File(path).readAsBytesSync());
  return [
    for (final r in x['Transaksi'].rows)
      [for (final c in r) c?.value?.toString() ?? ''],
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late Directory temp;

  setUp(() async {
    await initializeDateFormatting('id_ID');
    temp = Directory.systemTemp.createTempSync('uji_hutang');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temp.path,
        );
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
    temp.deleteSync(recursive: true);
  });

  test('cicilan mengurangi sisa, tidak boleh melebihi sisa', () async {
    await db.simpanHutang(
      catatan('hutang', 'Budi', 1000, DateTime(2026, 12, 1)),
    );
    var c = (await db.pantauHutang().first).single;
    final id = c.hutang.id;
    expect(await db.bayarkanHutang(id, 400, DateTime(2026, 12, 2)), isNull);
    expect(await db.bayarkanHutang(id, 601, DateTime(2026, 12, 3)), isNotNull);
    expect(await db.bayarkanHutang(id, 0, DateTime(2026, 12, 3)), isNotNull);
    c = (await db.pantauHutang().first).single;
    expect((c.terbayar, c.sisa, c.lunas), (400, 600, false));

    // nominal tidak boleh turun di bawah yang sudah dibayar
    expect(
      await db.simpanHutang(const HutangCompanion(jumlah: Value(399)), id: id),
      isNotNull,
    );
    expect(await db.bayarkanHutang(id, 600, DateTime(2026, 12, 4)), isNull);
    c = (await db.pantauHutang().first).single;
    expect(c.lunas, isTrue);

    await db.hapusHutang(id);
    expect(await db.pantauHutang().first, isEmpty);
    expect(await db.select(db.bayarHutang).get(), isEmpty);
  });

  test('lewat jatuh tempo: hari-H belum, besoknya sudah', () async {
    await db.simpanHutang(
      catatan(
        'piutang',
        'Ani',
        500,
        DateTime(2026, 12, 1),
        tempo: DateTime(2026, 12, 10),
      ),
    );
    final c = (await db.pantauHutang().first).single;
    expect(c.lewatTempo(DateTime(2026, 12, 10, 23)), isFalse);
    expect(c.lewatTempo(DateTime(2026, 12, 11)), isTrue);
  });

  test('migrasi v6 ke v7: data lama tetap ada', () async {
    final file = File('${temp.path}/lama.db');
    final lama = AppDatabase(NativeDatabase(file));
    final dompet = (await lama.ambilDompet()).single;
    await lama.simpanTransaksi(
      TransaksiCompanion.insert(
        tanggal: DateTime(2026, 11, 5),
        namaBarang: 'Beras',
        jumlah: 75000,
        tipe: 'keluar',
        dompetId: dompet.id,
      ),
    );
    // kembalikan file ke bentuk v6
    await lama.customStatement('DROP TABLE bayar_hutang');
    await lama.customStatement('DROP TABLE hutang');
    await lama.customStatement('PRAGMA user_version = 6');
    await lama.close();

    final baru = AppDatabase(NativeDatabase(file));
    expect(
      (await baru.pantauTransaksi().first).single.transaksi.namaBarang,
      'Beras',
    );
    await baru.simpanHutang(
      catatan('hutang', 'Budi', 1000, DateTime(2026, 12, 1)),
    );
    expect((await baru.pantauHutang().first).length, 1);
    await baru.close();
  });

  group('ekspor', () {
    Future<String?> ekspor(
      IsiExport isi, {
      DateTime? dari,
      DateTime? sampai,
    }) async => buatFileExcel(
      daftarDompet: await db.ambilDompet(),
      semua: await db.pantauTransaksi().first,
      hutang: await db.pantauHutang().first,
      isi: isi,
      dari: dari,
      sampai: sampai,
    );

    Future<void> isiHutang() async {
      await db.simpanHutang(
        catatan('piutang', 'Ani', 500, DateTime(2026, 12, 3)),
      );
      await db.simpanHutang(
        catatan('hutang', 'Budi', 1000, DateTime(2026, 12, 1)),
      );
      await db.simpanHutang(
        catatan('hutang', 'Citra', 200, DateTime(2026, 11, 1)),
      );
      final budi = (await db.pantauHutang().first).firstWhere(
        (c) => c.hutang.nama == 'Budi',
      );
      await db.bayarkanHutang(budi.hutang.id, 400, DateTime(2026, 12, 2));
    }

    Future<void> isiTransaksi() async => db.simpanTransaksi(
      TransaksiCompanion.insert(
        tanggal: DateTime(2026, 12, 5),
        namaBarang: 'Beras',
        jumlah: 75000,
        tipe: 'keluar',
        kategoriId: Value((await db.ambilKategori()).first.id),
        dompetId: (await db.ambilDompet()).single.id,
      ),
    );

    test('hutang ada di bawah rincian per kategori, dengan total', () async {
      await isiTransaksi();
      await isiHutang();
      final b = bacaSheet((await ekspor(IsiExport.semua))!);
      final kol0 = [for (final r in b) r[0]];
      final kat = kol0.indexOf('RINCIAN PER KATEGORI');
      final htg = kol0.indexOf('CATATAN HUTANG PIUTANG');
      expect(kat, greaterThan(0));
      expect(htg, greaterThan(kat));

      final budi = b.indexWhere((r) => r[1] == 'Budi');
      expect(b[budi].sublist(2, 6), ['Hutang saya', '1000', '400', '600']);
      expect(b[budi - 1][1], 'Citra'); // urut dari yang paling lama
      expect(b[budi + 1][1], 'TOTAL HUTANG SAYA');
      // baris Excel = indeks + 1
      expect(b[budi + 1][5], contains('SUM(F$budi:F${budi + 1})'));
      expect(b[budi + 2][1], 'Ani');
      expect(b[budi + 3][1], 'TOTAL PIUTANG SAYA');
    });

    test('mengikuti periode dan pilihan isi', () async {
      await isiTransaksi();
      await isiHutang();
      final des = bacaSheet(
        (await ekspor(
          IsiExport.perKategoriSaja,
          dari: DateTime(2026, 12, 1),
          sampai: DateTime(2026, 12, 31),
        ))!,
      );
      expect(des.any((r) => r[1] == 'Budi'), isTrue);
      expect(des.any((r) => r[1] == 'Citra'), isFalse);

      final rincian = bacaSheet((await ekspor(IsiExport.rincianSaja))!);
      expect(rincian.any((r) => r[0] == 'CATATAN HUTANG PIUTANG'), isFalse);
    });

    test('tanpa transaksi: hutang tetap bisa diekspor', () async {
      expect(await ekspor(IsiExport.semua), isNull);
      await isiHutang();
      expect(await ekspor(IsiExport.rincianSaja), isNull);
      final b = bacaSheet((await ekspor(IsiExport.semua))!);
      expect(b.any((r) => r[1] == 'Budi'), isTrue);
      expect(b.any((r) => r[1] == 'TOTAL'), isFalse);
    });
  });
}
