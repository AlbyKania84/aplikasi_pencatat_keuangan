import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../utils/tema.dart';
import '../widgets/animasi.dart';

// ------------------------------------------------------------
// Data sementara untuk grafik
// ------------------------------------------------------------

class _Bulan {
  _Bulan(this.awal);
  final DateTime awal; // tanggal 1 pada bulan tersebut
  int masuk = 0;
  int keluar = 0;
}

class _TotalKategori {
  _TotalKategori(this.nama, this.ikon);
  final String nama;
  final IconData ikon;
  int total = 0;
  int kali = 0;
}

/// 1.250.000 -> "1,3 jt", 350.000 -> "350 rb"
String _ringkas(int n) {
  String angka(double v) {
    var s = v.toStringAsFixed(1);
    if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
    return s.replaceAll('.', ',');
  }

  if (n >= 1000000000) return '${angka(n / 1000000000)} M';
  if (n >= 1000000) return '${angka(n / 1000000)} jt';
  if (n >= 1000) return '${(n / 1000).round()} rb';
  return '$n';
}

// ------------------------------------------------------------
// Layar
// ------------------------------------------------------------

class GrafikBulanan extends StatefulWidget {
  const GrafikBulanan({super.key, this.dompetAwal});

  /// Dompet yang langsung terpilih (null = semua dompet)
  final int? dompetAwal;

  @override
  State<GrafikBulanan> createState() => _GrafikBulananState();
}

class _GrafikBulananState extends State<GrafikBulanan> {
  final Stream<List<DompetItem>> _streamDompet = database.pantauDompet();
  final Stream<List<BarisTransaksi>> _streamTransaksi =
      database.pantauTransaksi();

  int? _dompetId;
  int _jumlahBulan = 6;
  DateTime? _terpilih; // bulan yang sedang dilihat rinciannya

  @override
  void initState() {
    super.initState();
    _dompetId = widget.dompetAwal;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grafik Bulanan')),
      body: StreamBuilder<List<DompetItem>>(
        stream: _streamDompet,
        builder: (context, snapDompet) {
          return StreamBuilder<List<BarisTransaksi>>(
            stream: _streamTransaksi,
            builder: (context, snapTransaksi) {
              if (!snapDompet.hasData || !snapTransaksi.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return _isi(snapDompet.data!, snapTransaksi.data!);
            },
          );
        },
      ),
    );
  }

  Widget _isi(List<DompetItem> daftarDompet, List<BarisTransaksi> semua) {
    final cs = Theme.of(context).colorScheme;

    // Dompet yang dipilih sudah dihapus -> kembali ke semua
    final dompetPilih =
        daftarDompet.any((d) => d.id == _dompetId) ? _dompetId : null;
    final data = dompetPilih == null
        ? semua
        : semua.where((b) => b.transaksi.dompetId == dompetPilih).toList();

    // ---------- Susun daftar bulan (yang terlama di kiri) ----------
    final kini = DateTime.now();
    final daftarBulan = <_Bulan>[
      for (var i = _jumlahBulan - 1; i >= 0; i--)
        _Bulan(DateTime(kini.year, kini.month - i, 1)),
    ];
    final indeks = <int, _Bulan>{
      for (final b in daftarBulan) b.awal.year * 12 + b.awal.month: b,
    };
    for (final b in data) {
      final t = b.transaksi;
      final bulan = indeks[t.tanggal.year * 12 + t.tanggal.month];
      if (bulan == null) continue;
      if (t.tipe == 'masuk') {
        bulan.masuk += t.jumlah;
      } else if (t.tipe == 'keluar') {
        bulan.keluar += t.jumlah;
      } else if (t.tipe == 'transfer') {
        // Nominal transfer BUKAN pemasukan/pengeluaran. Hanya biaya admin
        // yang dihitung sebagai pengeluaran (di kartu asal).
        bulan.keluar += t.biayaAdmin;
      }
    }

    // Bulan yang dipilih (bawaan: bulan ini)
    var pilih = daftarBulan.last;
    for (final b in daftarBulan) {
      if (b.awal == _terpilih) pilih = b;
    }

    // Nilai tertinggi, untuk skala tinggi batang
    var maks = 1;
    for (final b in daftarBulan) {
      if (b.masuk > maks) maks = b.masuk;
      if (b.keluar > maks) maks = b.keluar;
    }

    // ---------- Pengeluaran per kategori pada bulan terpilih ----------
    final perKategori = <int, _TotalKategori>{};
    var totalKeluar = 0;
    for (final b in data) {
      final t = b.transaksi;
      if (t.tanggal.year != pilih.awal.year ||
          t.tanggal.month != pilih.awal.month) {
        continue;
      }
      if (t.tipe == 'keluar') {
        final k = perKategori.putIfAbsent(
          t.kategoriId ?? -2,
          () => _TotalKategori(
            b.kategori?.nama ?? 'Tanpa kategori',
            ikonKategoriDari(b.kategori?.ikon ?? 5),
          ),
        );
        k.total += t.jumlah;
        k.kali += 1;
        totalKeluar += t.jumlah;
      } else if (t.tipe == 'transfer' && t.biayaAdmin > 0) {
        // Hanya biaya admin transfer yang dihitung sebagai pengeluaran
        final k = perKategori.putIfAbsent(
          -1,
          () => _TotalKategori('Biaya transfer', Icons.swap_horiz_rounded),
        );
        k.total += t.biayaAdmin;
        k.kali += 1;
        totalKeluar += t.biayaAdmin;
      }
    }
    final urutKategori = perKategori.values.toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    final selisih = pilih.masuk - pilih.keluar;
    final namaBulan = DateFormat('MMMM y', 'id_ID').format(pilih.awal);
    final lebarBatang = _jumlahBulan <= 6 ? 12.0 : 7.0;
    final warnaKeluar = warnaKeluarDari(context);
    // Saat dompet / rentang bulan berganti, batang tumbuh ulang
    final kunciGrafik = '${dompetPilih ?? 'semua'}-$_jumlahBulan';
    final kunciRincian = '$kunciGrafik-${pilih.awal.millisecondsSinceEpoch}';

    return ListView(
      // bawah: ruang untuk menu bawah yang mengambang
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        32 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        // ---------- PILIH DOMPET ----------
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              ChoiceChip(
                avatar: Icon(
                  Icons.apps_rounded,
                  size: 18,
                  color: dompetPilih == null ? cs.onPrimary : cs.primary,
                ),
                label: const Text('Semua dompet'),
                selected: dompetPilih == null,
                onSelected: (_) => setState(() => _dompetId = null),
              ),
              for (final d in daftarDompet) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Color(d.warna),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      ikonDompetDari(d.ikon),
                      size: 11,
                      color: Color(d.warna).computeLuminance() > 0.4
                          ? Colors.black
                          : Colors.white,
                    ),
                  ),
                  label: Text(d.nama),
                  selected: dompetPilih == d.id,
                  onSelected: (_) => setState(() => _dompetId = d.id),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---------- 6 / 12 BULAN ----------
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 6, label: Text('6 bulan')),
            ButtonSegment(value: 12, label: Text('12 bulan')),
          ],
          selected: {_jumlahBulan},
          onSelectionChanged: (s) => setState(() => _jumlahBulan = s.first),
        ),
        const SizedBox(height: 16),

        // ---------- GRAFIK BATANG ----------
        Container(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
          decoration: BoxDecoration(
            color: latarKartuDari(context),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    _legenda(cs.primary, 'Masuk'),
                    const SizedBox(width: 16),
                    _legenda(warnaKeluar, 'Keluar'),
                    const Spacer(),
                    Text(
                      'Skala ${_ringkas(maks)}',
                      style: TextStyle(
                        fontFamily: hurufAngka,
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 210,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < daftarBulan.length; i++)
                      Expanded(
                        child: _kolomBulan(
                          daftarBulan[i],
                          maks,
                          lebarBatang,
                          daftarBulan[i].awal == pilih.awal,
                          warnaKeluar,
                          i,
                          kunciGrafik,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Ketuk sebuah bulan untuk melihat rinciannya. Transfer antar kartu '
            'tidak dihitung (hanya biaya admin transfer yang masuk pengeluaran).',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
          ),
        ),
        const SizedBox(height: 22),

        // ---------- RINGKASAN BULAN TERPILIH ----------
        AnimatedSwitcher(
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
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [...previous, ?current],
          ),
          child: Text(
            namaBulan,
            key: ValueKey(namaBulan),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _kotak(
                '↙ Masuk',
                pilih.masuk,
                '+',
                cs.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _kotak(
                '↗ Keluar',
                pilih.keluar,
                '−',
                warnaKeluar,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _kotak(
          selisih >= 0 ? 'Selisih (surplus)' : 'Selisih (defisit)',
          selisih.abs(),
          selisih >= 0 ? '+' : '−',
          selisih >= 0 ? cs.primary : warnaKeluar,
          besar: true,
        ),
        const SizedBox(height: 26),

        // ---------- PENGELUARAN PER KATEGORI ----------
        Text(
          'PENGELUARAN PER KATEGORI',
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (urutKategori.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Belum ada pengeluaran pada bulan ini.',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          )
        else
          for (var i = 0; i < urutKategori.length; i++)
            MunculBertahap(
              key: ValueKey('kat-$kunciRincian-${urutKategori[i].nama}'),
              urutan: i,
              child: _barisKategori(urutKategori[i], totalKeluar),
            ),
      ],
    );
  }

  // ------------------------------------------------------------
  // Potongan tampilan
  // ------------------------------------------------------------

  Widget _legenda(Color warna, String teks) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(teks, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  /// Satu bulan = sepasang batang (masuk + keluar) dan labelnya
  Widget _kolomBulan(
    _Bulan b,
    int maks,
    double lebar,
    bool dipilih,
    Color warnaKeluar,
    int urutan,
    String kunciGrafik,
  ) {
    final cs = Theme.of(context).colorScheme;
    final label = DateFormat('MMM', 'id_ID').format(b.awal);
    final tahun = (b.awal.year % 100).toString().padLeft(2, '0');

    return Tekan(
      skala: 0.92,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _terpilih = b.awal),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: dipilih
                ? cs.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dipilih
                  ? cs.primary.withValues(alpha: 0.5)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _batang(b.masuk / maks, cs.primary, lebar, urutan,
                        'm-$kunciGrafik'),
                    const SizedBox(width: 3),
                    _batang(b.keluar / maks, warnaKeluar, lebar, urutan,
                        'k-$kunciGrafik'),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: _jumlahBulan <= 6 ? 12 : 10,
                  fontWeight: dipilih ? FontWeight.w700 : FontWeight.w500,
                  color: dipilih ? cs.primary : cs.onSurface,
                ),
              ),
              Text(
                tahun,
                style: TextStyle(fontSize: 9, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _batang(
    double bagian,
    Color warna,
    double lebar,
    int urutan,
    String kunci,
  ) {
    // Nilai kecil tetap dibuat terlihat (minimal 2%), nilai 0 = tidak ada batang
    final tinggi = bagian <= 0 ? 0.0 : (bagian < 0.02 ? 0.02 : bagian);
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox(
      width: lebar,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('$kunci-$urutan'),
        tween: Tween(begin: 0, end: tinggi),
        duration: kurangi
            ? Duration.zero
            : Duration(milliseconds: 550 + urutan * 50),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: v.clamp(0.0, 1.0),
            widthFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                color: warna,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                  bottom: Radius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kotak(
    String judul,
    int nilai,
    String tanda,
    Color warna, {
    bool besar = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
          ),
          const SizedBox(height: 2),
          AngkaBerjalan(
            nilai: nilai,
            format: (v) => '$tanda${angkaRibuan(v)}',
            style: TextStyle(
              fontFamily: hurufAngka,
              color: warna,
              fontWeight: FontWeight.w700,
              fontSize: besar ? 22 : 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisKategori(_TotalKategori k, int totalKeluar) {
    final cs = Theme.of(context).colorScheme;
    final bagian = totalKeluar == 0 ? 0.0 : k.total / totalKeluar;
    final persen = (bagian * 100).round();
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: cs.outline.withValues(alpha: 0.6)),
            ),
            child: Icon(k.ikon, size: 20, color: warnaKeluarDari(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        k.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      angkaRibuan(k.total),
                      style: const TextStyle(
                        fontFamily: hurufAngka,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: bagian),
                    duration: kurangi
                        ? Duration.zero
                        : const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      backgroundColor: cs.surfaceContainerHighest,
                      color: cs.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$persen%  ·  ${k.kali} transaksi',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
