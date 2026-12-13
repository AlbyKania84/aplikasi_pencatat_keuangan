import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';

/// Kartu bergaya e-wallet. Dipakai di layar utama dan sebagai pratinjau
/// di form dompet (jadi perubahan warna/ikon langsung kelihatan).
class KartuDompet extends StatefulWidget {
  const KartuDompet({
    super.key,
    required this.nama,
    required this.jenis,
    required this.keterangan,
    required this.saldo,
    required this.warna,
    required this.ikon,
    this.terpilih = false,
    this.onTap,
    this.onEdit,
    this.foto,
  });

  final String nama;
  final String jenis;
  final String keterangan;
  final int saldo;
  final int warna;
  final int ikon;
  final bool terpilih;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  /// Foto latar kartu (PNG hasil potongan). Kalau null, kartu memakai warna.
  final Uint8List? foto;

  @override
  State<KartuDompet> createState() => _KartuDompetState();
}

class _KartuDompetState extends State<KartuDompet> {
  // Disimpan agar foto tidak didekode ulang setiap kartu digambar ulang.
  MemoryImage? _gambar;

  @override
  void initState() {
    super.initState();
    _perbaruiGambar();
  }

  @override
  void didUpdateWidget(KartuDompet lama) {
    super.didUpdateWidget(lama);
    if (!identical(lama.foto, widget.foto)) _perbaruiGambar();
  }

  void _perbaruiGambar() {
    final f = widget.foto;
    _gambar = f == null ? null : MemoryImage(f);
  }

  @override
  Widget build(BuildContext context) {
    final nama = widget.nama;
    final jenis = widget.jenis;
    final keterangan = widget.keterangan;
    final saldo = widget.saldo;
    final ikon = widget.ikon;
    final terpilih = widget.terpilih;
    final onTap = widget.onTap;
    final onEdit = widget.onEdit;
    final cs = Theme.of(context).colorScheme;
    final dasar = Color(widget.warna);
    final adaFoto = _gambar != null;
    final putihRedup = Colors.white.withValues(alpha: 0.78);
    // Warna yang sangat gelap (mis. hitam) menyatu dengan latar mode gelap,
    // jadi diberi sedikit cahaya di awal gradien dan garis tepi tipis.
    final sangatGelap = dasar.computeLuminance() < 0.05;
    final awalGradien =
        sangatGelap ? Color.lerp(dasar, Colors.white, 0.12)! : dasar;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [awalGradien, gelapkan(dasar)],
        ),
        border: Border.all(
          color: terpilih
              ? cs.onSurface
              : (sangatGelap
                  ? Colors.white.withValues(alpha: 0.18)
                  : Colors.transparent),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: dasar.withValues(alpha: 0.30),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (adaFoto) ...[
            Image(
              image: _gambar!,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
            // Lapisan gelap tipis supaya tulisan putih tetap terbaca
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.22),
                    Colors.black.withValues(alpha: 0.62),
                  ],
                ),
              ),
            ),
          ],
          Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(ikonDompetDari(ikon), color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        labelJenis(jenis),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (terpilih)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Ubah dompet',
                        icon: const Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama.isEmpty ? 'Nama dompet' : nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (keterangan.isNotEmpty)
                      Text(
                        keterangan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: putihRedup, fontSize: 12.5),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      rupiah(saldo),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
        ],
      ),
    );
  }
}
