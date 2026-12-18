
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../utils/tema.dart';
import 'animasi.dart';

/// Kartu dompet bertumpuk (gaya Opsi B).
///
/// Geser kiri/kanan untuk berganti kartu. Kartu yang tampil di depan
/// sekaligus menjadi saringan daftar transaksi:
///   halaman 0          = Semua dompet
///   halaman 1..n       = dompet ke-1..n
///   halaman terakhir   = tombol Tambah dompet
/// Di atas kartu depan terlihat "lidah" warna dua kartu berikutnya.
class TumpukanDompet extends StatefulWidget {
  const TumpukanDompet({
    super.key,
    required this.daftar,
    required this.saldo,
    required this.foto,
    required this.terpilih,
    required this.onPilih,
    required this.onEdit,
    required this.onHapus,
    required this.onTambah,
  });

  final List<DompetItem> daftar;

  /// id dompet -> saldo
  final Map<int, int> saldo;
  final Map<int, Uint8List> foto;

  /// id dompet yang dipilih (null = semua)
  final int? terpilih;
  final ValueChanged<int?> onPilih;
  final ValueChanged<DompetItem> onEdit;
  final ValueChanged<DompetItem> onHapus;
  final VoidCallback onTambah;

  @override
  State<TumpukanDompet> createState() => _TumpukanDompetState();
}

class _TumpukanDompetState extends State<TumpukanDompet> {
  late final PageController _c;
  late double _hal;

  int get _n => widget.daftar.length;
  int get _jumlahHalaman => _n + 2;

  int _indeksDari(int? id) {
    if (id == null) return 0;
    final i = widget.daftar.indexWhere((d) => d.id == id);
    return i < 0 ? 0 : i + 1;
  }

  @override
  void initState() {
    super.initState();
    final awal = _indeksDari(widget.terpilih);
    _hal = awal.toDouble();
    _c = PageController(initialPage: awal);
    _c.addListener(() {
      final p = _c.page;
      if (p != null && (p - _hal).abs() > 0.001) setState(() => _hal = p);
    });
  }

  @override
  void didUpdateWidget(TumpukanDompet lama) {
    super.didUpdateWidget(lama);
    // Pilihan berubah dari luar (mis. kartu dihapus) -> geser ke kartunya
    if (lama.terpilih != widget.terpilih && _c.hasClients) {
      final target = _indeksDari(widget.terpilih);
      if (_c.page?.round() != target) {
        _c.animateToPage(
          target,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _gantiHalaman(int i) {
    HapticFeedback.selectionClick();
    if (i == 0) {
      widget.onPilih(null);
    } else if (i <= _n) {
      widget.onPilih(widget.daftar[i - 1].id);
    }
    // Halaman "Tambah dompet": saringan tidak diubah
  }

  Color? _warnaLidah(int i, ColorScheme cs) {
    if (i >= _jumlahHalaman) return null;
    if (i == 0) return cs.primary;
    if (i <= _n) return Color(widget.daftar[i - 1].warna);
    return cs.surfaceContainerHighest;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final saatIni = _hal.round().clamp(0, _jumlahHalaman - 1);
    final totalSemua = widget.saldo.values.fold<int>(0, (a, b) => a + b);

    return Column(
      children: [
        SizedBox(
          height: 206,
          child: Stack(
            children: [
              _Lidah(warna: _warnaLidah(saatIni + 2, cs), sisi: 26, atas: 0),
              _Lidah(warna: _warnaLidah(saatIni + 1, cs), sisi: 13, atas: 11),
              Positioned.fill(
                top: 22,
                child: PageView.builder(
                  controller: _c,
                  itemCount: _jumlahHalaman,
                  onPageChanged: _gantiHalaman,
                  itemBuilder: (context, i) {
                    // Kartu yang sedang digeser keluar mengecil & memudar
                    final jarak = (i - _hal).abs().clamp(0.0, 1.0);
                    return Transform.scale(
                      scale: 1 - jarak * 0.08,
                      child: Opacity(
                        opacity: (1 - jarak * 0.6).clamp(0.0, 1.0),
                        child: _kartu(i, totalSemua, cs),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Titik penanda halaman
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _jumlahHalaman; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == saatIni ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == saatIni ? cs.primary : cs.outline,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _kartu(int i, int totalSemua, ColorScheme cs) {
    if (i == 0) {
      return _KartuB(
        ikon: Icons.apps_rounded,
        warnaIkon: cs.primary,
        judul: 'Semua dompet',
        sub: '$_n kartu · geser untuk memilih',
        label: 'TOTAL SALDO',
        saldo: totalSemua,
      );
    }
    if (i <= _n) {
      final d = widget.daftar[i - 1];
      final jenis = labelJenis(d.jenis);
      return _KartuB(
        ikon: ikonDompetDari(d.ikon),
        warnaIkon: Color(d.warna),
        judul: d.nama,
        sub: d.keterangan.isEmpty
            ? '$jenis · $i dari $_n'
            : '$jenis · ${d.keterangan}',
        label: 'SALDO',
        saldo: widget.saldo[d.id] ?? 0,
        foto: widget.foto[d.id],
        onTap: () => widget.onEdit(d),
        onEdit: () => widget.onEdit(d),
        onLongPress: () {
          HapticFeedback.mediumImpact();
          widget.onHapus(d);
        },
      );
    }
    return _KartuTambah(onTap: widget.onTambah);
  }
}

// ------------------------------------------------------------

/// Lidah warna kartu berikutnya yang mengintip di atas kartu depan.
class _Lidah extends StatelessWidget {
  const _Lidah({required this.warna, required this.sisi, required this.atas});

  final Color? warna;
  final double sisi;
  final double atas;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: sisi,
      right: sisi,
      top: atas,
      height: 40,
      child: AnimatedOpacity(
        opacity: warna == null ? 0 : 1,
        duration: const Duration(milliseconds: 250),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: warna ?? Colors.transparent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
      ),
    );
  }
}

String _rp(int v) =>
    v < 0 ? '-Rp${angkaRibuan(-v)}' : 'Rp${angkaRibuan(v)}';

class _KartuB extends StatelessWidget {
  const _KartuB({
    required this.ikon,
    required this.warnaIkon,
    required this.judul,
    required this.sub,
    required this.label,
    required this.saldo,
    this.foto,
    this.onTap,
    this.onEdit,
    this.onLongPress,
  });

  final IconData ikon;
  final Color warnaIkon;
  final String judul;
  final String sub;
  final String label;
  final int saldo;
  final Uint8List? foto;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final f = foto;
    final adaFoto = f != null;
    final teks = adaFoto ? Colors.white : cs.onSurface;
    final teks2 = adaFoto ? Colors.white.withValues(alpha: 0.78) : cs.onSurfaceVariant;
    final diAtasIkon =
        warnaIkon.computeLuminance() > 0.4 ? Colors.black : Colors.white;

    return Tekan(
      skala: 0.97,
      child: Material(
        color: gelap ? const Color(0xFF111111) : cs.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(
            color: gelap ? const Color(0xFF2A2A2A) : cs.outlineVariant,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (f != null) ...[
              Image(image: MemoryImage(f), fit: BoxFit.cover, gaplessPlayback: true),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.70),
                    ],
                  ),
                ),
              ),
            ] else
              // Cahaya lembut warna dompet di pojok kanan atas
              Positioned(
                right: -50,
                top: -70,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        warnaIkon.withValues(alpha: 0.30),
                        warnaIkon.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: warnaIkon,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(ikon, color: diAtasIkon, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  judul.isEmpty ? 'Nama dompet' : judul,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: teks,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  sub,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: teks2, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          if (onEdit != null)
                            IconButton(
                              onPressed: onEdit,
                              tooltip: 'Ubah dompet',
                              icon: Icon(Icons.edit_rounded, color: teks2, size: 20),
                            )
                          else
                            const SizedBox(width: 10),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                color: teks2,
                                fontSize: 11.5,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            AngkaBerjalan(
                              nilai: saldo,
                              format: _rp,
                              style: TextStyle(
                                fontFamily: hurufAngka,
                                color: teks,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _KartuTambah extends StatelessWidget {
  const _KartuTambah({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tekan(
      skala: 0.97,
      child: Material(
        color: cs.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: cs.outline),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(Icons.add_card_rounded, color: cs.onPrimary),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tambah dompet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'Kartu tunai, bank, atau e-wallet',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
