import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../utils/profil.dart';
import '../utils/tema.dart';
import '../widgets/animasi.dart';
import '../widgets/tumpukan_dompet.dart';
import 'export_excel_sheet.dart';
import 'form_dompet.dart';
import 'form_transaksi.dart';

/// Dompet yang sedang dipilih di Beranda (null = semua dompet).
/// Dibaca oleh tombol Catat di menu bar bawah supaya form langsung memakai
/// dompet yang sama.
final ValueNotifier<int?> dompetAktif = ValueNotifier<int?>(null);

/// Beranda gaya Opsi B (AMOLED Neon):
///  logo & export  ->  sapaan & judul  ->  kartu dompet bertumpuk (geser)
///  ->  Masuk / Keluar  ->  grafik pengeluaran 7 hari  ->  daftar transaksi
class DaftarTransaksi extends StatefulWidget {
  const DaftarTransaksi({super.key});

  @override
  State<DaftarTransaksi> createState() => _DaftarTransaksiState();
}

class _DaftarTransaksiState extends State<DaftarTransaksi> {
  // null = tampilkan semua dompet
  int? _dompetTerpilih;

  // Stream dibuat sekali di sini supaya tidak berkedip saat layar digambar ulang
  final Stream<List<DompetItem>> _streamDompet = database.pantauDompet();
  final Stream<Map<int, Uint8List>> _streamFoto = database.pantauFotoDompet();
  final Stream<List<BarisTransaksi>> _streamTransaksi =
      database.pantauTransaksi();

  void _bukaFormTransaksi({int? id, int? dompetAwal}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormTransaksi(idTransaksi: id, dompetAwal: dompetAwal),
      ),
    );
  }

  int _daftarDompetSaatIni = 0; // dipakai untuk menjaga minimal satu kartu

  void _bukaFormDompet({int? id}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormDompet(idDompet: id)),
    );
  }

  Future<bool> _konfirmasiHapus(TransaksiItem t) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('"${t.namaBarang}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya == true) {
      await database.hapusTransaksi(t.id);
    }
    // Selalu false: daftar akan menghilangkan barisnya sendiri lewat stream
    return false;
  }

  /// Tahan lama kartu dompet: hapus kartu beserta semua transaksinya sekaligus.
  Future<void> _hapusKartu(DompetItem d, List<BarisTransaksi> semua) async {
    if (_daftarDompetSaatIni <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal harus ada satu kartu.')),
      );
      return;
    }
    final jumlah = semua
        .where((b) =>
            b.transaksi.dompetId == d.id ||
            b.transaksi.dompetTujuanId == d.id)
        .length;

    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          title: Text('Hapus kartu "${d.nama}"?'),
          content: Text(
            jumlah == 0
                ? 'Kartu ini belum punya transaksi.'
                : '$jumlah transaksi di kartu ini (termasuk transfer dari/ke '
                    'kartu ini) akan ikut terhapus permanen '
                    'dan tidak bisa dikembalikan. Kalau perlu arsipnya, '
                    'export ke Excel dulu.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.error,
                foregroundColor: cs.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(jumlah == 0 ? 'Hapus kartu' : 'Hapus kartu & data'),
            ),
          ],
        );
      },
    );
    if (ya != true) return;

    final galat = await database.hapusDompetBesertaData(d.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(galat ?? 'Kartu "${d.nama}" dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<DompetItem>>(
        stream: _streamDompet,
        builder: (context, snapDompet) {
          return StreamBuilder<List<BarisTransaksi>>(
            stream: _streamTransaksi,
            builder: (context, snapTransaksi) {
              if (!snapDompet.hasData || !snapTransaksi.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return StreamBuilder<Map<int, Uint8List>>(
                stream: _streamFoto,
                builder: (context, snapFoto) => _isi(
                  snapDompet.data!,
                  snapTransaksi.data!,
                  snapFoto.data ?? const <int, Uint8List>{},
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _isi(
    List<DompetItem> daftarDompet,
    List<BarisTransaksi> semua,
    Map<int, Uint8List> foto,
  ) {
    final cs = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaKeluar = gelap ? const Color(0xFFFF8A7A) : cs.error;
    _daftarDompetSaatIni = daftarDompet.length;

    // Kalau dompet yang dipilih sudah dihapus, kembali ke "semua"
    final terpilih = daftarDompet.any((d) => d.id == _dompetTerpilih)
        ? _dompetTerpilih
        : null;
    dompetAktif.value = terpilih;

    final saldo = <int, int>{
      for (final d in daftarDompet) d.id: hitungSaldo(d, semua),
    };

    // Transfer muncul di kartu asal DAN kartu tujuan
    final tampil = terpilih == null
        ? semua
        : semua
            .where((b) =>
                b.transaksi.dompetId == terpilih ||
                b.transaksi.dompetTujuanId == terpilih)
            .toList();

    // Pengeluaran yang dihitung: tipe keluar + biaya admin transfer di
    // kartu asal (nominal transfer hanya pindah saldo, bukan pengeluaran).
    int pengeluaranDari(TransaksiItem t) {
      if (t.tipe == 'keluar') return t.jumlah;
      if (t.tipe == 'transfer' &&
          (terpilih == null || t.dompetId == terpilih)) {
        return t.biayaAdmin;
      }
      return 0;
    }

    var totalMasuk = 0;
    var totalKeluar = 0;
    for (final b in tampil) {
      final t = b.transaksi;
      if (t.tipe == 'masuk') totalMasuk += t.jumlah;
      totalKeluar += pengeluaranDari(t);
    }

    // Pengeluaran 7 hari terakhir (indeks 6 = hari ini)
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final perHari = List<int>.filled(7, 0);
    for (final b in tampil) {
      final t = b.transaksi;
      final tgl = DateTime(t.tanggal.year, t.tanggal.month, t.tanggal.day);
      final selisih = hariIni.difference(tgl).inDays;
      if (selisih >= 0 && selisih < 7) perHari[6 - selisih] += pengeluaranDari(t);
    }
    final labelHari = List<String>.generate(
      7,
      (i) => DateFormat('E', 'id_ID')
          .format(hariIni.subtract(Duration(days: 6 - i))),
    );

    // Susun daftar: sisipkan judul tanggal di antara transaksi
    final item = <Object>[];
    DateTime? tglTerakhir;
    for (final b in tampil) {
      final tgl = b.transaksi.tanggal;
      final hari = DateTime(tgl.year, tgl.month, tgl.day);
      if (tglTerakhir != hari) {
        item.add(hari);
        tglTerakhir = hari;
      }
      item.add(b);
    }

    final namaTerpilih = terpilih == null
        ? 'Semua dompet'
        : daftarDompet.firstWhere((d) => d.id == terpilih).nama;

    return CustomScrollView(
      slivers: [
        // ------------ HEADER: LOGO + TOMBOL EXPORT ------------
        SliverAppBar(
          floating: true,
          toolbarHeight: 100,
          titleSpacing: 20,
          backgroundColor: cs.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          title: Image.asset(
            gelap ? 'assets/images/logo_gelap.png' : 'assets/images/logo.png',
            height: 76,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
          ),
          actions: [
            Tekan(
              skala: 0.9,
              child: IconButton.outlined(
                tooltip: 'Export ke Excel',
                style: IconButton.styleFrom(
                  side: BorderSide(color: cs.outlineVariant),
                  fixedSize: const Size(44, 44),
                ),
                icon: const Icon(Icons.file_download_rounded, size: 20),
                onPressed: () =>
                    tampilkanExportExcel(context, dompetAwal: terpilih),
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),

        // ------------ SAPAAN + JUDUL ------------
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: namaPengguna,
                  builder: (context, nama, _) {
                    if (nama.isEmpty) return const SizedBox.shrink();
                    return Text(
                      'Halo, $nama',
                      style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
                    );
                  },
                ),
                const Text(
                  'Catatan Keuangan',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ------------ KARTU DOMPET BERTUMPUK ------------
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TumpukanDompet(
              daftar: daftarDompet,
              saldo: saldo,
              foto: foto,
              terpilih: terpilih,
              onPilih: (id) {
                if (id != _dompetTerpilih) setState(() => _dompetTerpilih = id);
              },
              onEdit: (d) => _bukaFormDompet(id: d.id),
              onHapus: (d) => _hapusKartu(d, semua),
              onTambah: () => _bukaFormDompet(),
            ),
          ),
        ),

        // ------------ MASUK / KELUAR ------------
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: _KotakRingkasan(
                    judul: 'Masuk',
                    ikon: Icons.south_west_rounded,
                    nilai: totalMasuk,
                    tanda: '+',
                    warna: cs.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KotakRingkasan(
                    judul: 'Keluar',
                    ikon: Icons.north_east_rounded,
                    nilai: totalKeluar,
                    tanda: '−',
                    warna: warnaKeluar,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ------------ GRAFIK 7 HARI ------------
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: _Grafik7Hari(
              // key berganti saat kartu berganti -> batang tumbuh ulang
              key: ValueKey('grafik-$terpilih'),
              nilai: perHari,
              label: labelHari,
            ),
          ),
        ),

        // ------------ JUDUL DAFTAR ------------
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            child: Row(
              children: [
                Text(
                  'TRANSAKSI',
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    namaTerpilih,
                    key: ValueKey(namaTerpilih),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ------------ DAFTAR TRANSAKSI ------------
        if (item.isEmpty)
          SliverToBoxAdapter(
            child: MunculBertahap(
              key: ValueKey('kosong-$terpilih'),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 56,
                      color: cs.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada transaksi.\nTekan tombol + untuk mulai.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: item.length,
            itemBuilder: (context, i) {
              final x = item[i];
              // key memuat pilihan kartu -> saat kartu berganti, daftar
              // muncul ulang bertahap
              if (x is DateTime) {
                return MunculBertahap(
                  key: ValueKey('tgl-${x.millisecondsSinceEpoch}-$terpilih'),
                  urutan: i,
                  child: _judulTanggal(x, hariIni),
                );
              }
              final b = x as BarisTransaksi;
              return MunculBertahap(
                key: ValueKey('baris-${b.transaksi.id}-$terpilih'),
                urutan: i,
                child: _barisTransaksi(b, terpilih, warnaKeluar),
              );
            },
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _judulTanggal(DateTime tgl, DateTime hariIni) {
    final cs = Theme.of(context).colorScheme;
    final selisih = hariIni.difference(tgl).inDays;
    final teks = selisih == 0
        ? 'HARI INI'
        : selisih == 1
            ? 'KEMARIN'
            : tanggalPanjang(tgl).toUpperCase();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _barisTransaksi(BarisTransaksi b, int? terpilih, Color warnaKeluar) {
    final cs = Theme.of(context).colorScheme;
    final t = b.transaksi;
    final transfer = t.tipe == 'transfer';
    final keluar = t.tipe == 'keluar';

    // Baris kedua: rincian qty, kategori, dompet / "asal → tujuan"
    final bagian = <String>[];
    if (transfer) {
      bagian.add('${b.dompet.nama} → ${b.dompetTujuan?.nama ?? '?'}');
      if (t.biayaAdmin > 0) bagian.add('admin ${rupiah(t.biayaAdmin)}');
    } else {
      if (t.qty != 1 || t.satuan != 'pcs') {
        bagian.add(
          '${formatQty(t.qty)} ${t.satuan} × ${angkaRibuan(t.hargaSatuan)}',
        );
      }
      bagian.add(b.kategori?.nama ?? '-');
      if (terpilih == null) bagian.add(b.dompet.nama);
    }
    final baris2 = bagian.join(' · ');

    // Teks dan warna jumlah di sisi kanan
    String teksJumlah;
    Color warnaJumlah;
    if (transfer) {
      if (terpilih == null) {
        // Semua dompet: transfer netral (tidak menambah/mengurangi total)
        teksJumlah = angkaRibuan(t.jumlah);
        warnaJumlah = cs.tertiary;
      } else {
        final efek = efekKeSaldo(t, terpilih);
        teksJumlah = '${efek < 0 ? '−' : '+'}${angkaRibuan(efek.abs())}';
        warnaJumlah = efek < 0 ? warnaKeluar : cs.primary;
      }
    } else {
      teksJumlah = '${keluar ? '−' : '+'}${angkaRibuan(t.jumlah)}';
      warnaJumlah = keluar ? warnaKeluar : cs.primary;
    }

    return Dismissible(
      key: ValueKey('trx-${t.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _konfirmasiHapus(t),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.delete_rounded, color: cs.onErrorContainer),
      ),
      child: Tekan(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _bukaFormTransaksi(id: t.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.outline.withValues(alpha: 0.6)),
                    ),
                    child: Icon(
                      transfer
                          ? Icons.swap_horiz_rounded
                          : ikonKategoriDari(b.kategori?.ikon ?? 5),
                      color: warnaJumlah,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // NAMA BARANG tampil paling depan
                        Text(
                          t.namaBarang,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          baris2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    teksJumlah,
                    style: TextStyle(
                      fontFamily: hurufAngka,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: warnaJumlah,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Widget kecil pendukung
// ------------------------------------------------------------

class _KotakRingkasan extends StatelessWidget {
  const _KotakRingkasan({
    required this.judul,
    required this.ikon,
    required this.nilai,
    required this.tanda,
    required this.warna,
  });

  final String judul;
  final IconData ikon;
  final int nilai;
  final String tanda;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 14, color: cs.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                judul,
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 2),
          AngkaBerjalan(
            nilai: nilai,
            format: (v) => '$tanda${angkaRibuan(v)}',
            style: TextStyle(
              fontFamily: hurufAngka,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }
}

/// Grafik batang kecil pengeluaran 7 hari terakhir. Batang hari ini memakai
/// warna aksen; batang tumbuh dari bawah saat tampil.
class _Grafik7Hari extends StatelessWidget {
  const _Grafik7Hari({super.key, required this.nilai, required this.label});

  final List<int> nilai;
  final List<String> label;

  String _ringkas(int v) {
    if (v >= 1000000) {
      return 'Rp${(v / 1000000).toStringAsFixed(2).replaceAll('.', ',')} jt';
    }
    if (v >= 1000) return 'Rp${(v / 1000).round()} rb';
    return 'Rp$v';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final total = nilai.fold<int>(0, (a, b) => a + b);
    final maks = nilai.fold<int>(0, (a, b) => b > a ? b : a);
    const tinggiMaks = 56.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Pengeluaran 7 hari',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
              const Spacer(),
              Text(
                _ringkas(total),
                style: TextStyle(
                  fontFamily: hurufAngka,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: tinggiMaks + 18,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: 0,
                            end: maks == 0
                                ? 4
                                : (nilai[i] / maks * tinggiMaks)
                                    .clamp(4.0, tinggiMaks),
                          ),
                          duration: kurangi
                              ? Duration.zero
                              : Duration(milliseconds: 500 + i * 60),
                          curve: Curves.easeOutCubic,
                          builder: (context, h, _) => Container(
                            height: h < 0 ? 0 : h,
                            decoration: BoxDecoration(
                              color: i == 6
                                  ? cs.primary
                                  : cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label[i],
                          style: TextStyle(
                            fontSize: 10,
                            color: i == 6 ? cs.onSurface : cs.onSurfaceVariant,
                            fontWeight: i == 6 ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
