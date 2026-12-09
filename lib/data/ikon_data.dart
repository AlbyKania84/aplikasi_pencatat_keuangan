import 'package:material_ui/material_ui.dart';

// Urutan list ini = nomor ikon yang disimpan di database.
// Jangan ubah urutan yang sudah ada; kalau mau tambah, taruh di paling bawah.

const List<IconData> ikonKategori = [
  Icons.edit_note_rounded, // 0 ATK
  Icons.restaurant_rounded, // 1 Konsumsi
  Icons.directions_car_rounded, // 2 Transport
  Icons.bolt_rounded, // 3 Listrik & Air
  Icons.build_rounded, // 4 Perawatan
  Icons.category_rounded, // 5 Lain-lain
  Icons.shopping_bag_rounded, // 6
  Icons.local_gas_station_rounded, // 7
  Icons.wifi_rounded, // 8
  Icons.print_rounded, // 9
  Icons.cleaning_services_rounded, // 10
  Icons.medical_services_rounded, // 11
  Icons.handyman_rounded, // 12 Jasa
  Icons.groups_rounded, // 13 Gaji & Upah
  Icons.home_work_rounded, // 14 Sewa
  Icons.receipt_long_rounded, // 15 Pajak & Administrasi
  Icons.inventory_2_rounded, // 16 Peralatan
  Icons.campaign_rounded, // 17 Promosi
  Icons.local_shipping_rounded, // 18 Pengiriman
  Icons.construction_rounded, // 19 Bahan & Material
  // --- tambahan untuk kategori buatan sendiri (nomor 20 dst.) ---
  Icons.shopping_cart_rounded, // 20
  Icons.school_rounded, // 21
  Icons.work_rounded, // 22
  Icons.checkroom_rounded, // 23
  Icons.phone_android_rounded, // 24
  Icons.savings_rounded, // 25
  Icons.volunteer_activism_rounded, // 26
  Icons.pets_rounded, // 27
  Icons.fitness_center_rounded, // 28
  Icons.sports_esports_rounded, // 29
  Icons.flight_rounded, // 30
  Icons.child_care_rounded, // 31
];

const List<IconData> ikonDompet = [
  Icons.payments_rounded, // 0 tunai
  Icons.account_balance_rounded, // 1 bank
  Icons.account_balance_wallet_rounded, // 2 e-wallet
  Icons.credit_card_rounded, // 3
  Icons.savings_rounded, // 4
  Icons.smartphone_rounded, // 5
  Icons.qr_code_2_rounded, // 6
  Icons.storefront_rounded, // 7
];

// Pilihan warna kartu dompet (format ARGB)
const List<int> paletWarna = [
  0xFF00897B, // teal
  0xFF1E88E5, // biru
  0xFF3949AB, // indigo
  0xFF8E24AA, // ungu
  0xFFD81B60, // pink
  0xFFE53935, // merah
  0xFFF4511E, // oranye tua
  0xFFFB8C00, // oranye
  0xFF43A047, // hijau
  0xFF546E7A, // abu kebiruan
  0xFF6D4C41, // cokelat
  0xFF212121, // hitam
];

IconData ikonKategoriDari(int nomor) {
  if (nomor >= 0 && nomor < ikonKategori.length) return ikonKategori[nomor];
  return ikonKategori[5];
}

IconData ikonDompetDari(int nomor) {
  if (nomor >= 0 && nomor < ikonDompet.length) return ikonDompet[nomor];
  return ikonDompet[0];
}
