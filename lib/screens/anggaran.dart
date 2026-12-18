import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../utils/tema.dart';
import '../widgets/animasi.dart';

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

    final kunci = kunciBulan(_bulan);

    return ListView(
      // bawah: ruang untuk menu bawah yang mengambang
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        // ---------- PILIH BULAN ----------
        Row(
          children: [
            Tekan(
              skala: 0.88,
              child: IconButton.outlined(
                tooltip: 'Bulan sebelumnya',
                style: IconButton.styleFrom(
                  side: BorderSide(color: cs.outlineVariant),
                ),
                onPressed: () => _geserBulan(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  namaBulan(_bulan),
                  key: ValueKey(kunci),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Tekan(
              skala: 0.88,
              child: IconButton.outlined(
                tooltip: 'Bulan berikutnya',
                style: IconButton.styleFrom(
                  side: BorderSide(color: cs.outlineVariant),
                ),
                onPressed: () => _geserBulan(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // ---------- ANGGARAN TOTAL ----------
        MunculBertahap(
          key: ValueKey('total-$kunci'),
          child: _KartuTotal(
            batas: anggaranTotal?.batas,
            terpakai: totalPakai,
            onTap: () => _aturTotal(anggaranTotal),
          ),
        ),
        const SizedBox(height: 22),

        // ---------- PER KATEGORI ----------
        Row(
          children: [
            Text(
              'PER KATEGORI',
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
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
          MunculBertahap(
            key: ValueKey('kosong-$kunci'),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Text(
                'Belum ada batas per kategori di ${namaBulan(_bulan)}.\n'
                'Tekan Tambah, atau salin dari bulan lalu lewat menu di '
                'kanan atas.',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          )
        else
          for (var i = 0; i < adaBaris.length; i++)
            MunculBertahap(
              key: ValueKey('kat-${adaBaris[i].id}-$kunci'),
              urutan: i + 1,
              child: _BarisKategori(
                kategori: adaBaris[i],
                batas: anggaranKategori[adaBaris[i].id]!.batas,
                terpakai: pakaiKategori[adaBaris[i].id] ?? 0,
                onTap: () =>
                    _aturKategori(adaBaris[i], anggaranKategori[adaBaris[i].id]),
              ),
            ),
      ],
    );
  }
}

// ------------------------------------------------------------
// Warna progres: aman -> hampir habis -> melebihi
// ------------------------------------------------------------

Color _warnaProgres(double rasio, BuildContext context) {
  if (rasio > 1) return warnaKeluarDari(context);
  if (rasio >= 0.8) return warnaWaspadaDari(context);
  return Theme.of(context).colorScheme.primary;
}

String _rp(int v) => v < 0 ? '-Rp${angkaRibuan(-v)}' : 'Rp${angkaRibuan(v)}';

/// Bilah progres yang mengisi perlahan saat tampil / berubah.
class _BilahProgres extends StatelessWidget {
  const _BilahProgres({
    required this.rasio,
    required this.warna,
    required this.tinggi,
  });

  final double rasio;
  final Color warna;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ClipRRect(
      borderRadius: BorderRadius.circular(tinggi),
      child: SizedBox(
        height: tinggi,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: cs.surfaceContainerHighest),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: rasio.clamp(0.0, 1.0)),
              duration:
                  kurangi ? Duration.zero : const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: warna,
                    borderRadius: BorderRadius.circular(tinggi),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final b = batas;
    final rasio = (b == null || b == 0) ? 0.0 : terpakai / b;
    final warna = _warnaProgres(rasio, context);

    return Tekan(
      skala: 0.97,
      child: Material(
        color: latarKartuDari(context),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(
            color: gelap ? const Color(0xFF2A2A2A) : cs.outlineVariant,
          ),
        ),
        child: Stack(
          children: [
            // Cahaya lembut warna status di pojok kanan atas
            Positioned(
              right: -60,
              top: -80,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      warna.withValues(alpha: 0.22),
                      warna.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: b == null ? _isiKosong(cs) : _isiAda(context, cs, b),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _isiKosong(ColorScheme cs) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(Icons.savings_rounded, color: cs.onPrimary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Anggaran total belum diatur',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'Terpakai bulan ini ${_rp(terpakai)}. Ketuk untuk mengatur.',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _isiAda(BuildContext context, ColorScheme cs, int b) {
    final rasio = b == 0 ? 0.0 : terpakai / b;
    final sisa = b - terpakai;
    final lebih = sisa < 0;
    final warna = _warnaProgres(rasio, context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'ANGGARAN TOTAL',
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: 11.5,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              '${(rasio * 100).round()}%',
              style: TextStyle(
                fontFamily: hurufAngka,
                color: warna,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        AngkaBerjalan(
          nilai: b,
          format: _rp,
          style: const TextStyle(
            fontFamily: hurufAngka,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 14),
        _BilahProgres(rasio: rasio, warna: warna, tinggi: 10),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Terpakai',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                  ),
                  AngkaBerjalan(
                    nilai: terpakai,
                    format: _rp,
                    style: const TextStyle(
                      fontFamily: hurufAngka,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  lebih ? 'Lebih' : 'Sisa',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                ),
                AngkaBerjalan(
                  nilai: sisa.abs(),
                  format: _rp,
                  style: TextStyle(
                    fontFamily: hurufAngka,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: lebih ? warnaKeluarDari(context) : cs.primary,
                  ),
                ),
              ],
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
    final warna = _warnaProgres(rasio, context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Tekan(
        child: Material(
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: cs.outlineVariant),
          ),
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
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: cs.outline.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Icon(
                          ikonKategoriDari(kategori.ikon),
                          size: 20,
                          color: warna,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          kategori.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${(rasio * 100).round()}%',
                        style: TextStyle(
                          fontFamily: hurufAngka,
                          color: warna,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _BilahProgres(rasio: rasio, warna: warna, tinggi: 8),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_rp(terpakai)} dari ${_rp(batas)}',
                          style: TextStyle(
                            fontFamily: hurufAngka,
                            color: cs.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        lebih ? 'Lebih ${_rp(-sisa)}' : 'Sisa ${_rp(sisa)}',
                        style: TextStyle(
                          fontFamily: hurufAngka,
                          color: lebih
                              ? warnaKeluarDari(context)
                              : cs.onSurfaceVariant,
                          fontSize: 12,
                          fontWeight: lebih ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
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
