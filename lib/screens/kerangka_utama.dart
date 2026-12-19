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

  /// Menu "..." : kapsul-kapsul terpisah yang meluncur masuk dari kanan
  /// satu per satu (yang paling dekat tombol Menu duluan), di atas latar
  /// yang meredup. Ketuk di luar kapsul atau tombol kembali untuk menutup.
  void _bukaMenu() {
    HapticFeedback.selectionClick();
    final gelap = Theme.of(context).brightness == Brightness.dark;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup menu',
      barrierColor: Colors.black.withValues(alpha: gelap ? 0.6 : 0.32),
      transitionDuration: const Duration(milliseconds: 480),
      pageBuilder: (ctx, animasi, _) {
        void buka(Widget halaman) {
          Navigator.pop(ctx);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => halaman),
          );
        }

        void jalankan(VoidCallback aksi) {
          Navigator.pop(ctx);
          aksi();
        }

        return _MenuKapsul(
          animasi: animasi,
          onTutup: () => Navigator.pop(ctx),
          item: [
            _ItemKapsul(
              ikon: Icons.palette_rounded,
              label: 'Tampilan & tema',
              onTap: () => buka(const PengaturanTema()),
            ),
            _ItemKapsul(
              ikon: Icons.category_rounded,
              label: 'Kelola kategori',
              onTap: () => buka(const KelolaKategori()),
            ),
            _ItemKapsul(
              ikon: Icons.backup_rounded,
              label: 'Cadangkan & pulihkan',
              onTap: () => buka(const BackupRestore()),
            ),
            _ItemKapsul(
              ikon: Icons.menu_book_rounded,
              label: 'Petunjuk penggunaan',
              onTap: () => jalankan(() => tampilkanPetunjuk(context)),
            ),
            _ItemKapsul(
              ikon: Icons.favorite_rounded,
              label: 'Dukung / donasi',
              jedaAtas: true,
              onTap: () => jalankan(() => tampilkanDukungan(context)),
            ),
            _ItemKapsul(
              ikon: Icons.info_rounded,
              label: 'Tentang aplikasi',
              onTap: () => buka(const TentangAplikasi()),
            ),
          ],
        );
      },
      // Animasi diatur per kapsul di _MenuKapsul
      transitionBuilder: (_, _, _, child) => child,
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

// ------------------------------------------------------------
// MENU KAPSUL
// ------------------------------------------------------------

class _ItemKapsul {
  const _ItemKapsul({
    required this.ikon,
    required this.label,
    required this.onTap,
    this.jedaAtas = false,
  });

  final IconData ikon;
  final String label;
  final VoidCallback onTap;

  /// Beri jarak lebih lebar di atas kapsul ini (pemisah kelompok).
  final bool jedaAtas;
}

/// Tumpukan kapsul menu di pojok kanan bawah, tepat di atas menu bar.
/// Tiap kapsul meluncur dari luar layar sebelah kanan sambil memudar masuk,
/// bergantian dari bawah ke atas. Saat ditutup, gerakannya dibalik.
class _MenuKapsul extends StatelessWidget {
  const _MenuKapsul({
    required this.animasi,
    required this.item,
    required this.onTutup,
  });

  final Animation<double> animasi;
  final List<_ItemKapsul> item;
  final VoidCallback onTutup;

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.paddingOf(context).bottom;
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final n = item.length + 1; // + tombol tutup

    // Urutan animasi: 0 = paling bawah (paling dekat tombol Menu).
    Widget animasikan(Widget anak, int urutan) {
      if (kurangi) return FadeTransition(opacity: animasi, child: anak);
      const geser = 0.07; // jeda antar kapsul (bagian dari total durasi)
      final mulai = (urutan * geser).clamp(0.0, 1.0);
      final selesai = (mulai + 1 - (n - 1) * geser).clamp(mulai + 0.05, 1.0);
      final kurva = CurvedAnimation(
        parent: animasi,
        curve: Interval(mulai, selesai, curve: Curves.easeOutCubic),
        reverseCurve: Interval(mulai, selesai, curve: Curves.easeInCubic),
      );
      return FadeTransition(
        opacity: kurva,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.3, 0),
            end: Offset.zero,
          ).animate(kurva),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(kurva),
            alignment: Alignment.centerRight,
            child: anak,
          ),
        ),
      );
    }

    final anak = <Widget>[];
    for (var i = 0; i < item.length; i++) {
      final it = item[i];
      if (i > 0) anak.add(SizedBox(height: it.jedaAtas ? 18 : 10));
      anak.add(animasikan(_Kapsul(item: it), n - 1 - i));
    }
    anak.add(const SizedBox(height: 14));
    anak.add(animasikan(_TombolTutup(onTap: onTutup), 0));

    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          16,
          _NavBawah.jarakBawah + bawah + 6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: anak,
        ),
      ),
    );
  }
}

/// Satu kapsul menu: ikon dalam lingkaran kecil + nama menu.
class _Kapsul extends StatelessWidget {
  const _Kapsul({required this.item});
  final _ItemKapsul item;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final latar = gelap ? const Color(0xFF141414) : cs.surfaceContainerHigh;
    final garis = gelap ? const Color(0xFF2A2A2A) : cs.outlineVariant;

    return Tekan(
      skala: 0.94,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: gelap ? 0.5 : 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: latar,
          shape: StadiumBorder(side: BorderSide(color: garis)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              item.onTap();
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.ikon, size: 20, color: cs.primary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontFamily: _hurufMenu(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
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

/// Tombol bulat "X" di paling bawah, sejajar kanan dengan kapsul.
class _TombolTutup extends StatelessWidget {
  const _TombolTutup({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tekan(
      skala: 0.88,
      child: Material(
        color: cs.primary,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Tooltip(
              message: 'Tutup menu',
              child: Icon(Icons.close_rounded, size: 26, color: cs.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

String? _hurufMenu(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium?.fontFamily;
