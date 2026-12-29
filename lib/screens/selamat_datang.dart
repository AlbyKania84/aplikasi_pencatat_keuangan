import 'package:material_ui/material_ui.dart' hide Icon;

import '../utils/ikon.dart';
import '../utils/pengaturan.dart';
import '../utils/profil.dart';

const _namaApp = 'Catatan Keuangan';

/// Membuka ulang petunjuk penggunaan dari mana saja (dipakai di Menu).
void tampilkanPetunjuk(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (ctx) => LayarSambutan(onSelesai: () => Navigator.of(ctx).pop()),
    ),
  );
}

/// Pintu masuk aplikasi: pengguna baru melihat sambutan dulu,
/// pengguna lama langsung masuk ke halaman utama.
class GerbangSambutan extends StatefulWidget {
  const GerbangSambutan({
    super.key,
    required this.sudahLihat,
    required this.utama,
  });

  /// true kalau sambutan sudah pernah dilihat
  final bool sudahLihat;

  /// halaman utama aplikasi (KerangkaUtama)
  final Widget utama;

  @override
  State<GerbangSambutan> createState() => _GerbangSambutanState();
}

class _GerbangSambutanState extends State<GerbangSambutan> {
  late bool _sudah;

  @override
  void initState() {
    super.initState();
    _sudah = widget.sudahLihat;
  }

  Future<void> _selesai() async {
    await tandaiSambutanSelesai();
    if (!mounted) return;
    setState(() => _sudah = true);
  }

  @override
  Widget build(BuildContext context) {
    return _sudah ? widget.utama : LayarSambutan(onSelesai: _selesai);
  }
}

class LayarSambutan extends StatefulWidget {
  const LayarSambutan({super.key, required this.onSelesai});

  final VoidCallback onSelesai;

  @override
  State<LayarSambutan> createState() => _LayarSambutanState();
}

class _LayarSambutanState extends State<LayarSambutan> {
  static const _jumlahHalaman = 6;

  // Pilihan warna aksen cepat (format ARGB), sama seperti layar Tampilan
  static const List<int> _paletAksen = [
    0xFF00897B, // teal (bawaan)
    0xFF1E88E5, // biru
    0xFF3949AB, // indigo
    0xFF8E24AA, // ungu
    0xFFD81B60, // pink
    0xFFE53935, // merah
    0xFFF4511E, // oranye tua
    0xFF43A047, // hijau
  ];

  static const List<(ModeTema, String)> _pilihanTema = [
    (ModeTema.sistem, 'Sistem'),
    (ModeTema.terang, 'Terang'),
    (ModeTema.gelap, 'Gelap'),
    (ModeTema.amoled, 'AMOLED'),
  ];

  final _kontrol = PageController();
  late final TextEditingController _kontrolNama;
  int _halaman = 0;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    // Kalau petunjuk dibuka ulang, nama yang tersimpan langsung terisi
    _kontrolNama = TextEditingController(text: namaPengguna.value);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    _kontrolNama.dispose();
    super.dispose();
  }

  void _lanjut() {
    FocusScope.of(context).unfocus();
    _kontrol.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _kembali() {
    FocusScope.of(context).unfocus();
    _kontrol.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  Future<void> _mulai() async {
    if (_menyimpan) return;
    setState(() => _menyimpan = true);
    await simpanNama(_kontrolNama.text);
    if (!mounted) return;
    widget.onSelesai();
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final terakhir = _halaman == _jumlahHalaman - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Tombol Lewati
            SizedBox(
              height: 48,
              child: Align(
                alignment: Alignment.centerRight,
                child: terakhir
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: _mulai,
                        child: const Text('Lewati'),
                      ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _kontrol,
                onPageChanged: (i) => setState(() => _halaman = i),
                children: [
                  _halamanSelamatDatang(context),
                  const _HalamanInfo(
                    ikon: Icons.add_circle_rounded,
                    judul: 'Catat dalam hitungan detik',
                    isi: 'Semua transaksi dicatat lewat satu tombol.',
                    butir: [
                      _Butir(Icons.touch_app_rounded,
                          'Ketuk tombol + Catat di tengah menu bawah.'),
                      _Butir(Icons.swap_horiz_rounded,
                          'Pilih jenis: Keluar, Masuk, atau Transfer antar kartu.'),
                      _Butir(Icons.edit_note_rounded,
                          'Isi nama barang, jumlah (boleh 0,5), dan harga. Total dihitung otomatis.'),
                      _Butir(Icons.delete_rounded,
                          'Ketuk transaksi untuk mengubah, tekan lama untuk menghapus.'),
                    ],
                  ),
                  const _HalamanInfo(
                    ikon: Icons.account_balance_wallet_rounded,
                    judul: 'Kartu dompet dan anggaran',
                    isi: 'Pisahkan uang tunai, bank, dan e-wallet dengan rapi.',
                    butir: [
                      _Butir(Icons.credit_card_rounded,
                          'Di Beranda, geser kartu dompet ke samping untuk menyaring transaksi. Ketuk kartu untuk mengubahnya, tekan lama untuk menghapus.'),
                      _Butir(Icons.swap_horiz_rounded,
                          'Geser layar ke kiri/kanan (di luar kartu) untuk pindah antara Beranda, Anggaran, Grafik, dan Hutang.'),
                      _Butir(Icons.savings_rounded,
                          'Di tab Anggaran, tetapkan batas pengeluaran bulanan dan pantau sisanya.'),
                      _Butir(Icons.bar_chart_rounded,
                          'Di tab Grafik, lihat pemasukan dan pengeluaran tiap bulan.'),
                      _Butir(Icons.handshake_rounded,
                          'Di tab Hutang, catat uang yang Anda pinjam atau pinjamkan, lengkap dengan cicilannya.'),
                    ],
                  ),
                  const _HalamanInfo(
                    ikon: Icons.table_view_rounded,
                    judul: 'Laporan dan data aman',
                    isi: 'Data tersimpan di HP Anda sendiri, tanpa akun dan tanpa internet.',
                    butir: [
                      _Butir(Icons.file_download_rounded,
                          'Menu titik tiga di kanan atas Beranda > Ekspor spreadsheet: laporan .xlsx untuk Google Sheets atau Excel, termasuk hutang piutang.'),
                      _Butir(Icons.backup_rounded,
                          'Menu titik tiga > Cadangkan & pulihkan: simpan file cadangan di luar HP secara rutin.'),
                      _Butir(Icons.menu_book_rounded,
                          'Petunjuk ini bisa dibuka lagi kapan saja lewat menu titik tiga > Petunjuk penggunaan.'),
                    ],
                  ),
                  _halamanTampilan(context),
                  _halamanNama(context),
                ],
              ),
            ),
            // Penunjuk halaman + tombol
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: _halaman > 0
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: _kembali,
                              child: const Text('Kembali'),
                            ),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_jumlahHalaman, (i) {
                        final aktif = i == _halaman;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: aktif ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: aktif ? skema.primary : skema.outlineVariant,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: terakhir ? _mulai : _lanjut,
                        child: Text(terakhir ? 'Mulai' : 'Lanjut'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _halamanSelamatDatang(BuildContext context) {
    final tema = Theme.of(context);
    final gelap = tema.brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 380),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            SizedBox(
              height: 64,
              child: Image.asset(
                gelap ? 'assets/images/logo_gelap.png' : 'assets/images/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Halo, selamat datang!',
              textAlign: TextAlign.center,
              style: tema.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              _namaApp,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium
                  ?.copyWith(color: tema.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              'Catat pemasukan dan pengeluaran dengan rapi, '
              'pantau anggaran, lalu ekspor laporannya ke spreadsheet kapan saja.',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyLarge?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Pengaturan sederhana 1: tema dan warna aksen (langsung terlihat)
  Widget _halamanTampilan(BuildContext context) {
    return ListenableBuilder(
      listenable: pengaturan,
      builder: (context, _) {
        final tema = Theme.of(context);
        final cs = tema.colorScheme;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const _LingkaranIkon(ikon: Icons.palette_rounded),
              const SizedBox(height: 24),
              Text(
                'Pilih tampilan',
                textAlign: TextAlign.center,
                style: tema.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                'Perubahan langsung terlihat. Bisa diganti kapan saja di '
                'menu titik tiga di Beranda > Tampilan & tema.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyLarge?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Tema', style: tema.textTheme.titleSmall),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in _pilihanTema)
                      ChoiceChip(
                        label: Text(p.$2),
                        selected: pengaturan.mode == p.$1,
                        onSelected: (_) => pengaturan.aturMode(p.$1),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Warna aksen', style: tema.textTheme.titleSmall),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final w in _paletAksen)
                      _BulatAksen(
                        warna: Color(w),
                        terpilih: pengaturan.aksen == w,
                        onTap: () => pengaturan.aturAksen(w),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // Pengaturan sederhana 2: nama panggilan
  Widget _halamanNama(BuildContext context) {
    final tema = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 16),
          const _LingkaranIkon(ikon: Icons.person_rounded),
          const SizedBox(height: 24),
          Text(
            'Satu langkah terakhir',
            textAlign: TextAlign.center,
            style: tema.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            'Siapa nama panggilan Anda? Boleh dikosongkan.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyLarge?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _kontrolNama,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: 30,
            decoration: const InputDecoration(
              labelText: 'Nama panggilan',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _mulai(),
          ),
          const SizedBox(height: 8),
          Text(
            'Nama ini hanya tersimpan di HP Anda dan dipakai untuk sapaan '
            'di Beranda.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _Butir {
  const _Butir(this.ikon, this.teks);

  final IconData ikon;
  final String teks;
}

class _LingkaranIkon extends StatelessWidget {
  const _LingkaranIkon({required this.ikon});

  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: skema.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(ikon, size: 44, color: skema.onPrimaryContainer),
    );
  }
}

class _BulatAksen extends StatelessWidget {
  const _BulatAksen({
    required this.warna,
    required this.terpilih,
    required this.onTap,
  });

  final Color warna;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final terang =
        ThemeData.estimateBrightnessForColor(warna) == Brightness.light;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: warna,
          shape: BoxShape.circle,
          border: Border.all(
            color: terpilih ? cs.onSurface : cs.outlineVariant,
            width: terpilih ? 3 : 1,
          ),
        ),
        child: terpilih
            ? Icon(
                Icons.check_rounded,
                color: terang ? Colors.black87 : Colors.white,
              )
            : null,
      ),
    );
  }
}

class _HalamanInfo extends StatelessWidget {
  const _HalamanInfo({
    required this.ikon,
    required this.judul,
    required this.isi,
    required this.butir,
  });

  final IconData ikon;
  final String judul;
  final String isi;
  final List<_Butir> butir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _LingkaranIkon(ikon: ikon),
          const SizedBox(height: 24),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: tema.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            isi,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyLarge?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          for (final b in butir)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(b.ikon, size: 22, color: tema.colorScheme.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      b.teks,
                      style: tema.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
