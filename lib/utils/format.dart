import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final NumberFormat _formatRupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String rupiah(int angka) => _formatRupiah.format(angka);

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
