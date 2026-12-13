import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart' hide Icon;
import '../utils/ikon.dart';

/// Layar untuk mengatur foto di dalam bingkai berbentuk kartu:
/// geser untuk mengatur posisi, cubit (dua jari) untuk memperbesar.
/// Mengembalikan gambar hasil potongan (PNG) lewat Navigator.pop,
/// atau null kalau dibatalkan.
class PotongFoto extends StatefulWidget {
  const PotongFoto({super.key, required this.bytes});

  /// Isi file foto asli (JPG/PNG/dll).
  final Uint8List bytes;

  /// Perbandingan lebar : tinggi bingkai (sama dengan kartu di layar utama).
  static const double rasio = 1.7;

  /// Ukuran gambar hasil (piksel).
  static const int lebarHasil = 850;
  static const int tinggiHasil = 500;

  @override
  State<PotongFoto> createState() => _PotongFotoState();
}

class _PotongFotoState extends State<PotongFoto> {
  final _kontrol = TransformationController();

  ui.Image? _gambar;
  String? _galat;
  bool _sibuk = false;

  // Ukuran bingkai (layar) dan ukuran foto setelah diskalakan agar
  // menutupi bingkai (seperti BoxFit.cover).
  double _lebar = 0;
  double _tinggi = 0;
  double _skala = 1;
  double _lebarFoto = 0;
  double _tinggiFoto = 0;

  @override
  void initState() {
    super.initState();
    // Menunggu frame pertama supaya MediaQuery sudah bisa dibaca.
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  @override
  void dispose() {
    _kontrol.dispose();
    _gambar?.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final lebarLayar = MediaQuery.sizeOf(context).width;

      // Foto dari kamera bisa sangat besar; kecilkan saat dibaca agar hemat memori.
      final buffer = await ui.ImmutableBuffer.fromUint8List(widget.bytes);
      final desc = await ui.ImageDescriptor.encoded(buffer);
      final terbesar = desc.width > desc.height ? desc.width : desc.height;
      final perlu = terbesar > 2000;
      final codec = await desc.instantiateCodec(
        targetWidth: (perlu && desc.width >= desc.height) ? 2000 : null,
        targetHeight: (perlu && desc.height > desc.width) ? 2000 : null,
      );
      final frame = await codec.getNextFrame();
      codec.dispose();
      desc.dispose();
      buffer.dispose();

      final gambar = frame.image;
      if (!mounted) {
        gambar.dispose();
        return;
      }

      final lebar = lebarLayar - 32;
      final tinggi = lebar / PotongFoto.rasio;
      final skala = (lebar / gambar.width) > (tinggi / gambar.height)
          ? lebar / gambar.width
          : tinggi / gambar.height;
      final lebarFoto = gambar.width * skala;
      final tinggiFoto = gambar.height * skala;

      // Awal: foto di tengah bingkai.
      _kontrol.value = Matrix4.translationValues(
        -(lebarFoto - lebar) / 2,
        -(tinggiFoto - tinggi) / 2,
        0,
      );

      setState(() {
        _gambar = gambar;
        _lebar = lebar;
        _tinggi = tinggi;
        _skala = skala;
        _lebarFoto = lebarFoto;
        _tinggiFoto = tinggiFoto;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _galat = 'Foto tidak bisa dibuka: $e');
    }
  }

  Future<void> _selesai() async {
    final gambar = _gambar;
    if (gambar == null) return;
    setState(() => _sibuk = true);
    try {
      // Bagian foto yang sedang terlihat di bingkai, dalam koordinat foto.
      final kiriAtas = _kontrol.toScene(Offset.zero);
      final kananBawah = _kontrol.toScene(Offset(_lebar, _tinggi));
      var sumber = Rect.fromLTRB(
        kiriAtas.dx / _skala,
        kiriAtas.dy / _skala,
        kananBawah.dx / _skala,
        kananBawah.dy / _skala,
      );
      sumber = sumber.intersect(
        Rect.fromLTWH(0, 0, gambar.width.toDouble(), gambar.height.toDouble()),
      );

      final rekam = ui.PictureRecorder();
      final kanvas = ui.Canvas(rekam);
      kanvas.drawImageRect(
        gambar,
        sumber,
        Rect.fromLTWH(
          0,
          0,
          PotongFoto.lebarHasil.toDouble(),
          PotongFoto.tinggiHasil.toDouble(),
        ),
        ui.Paint()
          ..filterQuality = ui.FilterQuality.high
          ..isAntiAlias = true,
      );
      final hasil = await rekam.endRecording().toImage(
            PotongFoto.lebarHasil,
            PotongFoto.tinggiHasil,
          );
      final data = await hasil.toByteData(format: ui.ImageByteFormat.png);
      hasil.dispose();
      if (!mounted) return;
      if (data == null) {
        setState(() => _sibuk = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memotong foto.')),
        );
        return;
      }
      Navigator.pop(context, data.buffer.asUint8List());
    } catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memotong foto: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gambar = _gambar;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Atur foto kartu'),
        actions: [
          TextButton(
            onPressed: (gambar == null || _sibuk) ? null : _selesai,
            child: const Text('Selesai'),
          ),
        ],
      ),
      body: _galat != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_galat!, textAlign: TextAlign.center),
              ),
            )
          : gambar == null
              ? const Center(child: CircularProgressIndicator())
              // Column (bukan ListView) supaya geseran foto tidak berebut
              // dengan gulir layar.
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: _lebar,
                      height: _tinggi,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            InteractiveViewer(
                              transformationController: _kontrol,
                              constrained: false,
                              boundaryMargin: EdgeInsets.zero,
                              minScale: 1,
                              maxScale: 6,
                              child: RawImage(
                                image: gambar,
                                width: _lebarFoto,
                                height: _tinggiFoto,
                                fit: BoxFit.fill,
                              ),
                            ),
                            // Garis tepi bingkai (tidak ikut tergeser)
                            IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.open_with_rounded,
                            size: 20, color: cs.onSurfaceVariant),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Geser foto untuk mengatur posisi. Cubit dengan '
                            'dua jari untuk memperbesar atau memperkecil. '
                            'Bagian yang terlihat di bingkai inilah yang '
                            'menjadi latar kartu.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _sibuk ? null : _selesai,
                      icon: _sibuk
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.crop_rounded),
                      label: const Text('Gunakan potongan ini'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                    ),
                  ],
                  ),
                ),
    );
  }
}
