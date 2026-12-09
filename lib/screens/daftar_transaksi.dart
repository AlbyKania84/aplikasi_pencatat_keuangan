import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../widgets/kartu_dompet.dart';
import 'backup_restore.dart';
import 'export_excel_sheet.dart';
import 'form_dompet.dart';
import 'grafik_bulanan.dart';
import 'form_transaksi.dart';
import 'kelola_kategori.dart';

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
    final jumlah = semua.where((b) => b.transaksi.dompetId == d.id).length;

    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          title: Text('Hapus kartu "${d.nama}"?'),
          content: Text(
            jumlah == 0
                ? 'Kartu ini belum punya transaksi.'
                : '$jumlah transaksi di kartu ini akan ikut terhapus permanen '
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaFormTransaksi(dompetAwal: _dompetTerpilih),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Catat'),
      ),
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
    _daftarDompetSaatIni = daftarDompet.length;

    // Kalau dompet yang dipilih sudah dihapus, kembali ke "semua"
    final terpilih = daftarDompet.any((d) => d.id == _dompetTerpilih)
        ? _dompetTerpilih
        : null;

    final tampil = terpilih == null
        ? semua
        : semua.where((b) => b.transaksi.dompetId == terpilih).toList();

    var totalMasuk = 0;
    var totalKeluar = 0;
    for (final b in tampil) {
      if (b.transaksi.tipe == 'masuk') {
        totalMasuk += b.transaksi.jumlah;
      } else {
        totalKeluar += b.transaksi.jumlah;
      }
    }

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
          title: Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/images/logo_gelap.png'
                : 'assets/images/logo.png',
            height: 76,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
          ),
          actions: [
            IconButton(
              tooltip: 'Grafik bulanan',
              icon: const Icon(Icons.bar_chart_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GrafikBulanan(dompetAwal: terpilih),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Export ke Excel',
              icon: const Icon(Icons.file_download_rounded),
              onPressed: () =>
                  tampilkanExportExcel(context, dompetAwal: terpilih),
            ),
            PopupMenuButton<String>(
              tooltip: 'Menu lainnya',
              onSelected: (nilai) {
                if (nilai == 'kategori') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const KelolaKategori()),
                  );
                } else if (nilai == 'cadangan') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BackupRestore()),
                  );
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'kategori',
                  child: ListTile(
                    leading: Icon(Icons.category_rounded),
                    title: Text('Kelola kategori'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'cadangan',
                  child: ListTile(
                    leading: Icon(Icons.backup_rounded),
                    title: Text('Cadangkan & pulihkan'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),

        // ------------ JUDUL ------------
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              'Catatan Keuangan',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ),

        // ------------ KARTU DOMPET ------------
        SliverToBoxAdapter(
          child: SizedBox(
            height: 184,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final d in daftarDompet)
                  Padding(
                    padding: const EdgeInsets.only(right: 12, top: 4, bottom: 8),
                    child: SizedBox(
                      width: 290,
                      child: GestureDetector(
                        onLongPress: () => _hapusKartu(d, semua),
                        child: KartuDompet(
                        nama: d.nama,
                        jenis: d.jenis,
                        keterangan: d.keterangan,
                        saldo: hitungSaldo(d, semua),
                        warna: d.warna,
                        ikon: d.ikon,
                        foto: foto[d.id],
                        terpilih: terpilih == d.id,
                        onTap: () => setState(() {
                          _dompetTerpilih = terpilih == d.id ? null : d.id;
                        }),
                        onEdit: () => _bukaFormDompet(id: d.id),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: _KartuTambahDompet(onTap: () => _bukaFormDompet()),
                ),
              ],
            ),
          ),
        ),

        // ------------ RINGKASAN ------------
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: _KotakRingkasan(
                    judul: 'Pemasukan',
                    nilai: totalMasuk,
                    ikon: Icons.south_west_rounded,
                    warnaLatar: cs.primaryContainer,
                    warnaTeks: cs.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KotakRingkasan(
                    judul: 'Pengeluaran',
                    nilai: totalKeluar,
                    ikon: Icons.north_east_rounded,
                    warnaLatar: cs.errorContainer,
                    warnaTeks: cs.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Text(
                  'Transaksi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                Text(
                  namaTerpilih,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: cs.primary,
                      ),
                ),
              ],
            ),
          ),
        ),

        // ------------ DAFTAR TRANSAKSI ------------
        if (item.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 32),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 64,
                    color: cs.outlineVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada transaksi.\nTekan tombol Catat untuk mulai.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: item.length,
            itemBuilder: (context, i) {
              final x = item[i];
              if (x is DateTime) return _judulTanggal(x);
              return _barisTransaksi(x as BarisTransaksi);
            },
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }

  Widget _judulTanggal(DateTime tgl) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Text(
        tanggalPanjang(tgl),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Widget _barisTransaksi(BarisTransaksi b) {
    final cs = Theme.of(context).colorScheme;
    final t = b.transaksi;
    final keluar = t.tipe == 'keluar';

    final baris2 = '${b.kategori.nama}  •  ${b.dompet.nama}';
    final rincian = (t.qty > 1 || t.satuan != 'pcs')
        ? '${t.qty} ${t.satuan} × ${rupiah(t.hargaSatuan)}'
        : '';

    return Dismissible(
      key: ValueKey('trx-${t.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _konfirmasiHapus(t),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(Icons.delete_rounded, color: cs.onErrorContainer),
      ),
      child: Card(
        elevation: 0,
        color: cs.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: InkWell(
          onTap: () => _bukaFormTransaksi(id: t.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: keluar ? cs.secondaryContainer : cs.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    ikonKategoriDari(b.kategori.ikon),
                    color: keluar
                        ? cs.onSecondaryContainer
                        : cs.onPrimaryContainer,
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
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        baris2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: 12.5,
                        ),
                      ),
                      if (rincian.isNotEmpty)
                        Text(
                          rincian,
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
                  '${keluar ? '-' : '+'}${rupiah(t.jumlah)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: keluar ? cs.error : cs.primary,
                  ),
                ),
              ],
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

class _KartuTambahDompet extends StatelessWidget {
  const _KartuTambahDompet({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 140,
      child: Material(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_rounded, size: 36, color: cs.primary),
              const SizedBox(height: 8),
              Text(
                'Tambah\ndompet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KotakRingkasan extends StatelessWidget {
  const _KotakRingkasan({
    required this.judul,
    required this.nilai,
    required this.ikon,
    required this.warnaLatar,
    required this.warnaTeks,
  });

  final String judul;
  final int nilai;
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaTeks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(ikon, color: warnaTeks),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: TextStyle(color: warnaTeks, fontSize: 12),
                ),
                Text(
                  rupiah(nilai),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: warnaTeks,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
