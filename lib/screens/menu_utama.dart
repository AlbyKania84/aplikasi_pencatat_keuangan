import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../utils/ikon.dart';
import '../widgets/animasi.dart';
import 'backup_restore.dart';
import 'export_excel_sheet.dart';
import 'kelola_kategori.dart';
import 'pengaturan_tema.dart';
import 'selamat_datang.dart';
import 'tentang_aplikasi.dart';

/// Ukuran tombol titik tiga di Beranda. Tombol tutup menu memakai ukuran dan
/// posisi yang sama, jadi muncul tepat di atasnya.
const double ukuranTombolMenu = 44;
const double tinggiHeaderBeranda = 100;
const double jarakKananMenu = 16;

/// Menu titik tiga di kanan atas Beranda (termasuk ekspor spreadsheet).
/// Kapsul-kapsul terpisah meluncur masuk dari kanan satu per satu (yang paling
/// dekat tombol duluan), di atas latar yang meredup. Ketuk di luar kapsul atau
/// tombol kembali untuk menutup.
void bukaMenuUtama(BuildContext context, {int? dompetAwal}) {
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
            ikon: Icons.table_view_rounded,
            label: 'Ekspor spreadsheet',
            onTap: () => jalankan(
              () => tampilkanExportExcel(context, dompetAwal: dompetAwal),
            ),
          ),
          _ItemKapsul(
            ikon: Icons.palette_rounded,
            label: 'Tampilan & tema',
            jedaAtas: true,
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

/// Tumpukan kapsul menu di pojok kanan atas, tepat di bawah tombol titik tiga.
/// Tiap kapsul meluncur dari luar layar sebelah kanan sambil memudar masuk,
/// bergantian dari atas ke bawah. Saat ditutup, gerakannya dibalik.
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
    final aman = MediaQuery.paddingOf(context);
    final kurangi = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final n = item.length + 1; // + tombol tutup

    // Urutan animasi: 0 = paling atas (paling dekat tombol titik tiga).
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

    final anak = <Widget>[
      animasikan(_TombolTutup(onTap: onTutup), 0),
      const SizedBox(height: 14),
    ];
    for (var i = 0; i < item.length; i++) {
      final it = item[i];
      if (i > 0) anak.add(SizedBox(height: it.jedaAtas ? 18 : 10));
      anak.add(animasikan(_Kapsul(item: it), i + 1));
    }

    // Bisa digulir di layar pendek. Area kosong di dalam gulungan ikut
    // menutup menu, sama seperti latar di luarnya.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTutup,
      child: Align(
        alignment: Alignment.topRight,
        child: SingleChildScrollView(
          clipBehavior: Clip.none,
          padding: EdgeInsets.fromLTRB(
            24,
            aman.top + (tinggiHeaderBeranda - ukuranTombolMenu) / 2,
            jarakKananMenu,
            24 + aman.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: anak,
          ),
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

/// Tombol bulat "X" di paling atas, sejajar kanan dengan kapsul.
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
            width: ukuranTombolMenu,
            height: ukuranTombolMenu,
            child: Tooltip(
              message: 'Tutup menu',
              child: Icon(Icons.close_rounded, size: 22, color: cs.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

String? _hurufMenu(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium?.fontFamily;
