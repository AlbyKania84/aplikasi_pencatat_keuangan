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
/// hitam di bawah dengan tombol Catat kotak membulat yang sedikit menonjol.
///
///  [Beranda] [Anggaran]  [ + ]  [Grafik] [Menu ...]
///
/// Pindah tab memakai efek pudar + geser halus; isi tiap tab tetap tersimpan
/// (posisi gulir tidak hilang).
class KerangkaUtama extends StatefulWidget {
  const KerangkaUtama({super.key});

  @override
  State<KerangkaUtama> createState() => _KerangkaUtamaState();
}

class _KerangkaUtamaState extends State<KerangkaUtama> {
  // 0 = Beranda, 1 = Anggaran, 2 = Grafik
  int _tab = 0;

  static const List<Widget> _halaman = [
    DaftarTransaksi(),
    HalamanAnggaran(),
    GrafikBulanan(),
  ];

  void _pilihTab(int i) {
    if (i == _tab) return;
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
        body: Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < _halaman.length; i++)
              _LapisanTab(
                aktif: _tab == i,
                arah: (i - _tab).sign.toDouble(),
                child: _halaman[i],
              ),
          ],
        ),
        bottomNavigationBar: _NavBawah(
          tab: _tab,
          onPilih: _pilihTab,
          onCatat: _catat,
          onMenu: _bukaMenu,
        ),
      ),
    );
  }
}

/// Satu tab. Tab yang tidak aktif memudar dan bergeser sedikit ke arah
/// letaknya (kiri/kanan), lalu dibekukan supaya tidak memakan baterai.
class _LapisanTab extends StatelessWidget {
  const _LapisanTab({
    required this.aktif,
    required this.arah,
    required this.child,
  });

  final bool aktif;
  final double arah;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final durasi =
        kurangi ? Duration.zero : const Duration(milliseconds: 280);
    return AnimatedSlide(
      offset: aktif ? Offset.zero : Offset(0.05 * arah, 0),
      duration: durasi,
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: aktif ? 1 : 0,
        duration: durasi,
        curve: aktif ? Curves.easeOut : Curves.easeIn,
        child: IgnorePointer(
          ignoring: !aktif,
          child: ExcludeSemantics(
            excluding: !aktif,
            child: TickerMode(enabled: aktif, child: child),
          ),
        ),
      ),
    );
  }
}

class _NavBawah extends StatelessWidget {
  const _NavBawah({
    required this.tab,
    required this.onPilih,
    required this.onCatat,
    required this.onMenu,
  });

  final int tab;
  final ValueChanged<int> onPilih;
  final VoidCallback onCatat;
  final VoidCallback onMenu;

  static const double _tinggiBar = 74;
  static const double _tonjolan = 18; // seberapa tinggi tombol Catat menonjol

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bawah = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: _tinggiBar + _tonjolan + bawah,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _tinggiBar + bawah,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(top: BorderSide(color: cs.outlineVariant)),
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: bawah),
                child: Row(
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
                    const SizedBox(width: 76),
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
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(child: _TombolCatat(onTap: onCatat)),
          ),
        ],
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
      skala: 0.88,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withValues(alpha: gelap ? 0.35 : 0.25),
              blurRadius: 18,
              offset: const Offset(0, 4),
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
              child: Icon(Icons.add_rounded, size: 30, color: cs.onPrimary),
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
                  scale: aktif ? 1.12 : 1,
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
                const SizedBox(height: 4),
                // Garis kecil penanda tab aktif, melebar saat dipilih
                AnimatedContainer(
                  duration: durasi,
                  curve: Curves.easeOutCubic,
                  width: aktif ? 16 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(2),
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
