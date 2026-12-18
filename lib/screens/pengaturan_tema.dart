import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../utils/ikon.dart';
import '../utils/pengaturan.dart';
import '../utils/tema.dart';
import '../widgets/animasi.dart';

/// Layar "Tampilan": mode tema (termasuk AMOLED), warna aksen, dan gaya ikon.
/// Semua perubahan langsung terlihat dan tersimpan otomatis.
class PengaturanTema extends StatelessWidget {
  const PengaturanTema({super.key});

  // Pilihan warna aksen cepat (format ARGB)
  static const List<int> _paletAksen = [
    0xFFC6F432, // hijau neon (bawaan, Opsi B)
    0xFF00897B, // teal
    0xFF1E88E5, // biru
    0xFF3949AB, // indigo
    0xFF8E24AA, // ungu
    0xFFD81B60, // pink
    0xFFE53935, // merah
    0xFFF4511E, // oranye tua
    0xFFFFB300, // kuning
    0xFF7CB342, // hijau muda
    0xFF43A047, // hijau
    0xFF00ACC1, // cyan
    0xFF607D8B, // abu kebiruan
  ];

  Future<void> _warnaKustom(BuildContext context) async {
    final hasil = await showDialog<int>(
      context: context,
      builder: (_) => _DialogWarna(awal: Color(pengaturan.aksen)),
    );
    if (hasil != null) pengaturan.aturAksen(hasil);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tampilan')),
      body: ListenableBuilder(
        listenable: pengaturan,
        builder: (context, _) {
          final cs = Theme.of(context).colorScheme;
          final gelap = Theme.of(context).brightness == Brightness.dark;
          final aksen = Color(pengaturan.aksen);
          final efektif = pengaturan.gayaIkonEfektif(gelap);
          final adaDiPalet = _paletAksen.contains(pengaturan.aksen);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              // ---------------- MODE TEMA ----------------
              _Judul('Tema'),
              Row(
                children: [
                  Expanded(
                    child: _KartuTema(
                      label: 'Sistem',
                      terpilih: pengaturan.mode == ModeTema.sistem,
                      aksen: aksen,
                      sistem: true,
                      onTap: () => pengaturan.aturMode(ModeTema.sistem),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuTema(
                      label: 'Terang',
                      terpilih: pengaturan.mode == ModeTema.terang,
                      aksen: aksen,
                      latar: const Color(0xFFF6F6F6),
                      permukaan: Colors.white,
                      teks: const Color(0xFF444444),
                      onTap: () => pengaturan.aturMode(ModeTema.terang),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KartuTema(
                      label: 'Gelap',
                      terpilih: pengaturan.mode == ModeTema.gelap,
                      aksen: aksen,
                      latar: const Color(0xFF1C1B1F),
                      permukaan: const Color(0xFF2B2930),
                      teks: const Color(0xFFCCCCCC),
                      onTap: () => pengaturan.aturMode(ModeTema.gelap),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuTema(
                      label: 'AMOLED (hitam pekat)',
                      terpilih: pengaturan.mode == ModeTema.amoled,
                      aksen: aksen,
                      latar: Colors.black,
                      permukaan: const Color(0xFF151515),
                      teks: const Color(0xFFBBBBBB),
                      onTap: () => pengaturan.aturMode(ModeTema.amoled),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ---------------- WARNA AKSEN ----------------
              _Judul('Warna aksen'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final w in _paletAksen)
                    _BulatWarna(
                      warna: Color(w),
                      terpilih: pengaturan.aksen == w,
                      onTap: () => pengaturan.aturAksen(w),
                    ),
                  // Warna kustom: menampilkan warna pilihan sendiri kalau ada
                  _BulatWarna(
                    warna: adaDiPalet ? null : aksen,
                    terpilih: !adaDiPalet,
                    ikon: Icons.colorize_rounded,
                    onTap: () => _warnaKustom(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ---------------- PAKET IKON ----------------
              _Judul('Paket ikon'),
              for (final g in GayaIkon.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _KartuPaketIkon(
                    gaya: g,
                    terpilih: pengaturan.gayaIkon == g,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      pengaturan.aturGayaIkon(g);
                    },
                  ),
                ),
              if (efektif != pengaturan.gayaIkon)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
                  child: Text(
                    'Yang dipakai sekarang: ${_namaGaya(efektif)} '
                    '(karena tema gelap)',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
                  ),
                ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                title: const Text('Otomatis garis di tema gelap'),
                subtitle: const Text(
                  'Kalau paket "Bawaan" dipilih, ikon berganti ke gaya garis '
                  'saat tema gelap atau AMOLED.',
                ),
                value: pengaturan.ikonMinimalisDiGelap,
                onChanged: pengaturan.aturIkonMinimalisDiGelap,
              ),
              const SizedBox(height: 16),

              Center(
                child: TextButton.icon(
                  onPressed: pengaturan.aturUlang,
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Kembalikan ke bawaan'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _namaGaya(GayaIkon g) => namaPaketIkon(g);
}

/// Nama paket ikon untuk ditampilkan.
String namaPaketIkon(GayaIkon g) {
  switch (g) {
    case GayaIkon.bawaan:
      return 'Bawaan';
    case GayaIkon.minimalis:
      return 'Garis';
    case GayaIkon.tegas:
      return 'Tegas';
    case GayaIkon.ios:
      return 'iOS Garis';
    case GayaIkon.iosIsi:
      return 'iOS Isi';
  }
}

String _keteranganPaket(GayaIkon g) {
  switch (g) {
    case GayaIkon.bawaan:
      return 'Material membulat, penuh';
    case GayaIkon.minimalis:
      return 'Material garis tipis, ringan dilihat';
    case GayaIkon.tegas:
      return 'Material bersudut tajam';
    case GayaIkon.ios:
      return 'Gaya iPhone, garis halus';
    case GayaIkon.iosIsi:
      return 'Gaya iPhone, penuh';
  }
}

/// Satu pilihan paket ikon: nama, keterangan, dan pratinjau 6 ikon
/// yang digambar dengan paket itu.
class _KartuPaketIkon extends StatelessWidget {
  const _KartuPaketIkon({
    required this.gaya,
    required this.terpilih,
    required this.onTap,
  });

  final GayaIkon gaya;
  final bool terpilih;
  final VoidCallback onTap;

  static const List<IconData> _contoh = [
    Icons.home_rounded,
    Icons.restaurant_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.bar_chart_rounded,
    Icons.bolt_rounded,
    Icons.shopping_bag_rounded,
    Icons.savings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tekan(
      skala: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: terpilih
              ? cs.primary.withValues(alpha: 0.10)
              : latarKartuDari(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: terpilih ? cs.primary : cs.outlineVariant,
            width: terpilih ? 1.6 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaPaketIkon(gaya),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _keteranganPaket(gaya),
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedScale(
                        scale: terpilih ? 1 : 0,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: cs.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final i in _contoh)
                        IkonGaya(
                          i,
                          gaya,
                          size: 24,
                          color: terpilih ? cs.primary : cs.onSurface,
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

class _Judul extends StatelessWidget {
  const _Judul(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(
        teks,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Kartu pilihan tema dengan pratinjau mini
// ------------------------------------------------------------

class _KartuTema extends StatelessWidget {
  const _KartuTema({
    required this.label,
    required this.terpilih,
    required this.aksen,
    required this.onTap,
    this.latar = Colors.white,
    this.permukaan = Colors.white,
    this.teks = Colors.black54,
    this.sistem = false,
  });

  final String label;
  final bool terpilih;
  final Color aksen;
  final VoidCallback onTap;
  final Color latar;
  final Color permukaan;
  final Color teks;
  final bool sistem;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final Widget pratinjau = sistem
        ? Row(
            children: [
              Expanded(
                child: _Mini(
                  latar: const Color(0xFFF6F6F6),
                  permukaan: Colors.white,
                  teks: const Color(0xFF444444),
                  aksen: aksen,
                ),
              ),
              Expanded(
                child: _Mini(
                  latar: const Color(0xFF1C1B1F),
                  permukaan: const Color(0xFF2B2930),
                  teks: const Color(0xFFCCCCCC),
                  aksen: aksen,
                ),
              ),
            ],
          )
        : _Mini(latar: latar, permukaan: permukaan, teks: teks, aksen: aksen);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: terpilih ? cs.primary : cs.outlineVariant,
            width: terpilih ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(height: 74, child: pratinjau),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (terpilih) ...[
                  Icon(Icons.check_circle_rounded, size: 16, color: cs.primary),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: terpilih ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({
    required this.latar,
    required this.permukaan,
    required this.teks,
    required this.aksen,
  });

  final Color latar;
  final Color permukaan;
  final Color teks;
  final Color aksen;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: latar,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: aksen, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: teks.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: permukaan,
                borderRadius: BorderRadius.circular(7),
              ),
              padding: const EdgeInsets.all(6),
              alignment: Alignment.bottomLeft,
              child: Container(
                width: 26,
                height: 5,
                decoration: BoxDecoration(
                  color: aksen,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// Bulatan warna aksen
// ------------------------------------------------------------

class _BulatWarna extends StatelessWidget {
  const _BulatWarna({
    required this.terpilih,
    required this.onTap,
    this.warna,
    this.ikon,
  });

  /// null = bulatan pelangi (belum ada warna kustom)
  final Color? warna;
  final bool terpilih;
  final VoidCallback onTap;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final latar = warna;
    final terang = latar == null
        ? false
        : ThemeData.estimateBrightnessForColor(latar) == Brightness.light;
    final warnaTanda = terang ? Colors.black87 : Colors.white;

    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: latar,
          gradient: latar == null
              ? const SweepGradient(
                  colors: [
                    Color(0xFFE53935),
                    Color(0xFFFFB300),
                    Color(0xFF43A047),
                    Color(0xFF1E88E5),
                    Color(0xFF8E24AA),
                    Color(0xFFE53935),
                  ],
                )
              : null,
          shape: BoxShape.circle,
          border: Border.all(
            color: terpilih ? cs.onSurface : cs.outlineVariant,
            width: terpilih ? 3 : 1,
          ),
        ),
        child: terpilih
            ? Icon(Icons.check_rounded, color: warnaTanda)
            : (ikon == null
                ? null
                : Icon(ikon, size: 20, color: Colors.white)),
      ),
    );
  }
}

// ------------------------------------------------------------
// Dialog warna kustom (geser Rona, Kepekatan, Kecerahan)
// ------------------------------------------------------------

class _DialogWarna extends StatefulWidget {
  const _DialogWarna({required this.awal});

  final Color awal;

  @override
  State<_DialogWarna> createState() => _DialogWarnaState();
}

class _DialogWarnaState extends State<_DialogWarna> {
  late double _rona;
  late double _pekat;
  late double _cerah;

  @override
  void initState() {
    super.initState();
    final hsv = HSVColor.fromColor(widget.awal);
    _rona = hsv.hue;
    _pekat = hsv.saturation;
    _cerah = hsv.value;
  }

  Color get _warna => HSVColor.fromAHSV(1, _rona, _pekat, _cerah).toColor();

  String get _hex => _warna
      .toARGB32()
      .toRadixString(16)
      .padLeft(8, '0')
      .substring(2)
      .toUpperCase();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Warna kustom'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _warna,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '#$_hex',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color:
                    ThemeData.estimateBrightnessForColor(_warna) ==
                            Brightness.light
                        ? Colors.black87
                        : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Geser(
            label: 'Warna',
            nilai: _rona,
            maks: 360,
            onChanged: (v) => setState(() => _rona = v),
          ),
          _Geser(
            label: 'Pekat',
            nilai: _pekat,
            maks: 1,
            onChanged: (v) => setState(() => _pekat = v),
          ),
          _Geser(
            label: 'Terang',
            nilai: _cerah,
            maks: 1,
            onChanged: (v) => setState(() => _cerah = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _warna.toARGB32()),
          child: const Text('Terapkan'),
        ),
      ],
    );
  }
}

class _Geser extends StatelessWidget {
  const _Geser({
    required this.label,
    required this.nilai,
    required this.maks,
    required this.onChanged,
  });

  final String label;
  final double nilai;
  final double maks;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 52, child: Text(label)),
        Expanded(
          child: Slider(value: nilai, min: 0, max: maks, onChanged: onChanged),
        ),
      ],
    );
  }
}
