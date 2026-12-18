import 'package:material_ui/material_ui.dart' as m;

import 'pengaturan.dart';

/// Pengganti widget Icon bawaan. Bentuk ikon mengikuti pilihan "Gaya ikon"
/// di layar Tampilan (bawaan / minimalis / tegas), jadi semua ikon di aplikasi
/// berubah sekaligus tanpa mengubah kode di tiap layar.
///
/// Cara pakai di file lain: impor material_ui dengan `hide Icon`, lalu impor
/// file ini. Penulisan `Icon(Icons.xxx_rounded)` tetap sama seperti biasa.
class Icon extends m.StatelessWidget {
  const Icon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.textDirection,
  });

  final m.IconData? icon;
  final double? size;
  final m.Color? color;
  final String? semanticLabel;
  final m.TextDirection? textDirection;

  @override
  m.Widget build(m.BuildContext context) {
    final asli = icon;
    if (asli == null) {
      return m.Icon(
        null,
        size: size,
        color: color,
        semanticLabel: semanticLabel,
        textDirection: textDirection,
      );
    }

    return m.ListenableBuilder(
      listenable: pengaturan,
      builder: (context, _) {
        final gelap = m.Theme.of(context).brightness == m.Brightness.dark;
        final gaya = pengaturan.gayaIkonEfektif(gelap);
        return m.Icon(
          _petakan(asli, gaya),
          size: size,
          color: color,
          semanticLabel: semanticLabel,
          textDirection: textDirection,
        );
      },
    );
  }
}

class _Varian {
  const _Varian(this.rounded, this.outlined, this.sharp, {this.polos});

  final m.IconData rounded;
  final m.IconData outlined;
  final m.IconData sharp;
  final m.IconData? polos;
}

/// Mengubah ikon ke gaya yang dipilih. Ikon yang tidak dikenal dibiarkan apa
/// adanya.
m.IconData _petakan(m.IconData asli, GayaIkon gaya) {
  if (gaya == GayaIkon.bawaan) return asli;
  final varian = _peta[asli.codePoint];
  if (varian == null) return asli;
  return gaya == GayaIkon.minimalis ? varian.outlined : varian.sharp;
}

final Map<int, _Varian> _peta = _bangunPeta();

Map<int, _Varian> _bangunPeta() {
  final peta = <int, _Varian>{};
  for (final v in _daftar) {
    peta[v.rounded.codePoint] = v;
    peta[v.outlined.codePoint] = v;
    peta[v.sharp.codePoint] = v;
    final polos = v.polos;
    if (polos != null) peta[polos.codePoint] = v;
  }
  return peta;
}

// Daftar ikon yang dipakai aplikasi dan tiga gayanya.
// Kalau menambah ikon baru di kode, tambahkan juga barisnya di sini supaya
// ikut berganti gaya (kalau tidak, ikon itu tetap tampil apa adanya).
const List<_Varian> _daftar = [
  _Varian(m.Icons.account_balance_rounded, m.Icons.account_balance_outlined, m.Icons.account_balance_sharp),
  _Varian(m.Icons.account_balance_wallet_rounded, m.Icons.account_balance_wallet_outlined, m.Icons.account_balance_wallet_sharp),
  _Varian(m.Icons.add_rounded, m.Icons.add_outlined, m.Icons.add_sharp),
  _Varian(m.Icons.add_card_rounded, m.Icons.add_card_outlined, m.Icons.add_card_sharp),
  _Varian(m.Icons.add_circle_rounded, m.Icons.add_circle_outlined, m.Icons.add_circle_sharp),
  _Varian(m.Icons.apps_rounded, m.Icons.apps_outlined, m.Icons.apps_sharp),
  _Varian(m.Icons.arrow_drop_down_rounded, m.Icons.arrow_drop_down_outlined, m.Icons.arrow_drop_down_sharp),
  _Varian(m.Icons.backup_rounded, m.Icons.backup_outlined, m.Icons.backup_sharp),
  _Varian(m.Icons.bar_chart_rounded, m.Icons.bar_chart_outlined, m.Icons.bar_chart_sharp),
  _Varian(m.Icons.bolt_rounded, m.Icons.bolt_outlined, m.Icons.bolt_sharp),
  _Varian(m.Icons.build_rounded, m.Icons.build_outlined, m.Icons.build_sharp),
  _Varian(m.Icons.calendar_month_rounded, m.Icons.calendar_month_outlined, m.Icons.calendar_month_sharp),
  _Varian(m.Icons.campaign_rounded, m.Icons.campaign_outlined, m.Icons.campaign_sharp),
  _Varian(m.Icons.category_rounded, m.Icons.category_outlined, m.Icons.category_sharp),
  _Varian(m.Icons.check_rounded, m.Icons.check_outlined, m.Icons.check_sharp),
  _Varian(m.Icons.check_circle_rounded, m.Icons.check_circle_outlined, m.Icons.check_circle_sharp),
  _Varian(m.Icons.checkroom_rounded, m.Icons.checkroom_outlined, m.Icons.checkroom_sharp),
  _Varian(m.Icons.chevron_left_rounded, m.Icons.chevron_left_outlined, m.Icons.chevron_left_sharp),
  _Varian(m.Icons.chevron_right_rounded, m.Icons.chevron_right_outlined, m.Icons.chevron_right_sharp),
  _Varian(m.Icons.child_care_rounded, m.Icons.child_care_outlined, m.Icons.child_care_sharp),
  _Varian(m.Icons.cleaning_services_rounded, m.Icons.cleaning_services_outlined, m.Icons.cleaning_services_sharp),
  _Varian(m.Icons.code_rounded, m.Icons.code_outlined, m.Icons.code_sharp, polos: m.Icons.code),
  _Varian(m.Icons.colorize_rounded, m.Icons.colorize_outlined, m.Icons.colorize_sharp),
  _Varian(m.Icons.construction_rounded, m.Icons.construction_outlined, m.Icons.construction_sharp),
  _Varian(m.Icons.content_copy_rounded, m.Icons.content_copy_outlined, m.Icons.content_copy_sharp),
  _Varian(m.Icons.copy_rounded, m.Icons.copy_outlined, m.Icons.copy_sharp, polos: m.Icons.copy),
  _Varian(m.Icons.credit_card_rounded, m.Icons.credit_card_outlined, m.Icons.credit_card_sharp),
  _Varian(m.Icons.crop_rounded, m.Icons.crop_outlined, m.Icons.crop_sharp),
  _Varian(m.Icons.date_range_rounded, m.Icons.date_range_outlined, m.Icons.date_range_sharp),
  _Varian(m.Icons.delete_rounded, m.Icons.delete_outlined, m.Icons.delete_sharp),
  _Varian(m.Icons.description_rounded, m.Icons.description_outlined, m.Icons.description_sharp),
  _Varian(m.Icons.directions_car_rounded, m.Icons.directions_car_outlined, m.Icons.directions_car_sharp),
  _Varian(m.Icons.donut_large_rounded, m.Icons.donut_large_outlined, m.Icons.donut_large_sharp),
  _Varian(m.Icons.edit_rounded, m.Icons.edit_outlined, m.Icons.edit_sharp),
  _Varian(m.Icons.edit_note_rounded, m.Icons.edit_note_outlined, m.Icons.edit_note_sharp),
  _Varian(m.Icons.favorite_rounded, m.Icons.favorite_outlined, m.Icons.favorite_sharp, polos: m.Icons.favorite),
  _Varian(m.Icons.favorite_outline_rounded, m.Icons.favorite_outline_outlined, m.Icons.favorite_outline_sharp, polos: m.Icons.favorite_outline),
  _Varian(m.Icons.file_download_rounded, m.Icons.file_download_outlined, m.Icons.file_download_sharp),
  _Varian(m.Icons.fitness_center_rounded, m.Icons.fitness_center_outlined, m.Icons.fitness_center_sharp),
  _Varian(m.Icons.flight_rounded, m.Icons.flight_outlined, m.Icons.flight_sharp),
  _Varian(m.Icons.groups_rounded, m.Icons.groups_outlined, m.Icons.groups_sharp),
  _Varian(m.Icons.handyman_rounded, m.Icons.handyman_outlined, m.Icons.handyman_sharp),
  _Varian(m.Icons.hide_image_rounded, m.Icons.hide_image_outlined, m.Icons.hide_image_sharp),
  _Varian(m.Icons.home_rounded, m.Icons.home_outlined, m.Icons.home_sharp),
  _Varian(m.Icons.home_work_rounded, m.Icons.home_work_outlined, m.Icons.home_work_sharp),
  _Varian(m.Icons.info_rounded, m.Icons.info_outlined, m.Icons.info_sharp),
  _Varian(m.Icons.inventory_2_rounded, m.Icons.inventory_2_outlined, m.Icons.inventory_2_sharp),
  _Varian(m.Icons.local_gas_station_rounded, m.Icons.local_gas_station_outlined, m.Icons.local_gas_station_sharp),
  _Varian(m.Icons.local_shipping_rounded, m.Icons.local_shipping_outlined, m.Icons.local_shipping_sharp),
  _Varian(m.Icons.mail_outline_rounded, m.Icons.mail_outline_outlined, m.Icons.mail_outline_sharp, polos: m.Icons.mail_outline),
  _Varian(m.Icons.medical_services_rounded, m.Icons.medical_services_outlined, m.Icons.medical_services_sharp),
  _Varian(m.Icons.more_horiz_rounded, m.Icons.more_horiz_outlined, m.Icons.more_horiz_sharp),
  _Varian(m.Icons.north_east_rounded, m.Icons.north_east_outlined, m.Icons.north_east_sharp),
  _Varian(m.Icons.notes_rounded, m.Icons.notes_outlined, m.Icons.notes_sharp),
  _Varian(m.Icons.open_with_rounded, m.Icons.open_with_outlined, m.Icons.open_with_sharp),
  _Varian(m.Icons.palette_rounded, m.Icons.palette_outlined, m.Icons.palette_sharp),
  _Varian(m.Icons.payments_rounded, m.Icons.payments_outlined, m.Icons.payments_sharp),
  _Varian(m.Icons.person_outline_rounded, m.Icons.person_outline_outlined, m.Icons.person_outline_sharp, polos: m.Icons.person_outline),
  _Varian(m.Icons.pets_rounded, m.Icons.pets_outlined, m.Icons.pets_sharp),
  _Varian(m.Icons.phone_android_rounded, m.Icons.phone_android_outlined, m.Icons.phone_android_sharp),
  _Varian(m.Icons.photo_library_rounded, m.Icons.photo_library_outlined, m.Icons.photo_library_sharp),
  _Varian(m.Icons.print_rounded, m.Icons.print_outlined, m.Icons.print_sharp),
  _Varian(m.Icons.qr_code_2_rounded, m.Icons.qr_code_2_outlined, m.Icons.qr_code_2_sharp),
  _Varian(m.Icons.receipt_long_rounded, m.Icons.receipt_long_outlined, m.Icons.receipt_long_sharp),
  _Varian(m.Icons.restart_alt_rounded, m.Icons.restart_alt_outlined, m.Icons.restart_alt_sharp),
  _Varian(m.Icons.restaurant_rounded, m.Icons.restaurant_outlined, m.Icons.restaurant_sharp),
  _Varian(m.Icons.restore_rounded, m.Icons.restore_outlined, m.Icons.restore_sharp),
  _Varian(m.Icons.savings_rounded, m.Icons.savings_outlined, m.Icons.savings_sharp),
  _Varian(m.Icons.school_rounded, m.Icons.school_outlined, m.Icons.school_sharp),
  _Varian(m.Icons.shopping_bag_rounded, m.Icons.shopping_bag_outlined, m.Icons.shopping_bag_sharp),
  _Varian(m.Icons.shopping_cart_rounded, m.Icons.shopping_cart_outlined, m.Icons.shopping_cart_sharp),
  _Varian(m.Icons.smartphone_rounded, m.Icons.smartphone_outlined, m.Icons.smartphone_sharp),
  _Varian(m.Icons.south_west_rounded, m.Icons.south_west_outlined, m.Icons.south_west_sharp),
  _Varian(m.Icons.sports_esports_rounded, m.Icons.sports_esports_outlined, m.Icons.sports_esports_sharp),
  _Varian(m.Icons.storefront_rounded, m.Icons.storefront_outlined, m.Icons.storefront_sharp),
  _Varian(m.Icons.swap_horiz_rounded, m.Icons.swap_horiz_outlined, m.Icons.swap_horiz_sharp),
  _Varian(m.Icons.upload_file_rounded, m.Icons.upload_file_outlined, m.Icons.upload_file_sharp),
  _Varian(m.Icons.volunteer_activism_rounded, m.Icons.volunteer_activism_outlined, m.Icons.volunteer_activism_sharp),
  _Varian(m.Icons.wifi_rounded, m.Icons.wifi_outlined, m.Icons.wifi_sharp),
  _Varian(m.Icons.work_rounded, m.Icons.work_outlined, m.Icons.work_sharp),
];
