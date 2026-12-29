import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../data/database.dart';
import 'format.dart' show formatQty;

final Border _garis = Border(
  borderStyle: BorderStyle.Thin,
  borderColorHex: ExcelColor.fromHexString('#BDBDBD'),
);

CellStyle _gaya({
  bool tebal = false,
  int? ukuran,
  String? teks,
  String? latar,
  HorizontalAlign rata = HorizontalAlign.Left,
  NumFormat? format,
  bool bungkus = false,
  bool garis = true,
}) {
  return CellStyle(
    bold: tebal,
    fontSize: ukuran,
    fontColorHex: ExcelColor.fromHexString(teks ?? '#000000'),
    backgroundColorHex:
        latar == null ? ExcelColor.none : ExcelColor.fromHexString(latar),
    horizontalAlign: rata,
    verticalAlign: VerticalAlign.Center,
    textWrapping: bungkus ? TextWrapping.WrapText : null,
    numberFormat: format ?? NumFormat.standard_0,
    leftBorder: garis ? _garis : null,
    rightBorder: garis ? _garis : null,
    topBorder: garis ? _garis : null,
    bottomBorder: garis ? _garis : null,
  );
}

void _isi(Sheet sheet, int kolom, int baris, CellValue? nilai, CellStyle gaya) {
  final sel = sheet.cell(
    CellIndex.indexByColumnRow(columnIndex: kolom, rowIndex: baris),
  );
  if (nilai != null) sel.value = nilai;
  sel.cellStyle = gaya;
}

/// Pilihan isi laporan spreadsheet
enum IsiExport {
  rincianSaja, // daftar transaksi saja
  denganRangkuman, // + rangkuman pembelian per barang
  perKategoriSaja, // rincian per kategori (per bulan) + hutang piutang
  semua, // transaksi + rangkuman barang + per kategori + hutang piutang
}

/// Menggabungkan kolom A sampai [kolomAkhir] (bawaan F = 5) pada satu baris,
/// lalu memberi gaya.
void _gabung(Sheet sheet, int baris, String teks, CellStyle gaya,
    {int kolomAkhir = 5}) {
  sheet.merge(
    CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: baris),
    CellIndex.indexByColumnRow(columnIndex: kolomAkhir, rowIndex: baris),
    customValue: TextCellValue(teks),
  );
  sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: baris))
      .cellStyle = gaya;
}

/// Data sementara untuk rangkuman per barang
class _RekapBarang {
  _RekapBarang(this.nama, this.satuan);
  final String nama;
  final String satuan;
  int kali = 0; // berapa kali dibeli
  double jumlah = 0; // total jumlah barang (bisa desimal)
  int biaya = 0; // total biaya
}

/// Kategori khusus (tidak disimpan di database) untuk mengelompokkan biaya admin
/// transfer pada blok "Rincian per Kategori".
final KategoriItem _kategoriBiayaTransfer =
    KategoriItem(id: -1, nama: 'Biaya Transfer', ikon: 0);

/// Biaya admin sebuah transfer dipandang sebagai satu pengeluaran biasa.
TransaksiItem _biayaAdminSebagaiPengeluaran(TransaksiItem t) {
  return TransaksiItem(
    id: t.id,
    tanggal: t.tanggal,
    namaBarang: 'Biaya admin: ${t.namaBarang}',
    qty: 1.0,
    hargaSatuan: t.biayaAdmin,
    satuan: 'pcs',
    jumlah: t.biayaAdmin,
    tipe: 'keluar',
    kategoriId: -1,
    dompetId: t.dompetId,
    dompetTujuanId: null,
    biayaAdmin: 0,
    keterangan: '',
    penerima: '',
    noBukti: '',
  );
}

/// Membuat file .xlsx dan mengembalikan lokasinya.
/// Mengembalikan null kalau tidak ada data pada filter yang dipilih.
///
/// [dompetId] null = semua dompet. [dari] / [sampai] null = tanpa batas.
Future<String?> buatFileExcel({
  required List<DompetItem> daftarDompet,
  required List<BarisTransaksi> semua,
  List<CatatanHutang> hutang = const [],
  int? dompetId,
  DateTime? dari,
  DateTime? sampai,
  IsiExport isi = IsiExport.denganRangkuman,
}) async {
  DateTime hari(DateTime t) => DateTime(t.year, t.month, t.day);
  final tglDari = dari == null ? null : hari(dari);
  final tglSampai = sampai == null ? null : hari(sampai);

  // Dompet yang termasuk dalam laporan
  final dompetLaporan = dompetId == null
      ? daftarDompet
      : daftarDompet.where((d) => d.id == dompetId).toList();

  final idLaporan = dompetLaporan.map((d) => d.id).toSet();

  // Pengaruh sebuah transaksi pada TOTAL saldo semua dompet dalam laporan.
  // Transfer antar dua dompet yang sama-sama ada di laporan saling
  // meniadakan (hanya biaya adminnya yang mengurangi saldo).
  int efek(TransaksiItem t) {
    var e = 0;
    for (final id in idLaporan) {
      e += efekKeSaldo(t, id);
    }
    return e;
  }

  // Urutkan dari yang paling lama ke terbaru (daftar asli terbaru dulu).
  // Transfer ikut kalau kartu asal ATAU kartu tujuannya ada di laporan.
  final urut = semua.reversed
      .where((b) =>
          idLaporan.contains(b.transaksi.dompetId) ||
          idLaporan.contains(b.transaksi.dompetTujuanId))
      .toList();

  // Saldo awal = saldo awal dompet + transaksi sebelum tanggal "dari"
  var saldoAwal = dompetLaporan.fold<int>(0, (a, d) => a + d.saldoAwal);
  final dipakai = <BarisTransaksi>[];
  for (final b in urut) {
    final tgl = hari(b.transaksi.tanggal);
    if (tglDari != null && tgl.isBefore(tglDari)) {
      saldoAwal += efek(b.transaksi);
      continue;
    }
    if (tglSampai != null && tgl.isAfter(tglSampai)) continue;
    dipakai.add(b);
  }

  final tampilKategori =
      isi == IsiExport.perKategoriSaja || isi == IsiExport.semua;

  // Catatan hutang pada periode ini, dari yang paling lama
  final hutangDipakai = !tampilKategori
      ? <CatatanHutang>[]
      : hutang.reversed.where((c) {
          final tgl = hari(c.hutang.tanggal);
          return (tglDari == null || !tgl.isBefore(tglDari)) &&
              (tglSampai == null || !tgl.isAfter(tglSampai));
        }).toList();

  if (dipakai.isEmpty && hutangDipakai.isEmpty) return null;

  // ---------------- Siapkan workbook ----------------
  final excel = Excel.createExcel();
  final bawaan = excel.getDefaultSheet()!;
  excel.rename(bawaan, 'Transaksi');
  final sheet = excel['Transaksi'];

  final fTanggal = DateFormat('d MMM y', 'id_ID');
  final namaDompet =
      dompetId == null ? 'Semua dompet' : dompetLaporan.first.nama;
  final periode = (tglDari == null && tglSampai == null)
      ? 'Semua tanggal'
      : '${tglDari == null ? 'Awal' : fTanggal.format(tglDari)} s/d '
          '${tglSampai == null ? 'Sekarang' : fTanggal.format(tglSampai)}';

  // Kolom "Transfer" hanya muncul kalau memang ada transfer pada laporan ini
  final adaTransfer = dipakai.any((b) => b.transaksi.tipe == 'transfer');

  // Tanpa transaksi (laporan hanya berisi hutang), tabel transaksi dilewati
  final tampilTransaksi =
      isi != IsiExport.perKategoriSaja && dipakai.isNotEmpty;
  final tampilRangkuman =
      isi == IsiExport.denganRangkuman || isi == IsiExport.semua;

  // Judul (3 baris)
  _gabung(sheet, 0, 'CATATAN KEUANGAN',
      _gaya(tebal: true, ukuran: 16, garis: false));
  _gabung(sheet, 1, 'Dompet: $namaDompet', _gaya(garis: false));
  _gabung(sheet, 2, 'Periode: $periode', _gaya(garis: false));

  // ---------------- Gaya yang dipakai bersama ----------------
  final gayaHeader = _gaya(
    tebal: true,
    teks: '#FFFFFF',
    latar: '#00897B',
    rata: HorizontalAlign.Center,
    bungkus: true,
  );
  final rp = NumFormat.custom(formatCode: '#,##0');
  final gTanggal = _gaya(
    rata: HorizontalAlign.Center,
    format: NumFormat.custom(formatCode: 'dd/mm/yyyy'),
  );
  final gTeks = _gaya(bungkus: true);
  final gJumlah = _gaya(rata: HorizontalAlign.Center);
  final gRp = _gaya(rata: HorizontalAlign.Right, format: rp);
  final gTotalTeks = _gaya(tebal: true, latar: '#E0F2F1');
  final gTotalRp = _gaya(
    tebal: true,
    latar: '#E0F2F1',
    rata: HorizontalAlign.Right,
    format: rp,
  );

  // Penunjuk baris berikutnya yang masih kosong (mulai dari 0)
  var baris = 3;

  // ================= 1. DAFTAR TRANSAKSI =================
  if (tampilTransaksi) {
    final judulKolom = [
      'Tanggal',
      'Uraian / Nama Barang',
      'Jumlah Barang',
      'Debit (Uang Masuk)',
      'Kredit (Uang Keluar)',
      if (adaTransfer) 'Transfer (+ masuk / - keluar)',
      'Sisa Saldo',
    ];
    final kolSaldo = judulKolom.length - 1; // kolom Sisa Saldo (terakhir)
    for (var i = 0; i < judulKolom.length; i++) {
      _isi(sheet, i, baris, TextCellValue(judulKolom[i]), gayaHeader);
    }
    sheet.setRowHeight(baris, 32);
    baris++;

    // Baris saldo awal
    _isi(sheet, 0, baris, null, gTanggal);
    _isi(sheet, 1, baris, TextCellValue('Saldo awal'), _gaya(tebal: true));
    _isi(sheet, 2, baris, null, gJumlah);
    _isi(sheet, 3, baris, null, gRp);
    _isi(sheet, 4, baris, null, gRp);
    if (adaTransfer) _isi(sheet, 5, baris, null, gRp);
    _isi(sheet, kolSaldo, baris, IntCellValue(saldoAwal), gRp);
    baris++;

    // Baris transaksi
    final awalExcel = baris + 1; // nomor baris Excel data pertama
    final tampilkanDompet = dompetId == null && daftarDompet.length > 1;
    var saldo = saldoAwal;
    for (final b in dipakai) {
      final t = b.transaksi;
      final masuk = t.tipe == 'masuk';
      final transfer = t.tipe == 'transfer';
      saldo += efek(t);

      String uraian;
      if (transfer) {
        uraian = '${t.namaBarang} '
            '(${b.dompet.nama} → ${b.dompetTujuan?.nama ?? '?'})';
      } else if (tampilkanDompet) {
        uraian = '${t.namaBarang} (${b.dompet.nama})';
      } else {
        uraian = t.namaBarang;
      }

      // Transfer: nominalnya masuk kolom "Transfer" (bukan Debit/Kredit),
      // hanya biaya admin yang masuk Kredit karena itu pengeluaran sungguhan.
      final asalAda = idLaporan.contains(t.dompetId);
      var deltaTransfer = 0;
      if (transfer) {
        if (idLaporan.contains(t.dompetTujuanId)) deltaTransfer += t.jumlah;
        if (asalAda) deltaTransfer -= t.jumlah;
      }

      CellValue? nilaiKredit;
      if (transfer) {
        if (asalAda && t.biayaAdmin > 0) nilaiKredit = IntCellValue(t.biayaAdmin);
      } else if (!masuk) {
        nilaiKredit = IntCellValue(t.jumlah);
      }

      _isi(sheet, 0, baris, DateCellValue.fromDateTime(t.tanggal), gTanggal);
      _isi(sheet, 1, baris, TextCellValue(uraian), gTeks);
      _isi(
        sheet,
        2,
        baris,
        (masuk || transfer)
            ? null
            : TextCellValue('${formatQty(t.qty)} ${t.satuan}'),
        gJumlah,
      );
      _isi(sheet, 3, baris, masuk ? IntCellValue(t.jumlah) : null, gRp);
      _isi(sheet, 4, baris, nilaiKredit, gRp);
      if (adaTransfer) {
        _isi(sheet, 5, baris,
            deltaTransfer == 0 ? null : IntCellValue(deltaTransfer), gRp);
      }
      _isi(sheet, kolSaldo, baris, IntCellValue(saldo), gRp);
      baris++;
    }

    // Baris total (nomor baris Excel data terakhir = indeks baris ini)
    final akhirExcel = baris;
    _isi(sheet, 0, baris, null, gTotalTeks);
    _isi(sheet, 1, baris, TextCellValue('TOTAL'), gTotalTeks);
    _isi(sheet, 2, baris, null, gTotalTeks);
    _isi(sheet, 3, baris, FormulaCellValue('SUM(D$awalExcel:D$akhirExcel)'),
        gTotalRp);
    _isi(sheet, 4, baris, FormulaCellValue('SUM(E$awalExcel:E$akhirExcel)'),
        gTotalRp);
    if (adaTransfer) {
      _isi(sheet, 5, baris, FormulaCellValue('SUM(F$awalExcel:F$akhirExcel)'),
          gTotalRp);
    }
    _isi(sheet, kolSaldo, baris, IntCellValue(saldo), gTotalRp);
    baris++;

    if (adaTransfer) {
      _gabung(
        sheet,
        baris,
        'Catatan: kolom Transfer = pindah saldo antar kartu (bukan pemasukan '
        'atau pengeluaran). Biaya admin transfer dihitung di Kredit.',
        _gaya(ukuran: 10, garis: false),
        kolomAkhir: kolSaldo,
      );
      baris++;
    }
  }

  // ================= 2. RANGKUMAN PEMBELIAN PER BARANG =================
  // Hanya pengeluaran. Barang dianggap sama kalau nama dan satuannya sama
  // (huruf besar/kecil diabaikan), supaya "Beras kg" dan "Beras karung"
  // tidak dijumlahkan jadi satu.
  if (tampilRangkuman) {
    final rekap = <String, _RekapBarang>{};
    for (final b in dipakai) {
      final t = b.transaksi;
      if (t.tipe != 'keluar') continue;
      final nama = t.namaBarang.trim();
      final satuan = t.satuan.trim().isEmpty ? 'pcs' : t.satuan.trim();
      final kunci = '${nama.toLowerCase()}|${satuan.toLowerCase()}';
      final r = rekap.putIfAbsent(kunci, () => _RekapBarang(nama, satuan));
      r.kali += 1;
      r.jumlah += t.qty;
      r.biaya += t.jumlah;
    }

    if (rekap.isNotEmpty) {
      final daftar = rekap.values.toList()
        ..sort((a, b) {
          final cmp = b.kali.compareTo(a.kali); // paling sering dibeli dulu
          return cmp != 0
              ? cmp
              : a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
        });

      baris++; // satu baris kosong
      _gabung(sheet, baris, 'RANGKUMAN PEMBELIAN PER BARANG',
          _gaya(tebal: true, ukuran: 13, garis: false));
      baris++;

      const kolomRangkuman = [
        'No',
        'Nama Barang',
        'Berapa Kali Dibeli',
        'Total Jumlah Barang',
        'Keterangan Jumlah',
        'Total Biaya',
      ];
      for (var i = 0; i < kolomRangkuman.length; i++) {
        _isi(sheet, i, baris, TextCellValue(kolomRangkuman[i]), gayaHeader);
      }
      sheet.setRowHeight(baris, 32);
      baris++;

      final gKali = _gaya(rata: HorizontalAlign.Center, tebal: true);
      var no = 1;
      for (final item in daftar) {
        _isi(sheet, 0, baris, IntCellValue(no), gJumlah);
        _isi(sheet, 1, baris, TextCellValue(item.nama), gTeks);
        _isi(sheet, 2, baris, TextCellValue('${item.kali}x'), gKali);
        _isi(sheet, 3, baris, DoubleCellValue(item.jumlah), gJumlah);
        _isi(sheet, 4, baris,
            TextCellValue('${formatQty(item.jumlah)} ${item.satuan}'), gJumlah);
        _isi(sheet, 5, baris, IntCellValue(item.biaya), gRp);
        no++;
        baris++;
      }
    }
  }

  // ================= 3. RINCIAN PER KATEGORI (PER BULAN) =================
  // Hanya pengeluaran. Kolom: No, Uraian, Jumlah Barang, Kredit, Dompet.
  if (tampilKategori) {
    if (baris > 3) baris++; // satu baris kosong dari blok di atasnya
    _gabung(sheet, baris, 'RINCIAN PER KATEGORI',
        _gaya(tebal: true, ukuran: 13, garis: false));
    baris++;

    // Kelompokkan pengeluaran per kategori ("dipakai" sudah urut lama ke baru)
    // Biaya admin transfer ikut dihitung sebagai pengeluaran (kategori
    // "Biaya Transfer"); nominal transfernya tidak.
    final pengeluaran = <BarisTransaksi>[];
    for (final b in dipakai) {
      final t = b.transaksi;
      if (t.tipe == 'keluar') {
        pengeluaran.add(b);
      } else if (t.tipe == 'transfer' &&
          t.biayaAdmin > 0 &&
          idLaporan.contains(t.dompetId)) {
        pengeluaran.add(BarisTransaksi(
          _biayaAdminSebagaiPengeluaran(t),
          _kategoriBiayaTransfer,
          b.dompet,
        ));
      }
    }

    final perKategori = <int, List<BarisTransaksi>>{};
    for (final b in pengeluaran) {
      perKategori.putIfAbsent(b.kategori!.id, () => []).add(b);
    }
    int totalKeluar(List<BarisTransaksi> l) =>
        l.fold<int>(0, (a, b) => a + b.transaksi.jumlah);

    // Kategori dengan pengeluaran terbesar tampil paling atas
    final urutKategori = perKategori.values.toList()
      ..sort((a, b) {
        final cmp = totalKeluar(b).compareTo(totalKeluar(a));
        return cmp != 0
            ? cmp
            : a.first.kategori!.nama
                .toLowerCase()
                .compareTo(b.first.kategori!.nama.toLowerCase());
      });

    if (urutKategori.isEmpty) {
      _gabung(sheet, baris, 'Tidak ada pengeluaran pada periode ini.',
          _gaya(garis: false),
          kolomAkhir: 4);
      baris++;
    }

    const kolomKategori = [
      'No',
      'Uraian / Nama Barang',
      'Jumlah Barang',
      'Kredit (Uang Keluar)',
      'Dompet',
    ];
    const kolomAkhir = 4; // A sampai E
    final gKategori = _gaya(
      tebal: true,
      ukuran: 12,
      teks: '#FFFFFF',
      latar: '#00695C',
      garis: false,
    );
    final gBulan = _gaya(tebal: true, latar: '#B2DFDB', garis: false);
    final gTotalKat = _gaya(tebal: true, latar: '#80CBC4');
    final gTotalKatRp = _gaya(
      tebal: true,
      latar: '#80CBC4',
      rata: HorizontalAlign.Right,
      format: rp,
    );
    final fBulan = DateFormat('MMMM y', 'id_ID');

    for (final daftarKat in urutKategori) {
      final kat = daftarKat.first.kategori!;

      // Judul kategori + header kolom
      _gabung(sheet, baris, 'KATEGORI: ${kat.nama}', gKategori,
          kolomAkhir: kolomAkhir);
      sheet.setRowHeight(baris, 24);
      baris++;
      for (var i = 0; i < kolomKategori.length; i++) {
        _isi(sheet, i, baris, TextCellValue(kolomKategori[i]), gayaHeader);
      }
      sheet.setRowHeight(baris, 32);
      baris++;

      // Kelompokkan per bulan (urutan sudah dari bulan paling awal)
      final perBulan = <int, List<BarisTransaksi>>{};
      for (final b in daftarKat) {
        final tgl = b.transaksi.tanggal;
        perBulan.putIfAbsent(tgl.year * 100 + tgl.month, () => []).add(b);
      }

      final barisSubtotal = <int>[]; // nomor baris Excel tiap subtotal
      for (final bulan in perBulan.values) {
        final namaBulan = fBulan.format(bulan.first.transaksi.tanggal);
        _gabung(sheet, baris, namaBulan, gBulan, kolomAkhir: kolomAkhir);
        baris++;

        final awalExcel = baris + 1;
        var no = 1; // nomor urut dimulai lagi dari 1 tiap bulan
        for (final b in bulan) {
          final t = b.transaksi;
          _isi(sheet, 0, baris, IntCellValue(no), gJumlah);
          _isi(sheet, 1, baris, TextCellValue(t.namaBarang), gTeks);
          _isi(sheet, 2, baris,
              TextCellValue('${formatQty(t.qty)} ${t.satuan}'), gJumlah);
          _isi(sheet, 3, baris, IntCellValue(t.jumlah), gRp);
          _isi(sheet, 4, baris, TextCellValue(b.dompet.nama), gTeks);
          no++;
          baris++;
        }
        final akhirExcel = baris;

        // Subtotal bulan
        _isi(sheet, 0, baris, null, gTotalTeks);
        _isi(sheet, 1, baris, TextCellValue('Subtotal $namaBulan'),
            gTotalTeks);
        _isi(sheet, 2, baris, null, gTotalTeks);
        _isi(sheet, 3, baris,
            FormulaCellValue('SUM(D$awalExcel:D$akhirExcel)'), gTotalRp);
        _isi(sheet, 4, baris, null, gTotalTeks);
        barisSubtotal.add(baris + 1);
        baris++;
      }

      // Total kategori = jumlah semua subtotal bulannya
      final refD = barisSubtotal.map((r) => 'D$r').join(',');
      _isi(sheet, 0, baris, null, gTotalKat);
      _isi(sheet, 1, baris, TextCellValue('TOTAL ${kat.nama}'), gTotalKat);
      _isi(sheet, 2, baris, null, gTotalKat);
      _isi(sheet, 3, baris, FormulaCellValue('SUM($refD)'), gTotalKatRp);
      _isi(sheet, 4, baris, null, gTotalKat);
      baris += 2; // satu baris kosong sebelum kategori berikutnya
    }
  }

  // ================= 4. CATATAN HUTANG PIUTANG =================
  // Tidak memengaruhi saldo dan tidak mengikuti pilihan dompet.
  if (tampilKategori) {
    if (baris > 3) baris++; // satu baris kosong dari blok di atasnya
    const kolomHutang = [
      'Tanggal',
      'Nama',
      'Jenis',
      'Nominal',
      'Terbayar',
      'Sisa',
      'Jatuh Tempo',
      'Status',
      'Keterangan',
    ];
    _gabung(sheet, baris, 'CATATAN HUTANG PIUTANG',
        _gaya(tebal: true, ukuran: 13, garis: false));
    baris++;

    if (hutangDipakai.isEmpty) {
      _gabung(sheet, baris, 'Tidak ada catatan hutang piutang pada periode ini.',
          _gaya(garis: false));
      baris++;
    } else {
      final kini = DateTime.now();
      _gabung(
        sheet,
        baris,
        'Terbayar dan sisa dihitung sampai ${fTanggal.format(kini)}.',
        _gaya(ukuran: 10, garis: false),
      );
      baris++;
      for (var i = 0; i < kolomHutang.length; i++) {
        _isi(sheet, i, baris, TextCellValue(kolomHutang[i]), gayaHeader);
      }
      sheet.setRowHeight(baris, 32);
      baris++;

      // Hutang dulu, lalu piutang; masing-masing dengan totalnya sendiri
      // karena arah uangnya berlawanan.
      for (final piutang in [false, true]) {
        final kelompok =
            hutangDipakai.where((c) => c.piutang == piutang).toList();
        if (kelompok.isEmpty) continue;
        final jenis = piutang ? 'Piutang saya' : 'Hutang saya';

        final awalExcel = baris + 1;
        for (final c in kelompok) {
          final h = c.hutang;
          final tempo = h.jatuhTempo;
          final status = c.lunas
              ? 'Lunas'
              : c.lewatTempo(kini)
                  ? 'Lewat jatuh tempo'
                  : 'Belum lunas';
          _isi(sheet, 0, baris, DateCellValue.fromDateTime(h.tanggal), gTanggal);
          _isi(sheet, 1, baris, TextCellValue(h.nama), gTeks);
          _isi(sheet, 2, baris, TextCellValue(jenis), gJumlah);
          _isi(sheet, 3, baris, IntCellValue(h.jumlah), gRp);
          _isi(sheet, 4, baris, IntCellValue(c.terbayar), gRp);
          _isi(sheet, 5, baris, IntCellValue(c.sisa), gRp);
          _isi(sheet, 6, baris,
              tempo == null ? null : DateCellValue.fromDateTime(tempo),
              gTanggal);
          _isi(sheet, 7, baris, TextCellValue(status), gJumlah);
          _isi(sheet, 8, baris,
              h.keterangan.isEmpty ? null : TextCellValue(h.keterangan), gTeks);
          baris++;
        }
        final akhirExcel = baris;

        for (var i = 0; i < kolomHutang.length; i++) {
          _isi(sheet, i, baris, null, gTotalTeks);
        }
        _isi(sheet, 1, baris, TextCellValue('TOTAL ${jenis.toUpperCase()}'),
            gTotalTeks);
        for (final (i, huruf) in const [(3, 'D'), (4, 'E'), (5, 'F')]) {
          _isi(sheet, i, baris,
              FormulaCellValue('SUM($huruf$awalExcel:$huruf$akhirExcel)'),
              gTotalRp);
        }
        baris++;
      }
    }
  }

  // ---------------- Lebar kolom ----------------
  sheet.setColumnWidth(0, 14);
  sheet.setColumnWidth(1, 40);
  sheet.setColumnWidth(2, 16);
  sheet.setColumnWidth(3, 20);
  sheet.setColumnWidth(4, 20);
  sheet.setColumnWidth(5, 20);
  sheet.setColumnWidth(6, 20);
  sheet.setColumnWidth(7, 20);
  sheet.setColumnWidth(8, 36);

  // ---------------- Simpan ke file sementara ----------------
  final bytes = excel.save();
  if (bytes == null) return null;

  final folder = await getTemporaryDirectory();
  final stempel = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
  final path = '${folder.path}/catatan_keuangan_$stempel.xlsx';
  await File(path).writeAsBytes(bytes);
  return path;
}
