import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';

/// Anggaran bulanan:
///  - satu anggaran TOTAL per bulan
///  - batas per kategori (opsional)
/// Yang dihitung "terpakai" adalah pengeluaran bulan itu. Biaya admin transfer
/// ikut masuk ke total, tetapi tidak ke kategori mana pun.
class HalamanAnggaran extends StatefulWidget {
  const HalamanAnggaran({super.key});

  @override
  State<HalamanAnggaran> createState() => _HalamanAnggaranState();
}

class _HalamanAnggaranState extends State<HalamanAnggaran> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month, 1);

  final Stream<List<BarisTransaksi>> _streamTransaksi =
      database.pantauTransaksi();
  final Stream<List<KategoriItem>> _streamKategori = database.pantauKategori();
  late Stream<List<AnggaranItem>> _streamAnggaran =
      database.pantauAnggaran(kunciBulan(_bulan));

  void _geserBulan(int selisih) {
    setState(() {
      _bulan = DateTime(_bulan.year, _bulan.month + selisih, 1);
      _streamAnggaran = database.pantauAnggaran(kunciBulan(_bulan));
    });
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _salinDariBulanLalu() async {
    final lalu = DateTime(_bulan.year, _bulan.month - 1, 1);
    final n = await database.salinAnggaran(
      kunciBulan(lalu),
      kunciBulan(_bulan),
    );
    if (!mounted) return;
    _pesan(
      n == 0
          ? 'Tidak ada anggaran di ${namaBulan(lalu)}.'
          : '$n anggaran disalin dari ${namaBulan(lalu)}.',
    );
  }

  /// Mengembalikan: null = batal, 0 = hapus, lebih dari 0 = batas baru.
  Future<int?> _dialogBatas({
    required String judul,
    int? awal,
    required bool bisaHapus,
  }) {
    return showDialog<int>(
      context: context,
      builder: (_) => _DialogBatas(
        judul: judul,
        awal: awal,
        bisaHapus: bisaHapus,
      ),
    );
  }

  Future<void> _aturTotal(AnggaranItem? ada) async {
    final hasil = await _dialogBatas(
      judul: 'Anggaran total ${namaBulan(_bulan)}',
      awal: ada?.batas,
      bisaHapus: ada != null,
    );
    if (hasil == null) return;
    await database.simpanAnggaran(kunciBulan(_bulan), null, hasil);
  }

  Future<void> _aturKategori(KategoriItem k, AnggaranItem? ada) async {
    final hasil = await _dialogBatas(
      judul: 'Batas ${k.nama}',
      awal: ada?.batas,
      bisaHapus: ada != null,
    );
    if (hasil == null) return;
    await database.simpanAnggaran(kunciBulan(_bulan), k.id, hasil);
  }

  /// Pilih kategori yang belum punya batas, lalu minta nominalnya.
  Future<void> _tambahKategori(List<KategoriItem> belum) async {
    if (belum.isEmpty) {
      _pesan('Semua kategori sudah punya batas.');
      return;
    }
    final pilih = await showModalBottomSheet<KategoriItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.6,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Pilih kategori',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final k in belum)
                      ListTile(
                        leading: Icon(ikonKategoriDari(k.ikon)),
                        title: Text(k.nama),
                        onTap: () => Navigator.pop(ctx, k),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (pilih == null) return;
    await _aturKategori(pilih, null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anggaran'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Opsi',
            onSelected: (nilai) {
              if (nilai == 'salin') _salinDariBulanLalu();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'salin',
                child: ListTile(
                  leading: Icon(Icons.content_copy_rounded),
                  title: Text('Salin dari bulan lalu'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<BarisTransaksi>>(
        stream: _streamTransaksi,
        builder: (context, snapTrx) {
          return StreamBuilder<List<KategoriItem>>(
            stream: _streamKategori,
            builder: (context, snapKat) {
              return StreamBuilder<List<AnggaranItem>>(
                stream: _streamAnggaran,
                builder: (context, snapAng) {
                  if (!snapTrx.hasData ||
                      !snapKat.hasData ||
                      !snapAng.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return _isi(snapTrx.data!, snapKat.data!, snapAng.data!);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _isi(
    List<BarisTransaksi> semua,
    List<KategoriItem> daftarKategori,
    List<AnggaranItem> daftarAnggaran,
  ) {
    final cs = Theme.of(context).colorScheme;

    // ---------- Pengeluaran bulan ini ----------
    var totalPakai = 0;
    final pakaiKategori = <int, int>{};
    for (final b in semua) {
      final t = b.transaksi;
      if (t.tanggal.year != _bulan.year || t.tanggal.month != _bulan.month) {
        continue;
      }
      if (t.tipe == 'keluar') {
        totalPakai += t.jumlah;
        final k = t.kategoriId;
        if (k != null) pakaiKategori[k] = (pakaiKategori[k] ?? 0) + t.jumlah;
      } else if (t.tipe == 'transfer') {
        totalPakai += t.biayaAdmin; // biaya admin dihitung pengeluaran
      }
    }

    // ---------- Anggaran bulan ini ----------
    AnggaranItem? anggaranTotal;
    final anggaranKategori = <int, AnggaranItem>{};
    for (final a in daftarAnggaran) {
      if (a.kategoriId == null) {
        anggaranTotal = a;
      } else {
        anggaranKategori[a.kategoriId!] = a;
      }
    }

    final adaBaris = <KategoriItem>[
      for (final k in daftarKategori)
        if (anggaranKategori.containsKey(k.id)) k,
    ];
    // Yang paling mendekati / melewati batas ditaruh paling atas
    double rasio(KategoriItem k) {
      final batas = anggaranKategori[k.id]!.batas;
      return (pakaiKategori[k.id] ?? 0) / batas;
    }

    adaBaris.sort((a, b) => rasio(b).compareTo(rasio(a)));
    final belumAda = <KategoriItem>[
      for (final k in daftarKategori)
        if (!anggaranKategori.containsKey(k.id)) k,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // ---------- PILIH BULAN ----------
        Row(
          children: [
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: () => _geserBulan(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                namaBulan(_bulan),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: () => _geserBulan(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // ---------- ANGGARAN TOTAL ----------
        _KartuTotal(
          batas: anggaranTotal?.batas,
          terpakai: totalPakai,
          onTap: () => _aturTotal(anggaranTotal),
        ),
        const SizedBox(height: 20),

        // ---------- PER KATEGORI ----------
        Row(
          children: [
            Text(
              'Per kategori',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _tambahKategori(belumAda),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (adaBaris.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Belum ada batas per kategori di ${namaBulan(_bulan)}.\n'
              'Tekan Tambah, atau salin dari bulan lalu lewat menu di '
              'kanan atas.',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          )
        else
          for (final k in adaBaris)
            _BarisKategori(
              kategori: k,
              batas: anggaranKategori[k.id]!.batas,
              terpakai: pakaiKategori[k.id] ?? 0,
              onTap: () => _aturKategori(k, anggaranKategori[k.id]),
            ),
      ],
    );
  }
}

// ------------------------------------------------------------
// Warna progres: aman -> hampir habis -> melebihi
// ------------------------------------------------------------

Color _warnaProgres(double rasio, ColorScheme cs) {
  if (rasio > 1) return cs.error;
  if (rasio >= 0.8) return cs.tertiary;
  return cs.primary;
}

class _KartuTotal extends StatelessWidget {
  const _KartuTotal({
    required this.batas,
    required this.terpakai,
    required this.onTap,
  });

  final int? batas;
  final int terpakai;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final b = batas;

    return Material(
      color: cs.primaryContainer,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: b == null
              ? Row(
                  children: [
                    Icon(Icons.savings_rounded,
                        size: 32, color: cs.onPrimaryContainer),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Anggaran total belum diatur',
                            style: TextStyle(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Terpakai bulan ini ${rupiah(terpakai)}. '
                            'Ketuk untuk mengatur.',
                            style: TextStyle(
                              color: cs.onPrimaryContainer,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : _isiAda(context, cs, b),
        ),
      ),
    );
  }

  Widget _isiAda(BuildContext context, ColorScheme cs, int b) {
    final rasio = b == 0 ? 0.0 : terpakai / b;
    final sisa = b - terpakai;
    final lebih = sisa < 0;
    final warna = _warnaProgres(rasio, cs);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Anggaran total',
          style: TextStyle(color: cs.onPrimaryContainer, fontSize: 12.5),
        ),
        const SizedBox(height: 2),
        Text(
          rupiah(b),
          style: TextStyle(
            color: cs.onPrimaryContainer,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: rasio.clamp(0.0, 1.0),
            minHeight: 12,
            color: warna,
            backgroundColor: cs.surface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                'Terpakai ${rupiah(terpakai)} (${(rasio * 100).round()}%)',
                style: TextStyle(color: cs.onPrimaryContainer),
              ),
            ),
            Text(
              lebih ? 'Lebih ${rupiah(-sisa)}' : 'Sisa ${rupiah(sisa)}',
              style: TextStyle(
                color: lebih ? cs.error : cs.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BarisKategori extends StatelessWidget {
  const _BarisKategori({
    required this.kategori,
    required this.batas,
    required this.terpakai,
    required this.onTap,
  });

  final KategoriItem kategori;
  final int batas;
  final int terpakai;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rasio = batas == 0 ? 0.0 : terpakai / batas;
    final sisa = batas - terpakai;
    final lebih = sisa < 0;
    final warna = _warnaProgres(rasio, cs);

    return Card(
      elevation: 0,
      color: cs.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      ikonKategoriDari(kategori.ikon),
                      size: 22,
                      color: cs.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      kategori.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(
                    '${(rasio * 100).round()}%',
                    style: TextStyle(
                      color: warna,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: rasio.clamp(0.0, 1.0),
                  minHeight: 8,
                  color: warna,
                  backgroundColor: cs.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${rupiah(terpakai)} dari ${rupiah(batas)}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  Text(
                    lebih ? 'Lebih ${rupiah(-sisa)}' : 'Sisa ${rupiah(sisa)}',
                    style: TextStyle(
                      color: lebih ? cs.error : cs.onSurfaceVariant,
                      fontSize: 12.5,
                      fontWeight: lebih ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Dialog isi nominal batas. Hasil: 0 = hapus, > 0 = simpan, null = batal
// ------------------------------------------------------------

class _DialogBatas extends StatefulWidget {
  const _DialogBatas({
    required this.judul,
    required this.awal,
    required this.bisaHapus,
  });

  final String judul;
  final int? awal;
  final bool bisaHapus;

  @override
  State<_DialogBatas> createState() => _DialogBatasState();
}

class _DialogBatasState extends State<_DialogBatas> {
  late final TextEditingController _isi = TextEditingController(
    text: widget.awal == null ? '' : widget.awal.toString(),
  );
  String? _galat;

  @override
  void dispose() {
    _isi.dispose();
    super.dispose();
  }

  void _simpan() {
    final nilai = int.tryParse(_isi.text) ?? 0;
    if (nilai < 1) {
      setState(() => _galat = 'Isi nominal lebih dari 0');
      return;
    }
    Navigator.pop(context, nilai);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.judul),
      content: TextField(
        controller: _isi,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _simpan(),
        decoration: InputDecoration(
          labelText: 'Batas anggaran',
          prefixText: 'Rp ',
          errorText: _galat,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        if (widget.bisaHapus)
          TextButton(
            onPressed: () => Navigator.pop(context, 0),
            child: Text(
              'Hapus',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
