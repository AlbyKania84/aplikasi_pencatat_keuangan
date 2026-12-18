import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import 'anggaran.dart';
import 'backup_restore.dart';
import 'daftar_transaksi.dart';
import 'form_transaksi.dart';
import 'grafik_bulanan.dart';
import 'kelola_kategori.dart';
import 'pengaturan_tema.dart';
import 'selamat_datang.dart';
import 'tentang_aplikasi.dart';
import '../utils/ikon.dart';
import '../widgets/animasi.dart';

/// Kerangka utama aplikasi (gaya Opsi B): isi halaman di atas, menu bar
/// kapsul mengambang di bawah dengan tombol Catat di tengah.
///
///  [Beranda] [Anggaran]  [ + ]  [Grafik] [Menu ...]
///
/// Beranda, Anggaran, dan Grafik bisa digeser kiri/kanan. Isi tiap halaman
/// tetap tersimpan (posisi gulir tidak hilang).
class KerangkaUtama extends StatefulWidget {
  const KerangkaUtama({super.key});

  @override
  State<KerangkaUtama> createState() => _KerangkaUtamaState();
}

class _KerangkaUtamaState extends State<KerangkaUtama> {
  // 0 = Beranda, 1 = Anggaran, 2 = Grafik
  int _tab = 0;

  // Halaman bisa digeser kiri/kanan; tombol di menu bawah juga memakai ini
  final PageController _halamanC = PageController();

  // true saat halaman sedang digeser otomatis karena tombol menu ditekan,
  // supaya halaman yang dilewati (mis. Anggaran saat Beranda -> Grafik)
  // tidak sempat dianggap terpilih.
  bool _geserOtomatis = false;

  @override
  void dispose() {
    _halamanC.dispose();
    super.dispose();
  }

  static const List<Widget> _halaman = [
    DaftarTransaksi(),
    HalamanAnggaran(),
    GrafikBulanan(),
  ];

  Future<void> _pilihTab(int i) async {
    if (i == _tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
    if (!_halamanC.hasClients) return;
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (kurangi) {
      _halamanC.jumpToPage(i);
      return;
    }
    _geserOtomatis = true;
    await _halamanC.animateToPage(
      i,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
    _geserOtomatis = false;
  }

  /// Dipanggil saat halaman digeser dengan jari.
  void _halamanBerganti(int i) {
    if (_geserOtomatis || i == _tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
  }

  void _catat() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        // dompet yang sedang dipilih di Beranda langsung terpilih di form
        builder: (_) => FormTransaksi(dompetAwal: dompetAktif.value),
      ),
    );
  }

  void _bukaMenu() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        void buka(Widget halaman) {
          Navigator.pop(ctx);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => halaman),
          );
        }

        // Isi menu muncul bertahap dari bawah
        var n = 0;
        Widget baris(Widget w) => MunculBertahap(urutan: n++, child: w);

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              baris(ListTile(
                leading: const Icon(Icons.palette_rounded),
                title: const Text('Tampilan & tema'),
                onTap: () => buka(const PengaturanTema()),
              )),
              baris(ListTile(
                leading: const Icon(Icons.category_rounded),
                title: const Text('Kelola kategori'),
                onTap: () => buka(const KelolaKategori()),
              )),
              baris(ListTile(
                leading: const Icon(Icons.backup_rounded),
                title: const Text('Cadangkan & pulihkan'),
                onTap: () => buka(const BackupRestore()),
              )),
              baris(ListTile(
                leading: const Icon(Icons.menu_book_rounded),
                title: const Text('Petunjuk penggunaan'),
                onTap: () {
                  Navigator.pop(ctx);
                  tampilkanPetunjuk(context);
                },
              )),
              const Divider(height: 8),
              baris(ListTile(
                leading: const Icon(Icons.favorite_rounded),
                title: const Text('Dukung / donasi'),
                onTap: () {
                  Navigator.pop(ctx);
                  tampilkanDukungan(context);
                },
              )),
              baris(ListTile(
                leading: const Icon(Icons.info_rounded),
                title: const Text('Tentang aplikasi'),
                onTap: () => buka(const TentangAplikasi()),
              )),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol kembali di halaman selain Beranda -> pulang ke Beranda dulu
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pilihTab(0);
      },
      child: Scaffold(
        // Isi halaman tetap terlihat (tergulir) di belakang menu mengambang
        extendBody: true,
        body: PageView(
          controller: _halamanC,
          onPageChanged: _halamanBerganti,
          children: [
            for (var i = 0; i < _halaman.length; i++)
              _HalamanGeser(
                controller: _halamanC,
                indeks: i,
                child: _halaman[i],
              ),
          ],
        ),
        bottomNavigationBar: _NavBawah(
          tab: _tab,
          halaman: _halamanC,
          onPilih: _pilihTab,
          onCatat: _catat,
          onMenu: _bukaMenu,
        ),
      ),
    );
  }
}

/// Satu halaman di dalam PageView.
///  - Isinya tetap disimpan saat digeser pergi (posisi gulir tidak hilang).
///  - Saat digeser, halaman yang keluar sedikit mengecil dan memudar,
///    jadi perpindahannya terasa berlapis, bukan sekadar bergeser.
class _HalamanGeser extends StatefulWidget {
  const _HalamanGeser({
    required this.controller,
    required this.indeks,
    required this.child,
  });

  final PageController controller;
  final int indeks;
  final Widget child;

  @override
  State<_HalamanGeser> createState() => _HalamanGeserState();
}

class _HalamanGeserState extends State<_HalamanGeser>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (kurangi) return widget.child;

    return AnimatedBuilder(
      animation: widget.controller,
      child: widget.child,
      builder: (context, child) {
        final c = widget.controller;
        var posisi = widget.indeks.toDouble();
        if (c.hasClients && c.position.haveDimensions) {
          posisi = c.page ?? posisi;
        }
        final jarak = (widget.indeks - posisi).abs().clamp(0.0, 1.0);
        return Opacity(
          opacity: 1 - jarak * 0.35,
          child: Transform.scale(scale: 1 - jarak * 0.05, child: child),
        );
      },
    );
  }
}

/// Menu bar bawah berbentuk kapsul yang mengambang di atas isi halaman.
/// Latarnya agak tembus pandang dengan efek blur, dan ada "pil" penanda
/// tab aktif yang meluncur halus saat tab berganti.
class _NavBawah extends StatelessWidget {
  const _NavBawah({
    required this.tab,
    required this.halaman,
    required this.onPilih,
    required this.onCatat,
    required this.onMenu,
  });

  final int tab;
  final PageController halaman;
  final ValueChanged<int> onPilih;
  final VoidCallback onCatat;
  final VoidCallback onMenu;

  static const double tinggi = 68;
  static const double jarakBawah = 12;

  /// Posisi halaman (boleh pecahan saat sedang digeser) -> posisi slot.
  /// Halaman 0, 1, 2 ada di slot 0, 1, 3 (slot 2 = tombol Catat), jadi
  /// dari halaman 1 ke 2 pil melompati tombol Catat.
  double _slotDari(double p) => p <= 1 ? p : 1 + (p - 1) * 2;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final bawah = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, jarakBawah + bawah),
      child: Container(
        height: tinggi,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tinggi / 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: gelap ? 0.6 : 0.14),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(tinggi / 2),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: (gelap ? const Color(0xFF141414) : cs.surfaceContainerHigh)
                    .withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(tinggi / 2),
                border: Border.all(
                  color: gelap ? const Color(0xFF2A2A2A) : cs.outlineVariant,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, batas) {
                  final lebarSlot = batas.maxWidth / 5;
                  return Stack(
                    children: [
                      // Pil penanda tab aktif: ikut bergerak bersama jari
                      // saat halaman digeser
                      AnimatedBuilder(
                        animation: halaman,
                        builder: (context, _) {
                          var p = tab.toDouble();
                          if (halaman.hasClients &&
                              halaman.position.haveDimensions) {
                            p = halaman.page ?? p;
                          }
                          return Positioned(
                            left: _slotDari(p) * lebarSlot + 6,
                            top: 8,
                            width: lebarSlot - 12,
                            height: tinggi - 18,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: cs.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          );
                        },
                      ),
                      Row(
                        children: [
                          _ItemNav(
                            label: 'Beranda',
                            ikon: Icons.home_outlined,
                            ikonAktif: Icons.home_rounded,
                            aktif: tab == 0,
                            onTap: () => onPilih(0),
                          ),
                          _ItemNav(
                            label: 'Anggaran',
                            ikon: Icons.donut_large_rounded,
                            ikonAktif: Icons.donut_large_rounded,
                            aktif: tab == 1,
                            onTap: () => onPilih(1),
                          ),
                          Expanded(
                            child: Center(child: _TombolCatat(onTap: onCatat)),
                          ),
                          _ItemNav(
                            label: 'Grafik',
                            ikon: Icons.bar_chart_outlined,
                            ikonAktif: Icons.bar_chart_rounded,
                            aktif: tab == 2,
                            onTap: () => onPilih(2),
                          ),
                          _ItemNav(
                            label: 'Menu',
                            ikon: Icons.more_horiz_rounded,
                            ikonAktif: Icons.more_horiz_rounded,
                            aktif: false,
                            onTap: onMenu,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TombolCatat extends StatelessWidget {
  const _TombolCatat({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Tekan(
      skala: 0.86,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withValues(alpha: gelap ? 0.40 : 0.28),
              blurRadius: 16,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: cs.primary,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Tooltip(
              message: 'Catat transaksi',
              child: Icon(Icons.add_rounded, size: 28, color: cs.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemNav extends StatelessWidget {
  const _ItemNav({
    required this.label,
    required this.ikon,
    required this.ikonAktif,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final warna = aktif ? cs.primary : cs.onSurfaceVariant;
    const durasi = Duration(milliseconds: 260);

    return Expanded(
      child: Tekan(
        skala: 0.9,
        child: InkResponse(
          onTap: onTap,
          radius: 34,
          child: Semantics(
            selected: aktif,
            button: true,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: aktif ? 1.1 : 1,
                  duration: durasi,
                  curve: Curves.easeOutBack,
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: warna),
                    duration: durasi,
                    builder: (context, c, _) => Icon(
                      aktif ? ikonAktif : ikon,
                      color: c,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: durasi,
                  style: TextStyle(
                    fontFamily: Theme.of(context).textTheme.bodySmall?.fontFamily,
                    fontSize: 11.5,
                    color: warna,
                    fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
