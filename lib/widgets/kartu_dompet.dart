import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../utils/tema.dart';
import 'animasi.dart';

/// Kartu dompet gaya Opsi B (hitam elegan, ikon & cahaya berwarna dompet).
/// Dipakai sebagai pratinjau di form dompet, jadi tampilannya sama dengan
/// kartu bertumpuk di Beranda. Perubahan warna/ikon/foto langsung kelihatan.
class KartuDompet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final dasar = Color(warna);
    final f = foto;
    final adaFoto = f != null;
    final teks = adaFoto ? Colors.white : cs.onSurface;
    final teks2 =
        adaFoto ? Colors.white.withValues(alpha: 0.78) : cs.onSurfaceVariant;
    final diAtasIkon =
        dasar.computeLuminance() > 0.4 ? Colors.black : Colors.white;
    final jenisTeks = labelJenis(jenis);

    return Tekan(
      skala: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: terpilih
                ? cs.primary
                : (gelap ? const Color(0xFF2A2A2A) : cs.outlineVariant),
            width: terpilih ? 2 : 1,
          ),
        ),
        child: Material(
          color: gelap ? const Color(0xFF111111) : cs.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (f != null) ...[
                Image(
                  image: MemoryImage(f),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
                // Lapisan gelap supaya tulisan putih tetap terbaca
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
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          dasar.withValues(alpha: 0.30),
                          dasar.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: dasar,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                ikonDompetDari(ikon),
                                color: diAtasIkon,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nama.isEmpty ? 'Nama dompet' : nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: teks,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    keterangan.isEmpty
                                        ? jenisTeks
                                        : '$jenisTeks · $keterangan',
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
                                icon: Icon(
                                  Icons.edit_rounded,
                                  color: teks2,
                                  size: 20,
                                ),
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
                                'SALDO',
                                style: TextStyle(
                                  color: teks2,
                                  fontSize: 11.5,
                                  letterSpacing: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              AngkaBerjalan(
                                nilai: saldo,
                                format: (v) => v < 0
                                    ? '-Rp${angkaRibuan(-v)}'
                                    : 'Rp${angkaRibuan(v)}',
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
      ),
    );
  }
}
