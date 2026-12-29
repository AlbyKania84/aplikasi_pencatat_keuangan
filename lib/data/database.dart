import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

// ---------------------------------------------------------------
// TABEL
// ---------------------------------------------------------------

@DataClassName('KategoriItem')
class Kategori extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  // nomor urut ikon, lihat daftar di lib/data/ikon_data.dart
  IntColumn get ikon => integer().withDefault(const Constant(5))();
}

// "Dompet" = kartu e-wallet / rekening / kas tunai
@DataClassName('DompetItem')
class Dompet extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  // 'tunai', 'bank', atau 'ewallet'
  TextColumn get jenis => text().withDefault(const Constant('tunai'))();
  TextColumn get keterangan => text().withDefault(const Constant(''))();
  // warna disimpan sebagai angka ARGB, contoh 0xFF00897B
  IntColumn get warna => integer()();
  IntColumn get ikon => integer().withDefault(const Constant(0))();
  IntColumn get saldoAwal => integer().withDefault(const Constant(0))();
}

// Foto kustom untuk kartu dompet (hasil potongan, format PNG).
// Sengaja dipisah dari tabel Dompet supaya gambar yang besar tidak ikut
// terbawa setiap kali daftar transaksi dimuat.
@DataClassName('FotoDompetItem')
class FotoDompet extends Table {
  IntColumn get dompetId => integer()();
  BlobColumn get gambar => blob()();

  @override
  Set<Column> get primaryKey => {dompetId};
}

@DataClassName('TransaksiItem')
class Transaksi extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get tanggal => dateTime()();
  // BARU: nama barang / keperluan, ini yang tampil paling depan
  TextColumn get namaBarang => text()();
  // BARU: rincian jumlah dan harga satuan.
  // v6: qty berupa desimal supaya bisa 0,5 kg, 0,25 liter, dst.
  RealColumn get qty => real().withDefault(const Constant(1.0))();
  IntColumn get hargaSatuan => integer().withDefault(const Constant(0))();
  // BARU (v2): satuan barang, contoh 'pcs', 'kg', 'liter', 'dus'
  TextColumn get satuan => text().withDefault(const Constant('pcs'))();
  // total = qty x hargaSatuan, dibulatkan ke rupiah (dihitung otomatis)
  IntColumn get jumlah => integer()();
  // 'keluar', 'masuk', atau 'transfer' (pindah saldo antar kartu)
  TextColumn get tipe => text()();
  // Kosong (null) untuk tipe 'transfer', karena transfer bukan pengeluaran
  // dan bukan pemasukan sehingga tidak masuk kategori apa pun.
  IntColumn get kategoriId => integer().nullable().references(Kategori, #id)();
  // Dompet pemilik transaksi. Untuk 'transfer' ini adalah KARTU ASAL.
  IntColumn get dompetId => integer().references(Dompet, #id)();
  // BARU (v5): KARTU TUJUAN, hanya diisi untuk tipe 'transfer'
  IntColumn get dompetTujuanId =>
      integer().nullable().references(Dompet, #id)();
  // BARU (v5): biaya admin transfer (dipotong dari kartu asal). Ini dihitung
  // sebagai pengeluaran sungguhan, berbeda dengan nominal transfernya.
  IntColumn get biayaAdmin => integer().withDefault(const Constant(0))();
  TextColumn get keterangan => text().withDefault(const Constant(''))();
  TextColumn get penerima => text().withDefault(const Constant(''))();
  TextColumn get noBukti => text().withDefault(const Constant(''))();
}

// Anggaran bulanan (v6). Satu baris = satu batas pada satu bulan.
//  - kategoriId kosong (null) -> anggaran TOTAL bulan itu
//  - kategoriId terisi        -> batas untuk satu kategori
@DataClassName('AnggaranItem')
class Anggaran extends Table {
  IntColumn get id => integer().autoIncrement()();
  // bulan dalam format 'yyyy-MM', contoh '2026-12'
  TextColumn get bulan => text()();
  IntColumn get kategoriId => integer().nullable().references(Kategori, #id)();
  IntColumn get batas => integer()();
}

// Hutang piutang (v7). Sengaja terpisah dari Transaksi: TIDAK mengubah saldo
// dompet. Jumlah terbayar dan sisa dihitung dari tabel BayarHutang.
@DataClassName('HutangItem')
class Hutang extends Table {
  IntColumn get id => integer().autoIncrement()();
  // 'hutang'  = saya meminjam ke orang lain
  // 'piutang' = orang lain meminjam ke saya
  TextColumn get jenis => text()();
  // nama orang / pihak lawan
  TextColumn get nama => text()();
  IntColumn get jumlah => integer()();
  DateTimeColumn get tanggal => dateTime()();
  DateTimeColumn get jatuhTempo => dateTime().nullable()();
  TextColumn get keterangan => text().withDefault(const Constant(''))();
}

// Satu baris = satu pembayaran / cicilan (v7)
@DataClassName('BayarHutangItem')
class BayarHutang extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get hutangId => integer().references(Hutang, #id)();
  DateTimeColumn get tanggal => dateTime()();
  IntColumn get jumlah => integer()();
}

// Kategori bawaan: (nama, nomor ikon di ikon_data.dart)
const List<(String, int)> _kategoriBawaan = [
  ('ATK', 0),
  ('Konsumsi', 1),
  ('Transport', 2),
  ('Listrik & Air', 3),
  ('Perawatan', 4),
  ('Lain-lain', 5),
  ('Jasa', 12),
  ('Gaji & Upah', 13),
  ('Sewa', 14),
  ('Peralatan', 16),
  ('Bahan & Material', 19),
  ('Bahan Bakar', 7),
  ('Internet & Pulsa', 8),
  ('Cetak & Fotokopi', 9),
  ('Kebersihan', 10),
  ('Kesehatan', 11),
  ('Pengiriman', 18),
  ('Promosi', 17),
  ('Pajak & Administrasi', 15),
  ('Penjualan', 6),
];

// ---------------------------------------------------------------
// DATA GABUNGAN (transaksi + kategori + dompet) UNTUK DAFTAR
// ---------------------------------------------------------------

class BarisTransaksi {
  final TransaksiItem transaksi;
  // null untuk transaksi bertipe 'transfer'
  final KategoriItem? kategori;
  // Kartu pemilik transaksi (untuk transfer: kartu ASAL)
  final DompetItem dompet;
  // Kartu tujuan, hanya untuk transfer
  final DompetItem? dompetTujuan;
  BarisTransaksi(
    this.transaksi,
    this.kategori,
    this.dompet, [
    this.dompetTujuan,
  ]);
}

/// Pengaruh satu transaksi terhadap saldo SATU dompet.
///  - masuk    : + jumlah di dompetId
///  - keluar   : - jumlah di dompetId
///  - transfer : kartu asal berkurang (jumlah + biaya admin),
///               kartu tujuan bertambah (jumlah)
/// Untuk dompet yang tidak terlibat hasilnya 0.
int efekKeSaldo(TransaksiItem t, int idDompet) {
  switch (t.tipe) {
    case 'masuk':
      return t.dompetId == idDompet ? t.jumlah : 0;
    case 'keluar':
      return t.dompetId == idDompet ? -t.jumlah : 0;
    case 'transfer':
      var e = 0;
      if (t.dompetId == idDompet) e -= t.jumlah + t.biayaAdmin;
      if (t.dompetTujuanId == idDompet) e += t.jumlah;
      return e;
    default:
      return 0;
  }
}

/// Saldo sebuah dompet = saldo awal + semua pengaruh transaksinya
int hitungSaldo(DompetItem d, List<BarisTransaksi> semua) {
  var saldo = d.saldoAwal;
  for (final b in semua) {
    saldo += efekKeSaldo(b.transaksi, d.id);
  }
  return saldo;
}

/// Satu catatan hutang/piutang beserta semua pembayarannya (terbaru dulu).
class CatatanHutang {
  CatatanHutang(this.hutang, this.bayar);

  final HutangItem hutang;
  final List<BayarHutangItem> bayar;

  bool get piutang => hutang.jenis == 'piutang';
  int get terbayar => bayar.fold(0, (a, b) => a + b.jumlah);
  int get sisa => hutang.jumlah - terbayar;
  bool get lunas => sisa <= 0;

  /// Belum lunas dan hari jatuh temponya sudah lewat (hari-H belum dihitung).
  bool lewatTempo(DateTime kini) {
    final t = hutang.jatuhTempo;
    if (t == null || lunas) return false;
    return DateTime(t.year, t.month, t.day)
        .isBefore(DateTime(kini.year, kini.month, kini.day));
  }
}

// ---------------------------------------------------------------
// DATABASE
// ---------------------------------------------------------------

@DriftDatabase(
  tables: [
    Kategori,
    Dompet,
    Transaksi,
    FotoDompet,
    Anggaran,
    Hutang,
    BayarHutang,
  ],
)
class AppDatabase extends _$AppDatabase {
  // Nama file database diganti agar mulai dari database baru yang bersih
  // (data uji coba lama tidak terbawa, itu disengaja).
  // [koneksi] hanya diisi saat pengujian.
  AppDatabase([QueryExecutor? koneksi])
      : super(koneksi ?? driftDatabase(name: 'catatan_keuangan'));

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, dari, ke) async {
      if (dari < 2) {
        // v2: tambah kolom satuan. Data lama otomatis berisi 'pcs'.
        await m.addColumn(transaksi, transaksi.satuan);
      }
      if (dari < 3) {
        // v3: lengkapi kategori (Jasa, Gaji & Upah, Sewa, dst.)
        await _lengkapiKategori();
      }
      if (dari < 4) {
        // v4: tabel foto kartu dompet (tabel baru, data lama aman)
        await m.createTable(fotoDompet);
      }
      if (dari < 5) {
        // v5: tipe 'transfer'. Tabel Transaksi dibangun ulang karena
        // kategoriId kini boleh kosong; dua kolom baru (dompetTujuanId,
        // biayaAdmin) otomatis berisi null dan 0 pada data lama.
        await m.alterTable(
          TableMigration(
            transaksi,
            newColumns: [transaksi.dompetTujuanId, transaksi.biayaAdmin],
          ),
        );
      }
      if (dari == 5) {
        // v6: kolom qty berubah dari bilangan bulat menjadi desimal.
        // Tabel Transaksi dibangun ulang; semua data lama ikut disalin
        // (angka bulat otomatis menjadi desimal, contoh 3 -> 3.0).
        // Kalau dari < 5, langkah v5 di atas sudah membangun tabel
        // dengan definisi terbaru, jadi tidak perlu diulang.
        await m.alterTable(TableMigration(transaksi));
      }
      if (dari < 6) {
        // v6: tabel anggaran bulanan (tabel baru, data lama aman)
        await m.createTable(anggaran);
      }
      if (dari < 7) {
        // v7: hutang piutang (dua tabel baru, data lama aman)
        await m.createTable(hutang);
        await m.createTable(bayarHutang);
      }
    },
    onCreate: (m) async {
      await m.createAll();

      await _lengkapiKategori();

      // Dompet awal: satu kas tunai
      await into(dompet).insert(
        DompetCompanion.insert(
          nama: 'Kas Tunai',
          warna: 0xFF00897B,
          jenis: const Value('tunai'),
          ikon: const Value(0),
        ),
      );
    },
  );

  // ----------------------- DOMPET -----------------------

  Stream<List<DompetItem>> pantauDompet() {
    return (select(dompet)..orderBy([(d) => OrderingTerm.asc(d.id)])).watch();
  }

  Future<List<DompetItem>> ambilDompet() {
    return (select(dompet)..orderBy([(d) => OrderingTerm.asc(d.id)])).get();
  }

  Future<DompetItem> ambilSatuDompet(int id) {
    return (select(dompet)..where((d) => d.id.equals(id))).getSingle();
  }

  /// Mengembalikan id dompet yang disimpan (id baru kalau menambah).
  Future<int> simpanDompet(DompetCompanion data, {int? id}) async {
    if (id == null) {
      return into(dompet).insert(data);
    }
    await (update(dompet)..where((d) => d.id.equals(id))).write(data);
    return id;
  }

  /// Mengembalikan pesan error kalau tidak boleh dihapus, atau null kalau berhasil.
  Future<String?> hapusDompet(int id) async {
    final hitung = transaksi.id.count();
    final q = selectOnly(transaksi)
      ..addColumns([hitung])
      ..where(
        transaksi.dompetId.equals(id) | transaksi.dompetTujuanId.equals(id),
      );
    final jumlahTransaksi =
        (await q.map((r) => r.read(hitung)).getSingle()) ?? 0;
    if (jumlahTransaksi > 0) {
      return 'Dompet ini masih dipakai $jumlahTransaksi transaksi. '
          'Hapus transaksinya dulu, atau tahan lama kartunya di layar utama '
          'untuk menghapus kartu beserta semua datanya sekaligus.';
    }
    final semua = await select(dompet).get();
    if (semua.length <= 1) {
      return 'Minimal harus ada satu dompet.';
    }
    await (delete(fotoDompet)..where((f) => f.dompetId.equals(id))).go();
    await (delete(dompet)..where((d) => d.id.equals(id))).go();
    return null;
  }

  /// Menghapus dompet BESERTA semua transaksinya sekaligus (permanen).
  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> hapusDompetBesertaData(int id) async {
    final semua = await select(dompet).get();
    if (semua.length <= 1) {
      return 'Minimal harus ada satu dompet.';
    }
    await transaction(() async {
      // Termasuk transfer yang berasal dari ATAU menuju kartu ini
      await (delete(transaksi)
            ..where((t) => t.dompetId.equals(id) | t.dompetTujuanId.equals(id)))
          .go();
      await (delete(fotoDompet)..where((f) => f.dompetId.equals(id))).go();
      await (delete(dompet)..where((d) => d.id.equals(id))).go();
    });
    return null;
  }

  // ----------------------- FOTO KARTU -----------------------

  /// Semua foto kartu: {idDompet: bytes PNG}. Hanya berubah kalau foto berubah.
  Stream<Map<int, Uint8List>> pantauFotoDompet() {
    return select(fotoDompet)
        .watch()
        .map((rows) => {for (final r in rows) r.dompetId: r.gambar});
  }

  Future<Uint8List?> ambilFotoDompet(int dompetId) async {
    final r = await (select(
      fotoDompet,
    )..where((f) => f.dompetId.equals(dompetId))).getSingleOrNull();
    return r?.gambar;
  }

  Future<void> simpanFotoDompet(int dompetId, Uint8List gambar) {
    return into(fotoDompet).insertOnConflictUpdate(
      FotoDompetCompanion(dompetId: Value(dompetId), gambar: Value(gambar)),
    );
  }

  Future<void> hapusFotoDompet(int dompetId) async {
    await (delete(fotoDompet)..where((f) => f.dompetId.equals(dompetId))).go();
  }

  // ----------------------- KATEGORI -----------------------

  /// Menambahkan kategori bawaan yang belum ada (tidak membuat duplikat)
  Future<void> _lengkapiKategori() async {
    final ada = (await select(
      kategori,
    ).get()).map((k) => k.nama.toLowerCase()).toSet();
    for (final k in _kategoriBawaan) {
      if (!ada.contains(k.$1.toLowerCase())) {
        await into(kategori)
            .insert(KategoriCompanion.insert(nama: k.$1, ikon: Value(k.$2)));
      }
    }
  }

  /// Menambah kategori buatan sendiri. Kalau namanya sudah ada, id yang lama dipakai.
  Future<int> tambahKategori(String nama, int ikon) async {
    final semua = await select(kategori).get();
    for (final k in semua) {
      if (k.nama.toLowerCase() == nama.toLowerCase()) return k.id;
    }
    return into(kategori)
        .insert(KategoriCompanion.insert(nama: nama, ikon: Value(ikon)));
  }

  Future<List<KategoriItem>> ambilKategori() {
    return (select(kategori)..orderBy([(k) => OrderingTerm.asc(k.id)])).get();
  }

  /// Jumlah transaksi per kategori: {idKategori: jumlah}
  Future<Map<int, int>> hitungPerKategori() async {
    final hitung = transaksi.id.count();
    final q = selectOnly(transaksi)
      ..addColumns([transaksi.kategoriId, hitung])
      ..where(transaksi.kategoriId.isNotNull()) // transfer tidak punya kategori
      ..groupBy([transaksi.kategoriId]);
    final hasil = await q.get();
    return {
      for (final r in hasil) r.read(transaksi.kategoriId)!: r.read(hitung) ?? 0,
    };
  }

  /// Mengubah nama dan ikon kategori.
  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> ubahKategori(int id, String nama, int ikon) async {
    final bersih = nama.trim();
    if (bersih.isEmpty) return 'Nama kategori tidak boleh kosong.';
    final semua = await select(kategori).get();
    for (final k in semua) {
      if (k.id != id && k.nama.toLowerCase() == bersih.toLowerCase()) {
        return 'Sudah ada kategori bernama "${k.nama}".';
      }
    }
    await (update(kategori)..where((k) => k.id.equals(id))).write(
      KategoriCompanion(nama: Value(bersih), ikon: Value(ikon)),
    );
    return null;
  }

  /// Menghapus kategori. Kalau masih dipakai transaksi, [pindahKe] wajib diisi:
  /// semua transaksinya dipindahkan dulu ke kategori tujuan.
  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> hapusKategori(int id, {int? pindahKe}) async {
    final semua = await select(kategori).get();
    if (semua.length <= 1) return 'Minimal harus ada satu kategori.';

    final hitung = transaksi.id.count();
    final q = selectOnly(transaksi)
      ..addColumns([hitung])
      ..where(transaksi.kategoriId.equals(id));
    final jumlahTransaksi =
        (await q.map((r) => r.read(hitung)).getSingle()) ?? 0;

    if (jumlahTransaksi > 0) {
      final tujuanAda =
          pindahKe != null &&
          pindahKe != id &&
          semua.any((k) => k.id == pindahKe);
      if (!tujuanAda) {
        return 'Pilih kategori tujuan untuk memindahkan '
            '$jumlahTransaksi transaksi.';
      }
    }

    await transaction(() async {
      if (jumlahTransaksi > 0) {
        await (update(transaksi)..where((t) => t.kategoriId.equals(id))).write(
          TransaksiCompanion(kategoriId: Value(pindahKe!)),
        );
      }
      // Anggaran milik kategori ini ikut dihapus
      await (delete(anggaran)..where((a) => a.kategoriId.equals(id))).go();
      await (delete(kategori)..where((k) => k.id.equals(id))).go();
    });
    return null;
  }

  Stream<List<KategoriItem>> pantauKategori() {
    return (select(kategori)..orderBy([(k) => OrderingTerm.asc(k.id)])).watch();
  }

  // ----------------------- ANGGARAN -----------------------

  /// Semua anggaran pada satu bulan ('yyyy-MM'): total dan per kategori.
  Stream<List<AnggaranItem>> pantauAnggaran(String bulan) {
    return (select(anggaran)..where((a) => a.bulan.equals(bulan))).watch();
  }

  Future<List<AnggaranItem>> ambilAnggaran(String bulan) {
    return (select(anggaran)..where((a) => a.bulan.equals(bulan))).get();
  }

  /// Menyimpan batas anggaran satu bulan. [kategoriId] == null berarti
  /// anggaran TOTAL. Kalau [batas] <= 0, anggaran itu dihapus.
  Future<void> simpanAnggaran(String bulan, int? kategoriId, int batas) async {
    await transaction(() async {
      final ada =
          await (select(anggaran)..where((a) {
                final cocokBulan = a.bulan.equals(bulan);
                return kategoriId == null
                    ? cocokBulan & a.kategoriId.isNull()
                    : cocokBulan & a.kategoriId.equals(kategoriId);
              }))
              .get();

      if (batas <= 0) {
        for (final a in ada) {
          await (delete(anggaran)..where((x) => x.id.equals(a.id))).go();
        }
        return;
      }

      if (ada.isEmpty) {
        await into(anggaran).insert(
          AnggaranCompanion.insert(
            bulan: bulan,
            kategoriId: Value<int?>(kategoriId),
            batas: batas,
          ),
        );
        return;
      }

      await (update(anggaran)..where((x) => x.id.equals(ada.first.id))).write(
        AnggaranCompanion(batas: Value(batas)),
      );
      // Kalau entah bagaimana ada baris ganda, sisanya dibuang
      for (final a in ada.skip(1)) {
        await (delete(anggaran)..where((x) => x.id.equals(a.id))).go();
      }
    });
  }

  /// Menyalin semua anggaran bulan [dari] ke bulan [ke]. Anggaran yang sudah
  /// ada di bulan tujuan ditimpa. Mengembalikan jumlah anggaran yang disalin.
  Future<int> salinAnggaran(String dari, String ke) async {
    final sumber = await ambilAnggaran(dari);
    for (final a in sumber) {
      await simpanAnggaran(ke, a.kategoriId, a.batas);
    }
    return sumber.length;
  }

  // ----------------------- TRANSAKSI -----------------------

  Stream<List<BarisTransaksi>> pantauTransaksi() {
    // Tabel dompet dipakai dua kali (asal dan tujuan), jadi tujuan diberi alias
    final tujuan = alias(dompet, 'dompet_tujuan');

    final query =
        select(transaksi).join([
          leftOuterJoin(kategori, kategori.id.equalsExp(transaksi.kategoriId)),
          innerJoin(dompet, dompet.id.equalsExp(transaksi.dompetId)),
          leftOuterJoin(tujuan, tujuan.id.equalsExp(transaksi.dompetTujuanId)),
        ])..orderBy([
          OrderingTerm.desc(transaksi.tanggal),
          OrderingTerm.desc(transaksi.id),
        ]);

    return query.watch().map((rows) {
      return rows
          .map(
            (r) => BarisTransaksi(
              r.readTable(transaksi),
              r.readTableOrNull(kategori),
              r.readTable(dompet),
              r.readTableOrNull(tujuan),
            ),
          )
          .toList();
    });
  }

  Future<TransaksiItem> ambilTransaksi(int id) {
    return (select(transaksi)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> simpanTransaksi(TransaksiCompanion data, {int? id}) async {
    if (id == null) {
      await into(transaksi).insert(data);
    } else {
      await (update(transaksi)..where((t) => t.id.equals(id))).write(data);
    }
  }

  Future<void> hapusTransaksi(int id) async {
    await (delete(transaksi)..where((t) => t.id.equals(id))).go();
  }

  // ----------------------- HUTANG PIUTANG -----------------------

  /// Semua catatan hutang piutang, tanggal terbaru dulu.
  Stream<List<CatatanHutang>> pantauHutang() {
    final query =
        select(hutang).join([
          leftOuterJoin(bayarHutang, bayarHutang.hutangId.equalsExp(hutang.id)),
        ])..orderBy([
          OrderingTerm.desc(hutang.tanggal),
          OrderingTerm.desc(hutang.id),
          OrderingTerm.desc(bayarHutang.tanggal),
          OrderingTerm.desc(bayarHutang.id),
        ]);

    return query.watch().map((rows) {
      final hasil = <int, CatatanHutang>{};
      for (final r in rows) {
        final h = r.readTable(hutang);
        final catatan = hasil.putIfAbsent(h.id, () => CatatanHutang(h, []));
        final b = r.readTableOrNull(bayarHutang);
        if (b != null) catatan.bayar.add(b);
      }
      return hasil.values.toList();
    });
  }

  Future<int> _totalBayar(int hutangId) async {
    final total = bayarHutang.jumlah.sum();
    final q = selectOnly(bayarHutang)
      ..addColumns([total])
      ..where(bayarHutang.hutangId.equals(hutangId));
    return (await q.map((r) => r.read(total)).getSingle()) ?? 0;
  }

  /// Menambah ([id] null) atau mengubah catatan.
  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> simpanHutang(HutangCompanion data, {int? id}) {
    return transaction(() async {
      if (id == null) {
        await into(hutang).insert(data);
        return null;
      }
      if (data.jumlah.present && data.jumlah.value < await _totalBayar(id)) {
        return 'Nominal tidak boleh lebih kecil dari yang sudah dibayar.';
      }
      await (update(hutang)..where((h) => h.id.equals(id))).write(data);
      return null;
    });
  }

  /// Menghapus catatan beserta semua pembayarannya.
  Future<void> hapusHutang(int id) {
    return transaction(() async {
      await (delete(bayarHutang)..where((b) => b.hutangId.equals(id))).go();
      await (delete(hutang)..where((h) => h.id.equals(id))).go();
    });
  }

  /// Mencatat pembayaran / cicilan.
  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> bayarkanHutang(int id, int jumlah, DateTime tanggal) {
    return transaction(() async {
      if (jumlah < 1) return 'Isi nominal lebih dari 0';
      final h = await (select(
        hutang,
      )..where((x) => x.id.equals(id))).getSingle();
      if (jumlah > h.jumlah - await _totalBayar(id)) {
        return 'Nominal melebihi sisa';
      }
      await into(bayarHutang).insert(
        BayarHutangCompanion.insert(
          hutangId: id,
          tanggal: tanggal,
          jumlah: jumlah,
        ),
      );
      return null;
    });
  }

  Future<void> hapusBayarHutang(int id) async {
    await (delete(bayarHutang)..where((b) => b.id.equals(id))).go();
  }
}

final database = AppDatabase();
