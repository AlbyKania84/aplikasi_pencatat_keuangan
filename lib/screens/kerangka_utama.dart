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

/// Kerangka utama aplikasi: isi halaman di atas, menu bar di bawah.
///
///  [Beranda] [Anggaran]  ( + Catat )  [Grafik] [Menu ...]
///
/// Tombol Catat di tengah membuka form transaksi. Tombol Menu (titik tiga)
/// membuka daftar menu lainnya dan tidak berpindah halaman.
class KerangkaUtama extends StatefulWidget {
  const KerangkaUtama({super.key});

  @override
  State<KerangkaUtama> createState() => _KerangkaUtamaState();
}

class _KerangkaUtamaState extends State<KerangkaUtama> {
  // 0 = Beranda, 1 = Anggaran, 2 = Grafik
  int _tab = 0;

  void _catat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        // dompet yang sedang dipilih di Beranda langsung terpilih di form
        builder: (_) => FormTransaksi(dompetAwal: dompetAktif.value),
      ),
    );
  }

  void _bukaMenu() {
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

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.palette_rounded),
                title: const Text('Tampilan & tema'),
                onTap: () => buka(const PengaturanTema()),
              ),
              ListTile(
                leading: const Icon(Icons.category_rounded),
                title: const Text('Kelola kategori'),
                onTap: () => buka(const KelolaKategori()),
              ),
              ListTile(
                leading: const Icon(Icons.backup_rounded),
                title: const Text('Cadangkan & pulihkan'),
                onTap: () => buka(const BackupRestore()),
              ),
              ListTile(
                leading: const Icon(Icons.menu_book_rounded),
                title: const Text('Petunjuk penggunaan'),
                onTap: () {
                  Navigator.pop(ctx);
                  tampilkanPetunjuk(context);
                },
              ),
              const Divider(height: 8),
              ListTile(
                leading: const Icon(Icons.favorite_rounded),
                title: const Text('Dukung / donasi'),
                onTap: () {
                  Navigator.pop(ctx);
                  tampilkanDukungan(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_rounded),
                title: const Text('Tentang aplikasi'),
                onTap: () => buka(const TentangAplikasi()),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return PopScope(
      // Tombol kembali di halaman selain Beranda -> pulang ke Beranda dulu
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: const [
            DaftarTransaksi(),
            HalamanAnggaran(),
            GrafikBulanan(),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          onPressed: _catat,
          tooltip: 'Catat transaksi',
          shape: const CircleBorder(),
          child: const Icon(Icons.add_rounded, size: 30),
        ),
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          height: 68,
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              _ItemNav(
                label: 'Beranda',
                ikon: Icons.home_outlined,
                ikonAktif: Icons.home_rounded,
                aktif: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              _ItemNav(
                label: 'Anggaran',
                ikon: Icons.account_balance_wallet_outlined,
                ikonAktif: Icons.account_balance_wallet_rounded,
                aktif: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
              // Ruang untuk tombol Catat di tengah
              SizedBox(
                width: 84,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Catat',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),
              ),
              _ItemNav(
                label: 'Grafik',
                ikon: Icons.bar_chart_outlined,
                ikonAktif: Icons.bar_chart_rounded,
                aktif: _tab == 2,
                onTap: () => setState(() => _tab = 2),
              ),
              _ItemNav(
                label: 'Menu',
                ikon: Icons.more_horiz_rounded,
                ikonAktif: Icons.more_horiz_rounded,
                aktif: false,
                onTap: _bukaMenu,
              ),
            ],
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

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(aktif ? ikonAktif : ikon, color: warna, size: 26),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: warna,
                fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
