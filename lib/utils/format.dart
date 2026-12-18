import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final NumberFormat _formatRupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String rupiah(int angka) => _formatRupiah.format(angka);

final NumberFormat _formatRibuan = NumberFormat.decimalPattern('id_ID');

/// 6000000 -> "6.000.000" (tanpa "Rp", untuk tampilan angka gaya Opsi B)
String angkaRibuan(int angka) => _formatRibuan.format(angka);

String tanggalPanjang(DateTime tgl) =>
    DateFormat('EEEE, d MMMM y', 'id_ID').format(tgl);

String labelJenis(String jenis) {
  switch (jenis) {
    case 'bank':
      return 'Bank';
    case 'ewallet':
      return 'E-Wallet';
    default:
      return 'Tunai';
  }
}

/// Membuat warna lebih gelap (untuk gradasi kartu)
Color gelapkan(Color warna, [double jumlah = 0.16]) {
  final hsl = HSLColor.fromColor(warna);
  final terang = (hsl.lightness - jumlah).clamp(0.0, 1.0);
  return hsl.withLightness(terang).toColor();
}

// ------------------------------------------------------------
// Jumlah barang desimal (v6)
// ------------------------------------------------------------

/// 2.0 -> "2", 0.5 -> "0,5", 1.25 -> "1,25" (maksimal 3 angka di belakang koma)
String formatQty(double qty) {
  var s = qty.toStringAsFixed(3);
  s = s.replaceFirst(RegExp(r'0+$'), '');
  s = s.replaceFirst(RegExp(r'\.$'), '');
  return s.replaceAll('.', ',');
}

/// Mengubah teks "0,5" atau "0.5" menjadi angka. Mengembalikan null kalau
/// teksnya bukan angka yang sah.
double? parseQty(String teks) {
  final bersih = teks.trim().replaceAll(',', '.');
  if (bersih.isEmpty) return null;
  return double.tryParse(bersih);
}

/// Total rupiah = jumlah x harga satuan, dibulatkan ke rupiah terdekat.
int hitungTotal(double qty, int hargaSatuan) => (qty * hargaSatuan).round();

/// Penyaring ketikan untuk kolom jumlah: hanya angka dan satu pemisah desimal
/// (koma atau titik), dengan batas angka di belakang koma.
class FormatDesimal extends TextInputFormatter {
  const FormatDesimal({this.maxDesimal = 3});

  final int maxDesimal;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    if (baru.text.isEmpty) return baru;
    final cocok = RegExp('^[0-9]*[,.]?[0-9]{0,$maxDesimal}\$');
    return cocok.hasMatch(baru.text) ? baru : lama;
  }
}

/// Kunci bulan untuk tabel anggaran, contoh DateTime(2026, 12) -> "2026-12"
String kunciBulan(DateTime tgl) =>
    '${tgl.year}-${tgl.month.toString().padLeft(2, '0')}';

/// "Desember 2026"
String namaBulan(DateTime tgl) => DateFormat('MMMM y', 'id_ID').format(tgl);
