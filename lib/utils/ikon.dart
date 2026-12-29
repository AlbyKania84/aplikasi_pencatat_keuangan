import 'package:material_ui/material_ui.dart' as m;

import 'pengaturan.dart';

/// Pengganti widget Icon bawaan. Bentuk ikon mengikuti pilihan "Paket ikon"
/// di layar Tampilan, jadi semua ikon di aplikasi berubah sekaligus tanpa
/// mengubah kode di tiap layar.
///
/// Paket yang tersedia (lihat [GayaIkon]):
///  - bawaan    : Material membulat (isi)
///  - minimalis : Material garis
///  - tegas     : Material bersudut
///  - ios       : gaya iPhone, garis tipis   (font cupertino_icons)
///  - iosIsi    : gaya iPhone, isi           (font cupertino_icons)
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
          ikonDalamGaya(asli, gaya),
          size: size,
          color: color,
          semanticLabel: semanticLabel,
          textDirection: textDirection,
        );
      },
    );
  }
}

/// Ikon dengan paket tertentu (tidak mengikuti pengaturan). Dipakai untuk
/// pratinjau tiap paket di layar Tampilan.
class IkonGaya extends m.StatelessWidget {
  const IkonGaya(this.icon, this.gaya, {super.key, this.size, this.color});

  final m.IconData icon;
  final GayaIkon gaya;
  final double? size;
  final m.Color? color;

  @override
  m.Widget build(m.BuildContext context) =>
      m.Icon(ikonDalamGaya(icon, gaya), size: size, color: color);
}

const String _ff = 'CupertinoIcons';
const String _fp = 'cupertino_icons';

class _Varian {
  const _Varian(
    this.rounded,
    this.outlined,
    this.sharp,
    this.ios,
    this.iosIsi, {
    this.polos,
  });

  final m.IconData rounded;
  final m.IconData outlined;
  final m.IconData sharp;
  final m.IconData ios;
  final m.IconData iosIsi;
  final m.IconData? polos;
}

/// Mengubah ikon ke paket yang dipilih. Ikon yang tidak dikenal dibiarkan
/// apa adanya.
m.IconData ikonDalamGaya(m.IconData asli, GayaIkon gaya) {
  if (gaya == GayaIkon.bawaan) return asli;
  final varian = _peta[asli.codePoint];
  if (varian == null) return asli;
  switch (gaya) {
    case GayaIkon.bawaan:
      return asli;
    case GayaIkon.minimalis:
      return varian.outlined;
    case GayaIkon.tegas:
      return varian.sharp;
    case GayaIkon.ios:
      return varian.ios;
    case GayaIkon.iosIsi:
      return varian.iosIsi;
  }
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

// Daftar ikon yang dipakai aplikasi dan semua gayanya:
//   membulat, garis, bersudut, iOS garis, iOS isi.
// Kalau menambah ikon baru di kode, tambahkan juga barisnya di sini supaya
// ikut berganti paket (kalau tidak, ikon itu tetap tampil apa adanya).
const List<_Varian> _daftar = [
  _Varian(
    m.Icons.account_balance_rounded,
    m.Icons.account_balance_outlined,
    m.Icons.account_balance_sharp,
    m.IconData(0xf8b5, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8b5, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.account_balance_wallet_rounded,
    m.Icons.account_balance_wallet_outlined,
    m.Icons.account_balance_wallet_sharp,
    m.IconData(0xf616, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf617, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.add_card_rounded,
    m.Icons.add_card_outlined,
    m.Icons.add_card_sharp,
    m.IconData(0xf779, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf77a, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.add_rounded,
    m.Icons.add_outlined,
    m.Icons.add_sharp,
    m.IconData(0xf489, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf489, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.add_circle_rounded,
    m.Icons.add_circle_outlined,
    m.Icons.add_circle_sharp,
    m.IconData(0xf48a, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf48b, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.apps_rounded,
    m.Icons.apps_outlined,
    m.Icons.apps_sharp,
    m.IconData(0xf804, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf805, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.arrow_drop_down_rounded,
    m.Icons.arrow_drop_down_outlined,
    m.Icons.arrow_drop_down_sharp,
    m.IconData(0xf5d5, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5d5, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.backup_rounded,
    m.Icons.backup_outlined,
    m.Icons.backup_sharp,
    m.IconData(0xf8c6, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8c7, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.bar_chart_rounded,
    m.Icons.bar_chart_outlined,
    m.Icons.bar_chart_sharp,
    m.IconData(0xf5c5, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5c6, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.bolt_rounded,
    m.Icons.bolt_outlined,
    m.Icons.bolt_sharp,
    m.IconData(0xf593, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf598, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.build_rounded,
    m.Icons.build_outlined,
    m.Icons.build_sharp,
    m.IconData(0xf8a0, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8a1, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.calendar_month_rounded,
    m.Icons.calendar_month_outlined,
    m.Icons.calendar_month_sharp,
    m.IconData(0xf5b0, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5b0, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.campaign_rounded,
    m.Icons.campaign_outlined,
    m.Icons.campaign_sharp,
    m.IconData(0xf7eb, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf7ec, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.category_rounded,
    m.Icons.category_outlined,
    m.Icons.category_sharp,
    m.IconData(0xf804, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf805, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.check_rounded,
    m.Icons.check_outlined,
    m.Icons.check_sharp,
    m.IconData(0xf3fd, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf3fd, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.check_circle_rounded,
    m.Icons.check_circle_outlined,
    m.Icons.check_circle_sharp,
    m.IconData(0xf3fe, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf3ff, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.checkroom_rounded,
    m.Icons.checkroom_outlined,
    m.Icons.checkroom_sharp,
    m.IconData(0xf48c, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf48d, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.chevron_left_rounded,
    m.Icons.chevron_left_outlined,
    m.Icons.chevron_left_sharp,
    m.IconData(0xf3d2, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf3d2, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.chevron_right_rounded,
    m.Icons.chevron_right_outlined,
    m.Icons.chevron_right_sharp,
    m.IconData(0xf3d3, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf3d3, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.child_care_rounded,
    m.Icons.child_care_outlined,
    m.Icons.child_care_sharp,
    m.IconData(0xf7e3, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf7e4, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.cleaning_services_rounded,
    m.Icons.cleaning_services_outlined,
    m.Icons.cleaning_services_sharp,
    m.IconData(0xf7e8, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf7e8, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.code_rounded,
    m.Icons.code_outlined,
    m.Icons.code_sharp,
    m.IconData(0xf5dd, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5dd, fontFamily: _ff, fontPackage: _fp), polos: m.Icons.code,
  ),
  _Varian(
    m.Icons.colorize_rounded,
    m.Icons.colorize_outlined,
    m.Icons.colorize_sharp,
    m.IconData(0xf666, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf665, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.construction_rounded,
    m.Icons.construction_outlined,
    m.Icons.construction_sharp,
    m.IconData(0xf6a9, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf6aa, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.content_copy_rounded,
    m.Icons.content_copy_outlined,
    m.Icons.content_copy_sharp,
    m.IconData(0xf634, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf635, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.copy_rounded,
    m.Icons.copy_outlined,
    m.Icons.copy_sharp,
    m.IconData(0xf634, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf635, fontFamily: _ff, fontPackage: _fp), polos: m.Icons.copy,
  ),
  _Varian(
    m.Icons.credit_card_rounded,
    m.Icons.credit_card_outlined,
    m.Icons.credit_card_sharp,
    m.IconData(0xf616, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf617, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.crop_rounded,
    m.Icons.crop_outlined,
    m.Icons.crop_sharp,
    m.IconData(0xf618, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf618, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.date_range_rounded,
    m.Icons.date_range_outlined,
    m.Icons.date_range_sharp,
    m.IconData(0xf5b0, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5b0, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.delete_rounded,
    m.Icons.delete_outlined,
    m.Icons.delete_sharp,
    m.IconData(0xf4c4, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf4c5, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.description_rounded,
    m.Icons.description_outlined,
    m.Icons.description_sharp,
    m.IconData(0xf638, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf639, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.directions_car_rounded,
    m.Icons.directions_car_outlined,
    m.Icons.directions_car_sharp,
    m.IconData(0xf36f, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf36f, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.donut_large_rounded,
    m.Icons.donut_large_outlined,
    m.Icons.donut_large_sharp,
    m.IconData(0xf5c7, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5c8, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.edit_rounded,
    m.Icons.edit_outlined,
    m.Icons.edit_sharp,
    m.IconData(0xf37e, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf37e, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.edit_note_rounded,
    m.Icons.edit_note_outlined,
    m.Icons.edit_note_sharp,
    m.IconData(0xf73c, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf73c, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.favorite_rounded,
    m.Icons.favorite_outlined,
    m.Icons.favorite_sharp,
    m.IconData(0xf443, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf443, fontFamily: _ff, fontPackage: _fp), polos: m.Icons.favorite,
  ),
  _Varian(
    m.Icons.favorite_outline_rounded,
    m.Icons.favorite_outline_outlined,
    m.Icons.favorite_outline_sharp,
    m.IconData(0xf442, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf442, fontFamily: _ff, fontPackage: _fp), polos: m.Icons.favorite_outline,
  ),
  _Varian(
    m.Icons.file_download_rounded,
    m.Icons.file_download_outlined,
    m.Icons.file_download_sharp,
    m.IconData(0xf4fb, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf4ec, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.fitness_center_rounded,
    m.Icons.fitness_center_outlined,
    m.Icons.fitness_center_sharp,
    m.IconData(0xf7f6, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf7f7, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.flight_rounded,
    m.Icons.flight_outlined,
    m.Icons.flight_sharp,
    m.IconData(0xf4d4, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf4d4, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.groups_rounded,
    m.Icons.groups_outlined,
    m.Icons.groups_sharp,
    m.IconData(0xf47b, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf47c, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.handyman_rounded,
    m.Icons.handyman_outlined,
    m.Icons.handyman_sharp,
    m.IconData(0xf8a0, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8a1, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.handshake_rounded,
    m.Icons.handshake_outlined,
    m.Icons.handshake_sharp,
    m.IconData(0xf47b, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf47c, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.hide_image_rounded,
    m.Icons.hide_image_outlined,
    m.Icons.hide_image_sharp,
    m.IconData(0xf662, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf663, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.home_rounded,
    m.Icons.home_outlined,
    m.Icons.home_sharp,
    m.IconData(0xf447, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf6ca, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.home_work_rounded,
    m.Icons.home_work_outlined,
    m.Icons.home_work_sharp,
    m.IconData(0xf8e3, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8e4, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.info_rounded,
    m.Icons.info_outlined,
    m.Icons.info_sharp,
    m.IconData(0xf44c, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf6cf, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.inventory_2_rounded,
    m.Icons.inventory_2_outlined,
    m.Icons.inventory_2_sharp,
    m.IconData(0xf61b, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf61c, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.local_gas_station_rounded,
    m.Icons.local_gas_station_outlined,
    m.Icons.local_gas_station_sharp,
    m.IconData(0xf672, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf673, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.local_shipping_rounded,
    m.Icons.local_shipping_outlined,
    m.Icons.local_shipping_sharp,
    m.IconData(0xf733, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf734, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.mail_outline_rounded,
    m.Icons.mail_outline_outlined,
    m.Icons.mail_outline_sharp,
    m.IconData(0xf422, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf423, fontFamily: _ff, fontPackage: _fp), polos: m.Icons.mail_outline,
  ),
  _Varian(
    m.Icons.medical_services_rounded,
    m.Icons.medical_services_outlined,
    m.Icons.medical_services_sharp,
    m.IconData(0xf584, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf585, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.menu_book_rounded,
    m.Icons.menu_book_outlined,
    m.Icons.menu_book_sharp,
    m.IconData(0xf3e7, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf3e8, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.more_horiz_rounded,
    m.Icons.more_horiz_outlined,
    m.Icons.more_horiz_sharp,
    m.IconData(0xf46a, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf46a, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.north_east_rounded,
    m.Icons.north_east_outlined,
    m.Icons.north_east_sharp,
    m.IconData(0xf534, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf534, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.notes_rounded,
    m.Icons.notes_outlined,
    m.Icons.notes_sharp,
    m.IconData(0xf84b, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf84b, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.open_with_rounded,
    m.Icons.open_with_outlined,
    m.Icons.open_with_sharp,
    m.IconData(0xf8f8, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8f8, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.palette_rounded,
    m.Icons.palette_outlined,
    m.Icons.palette_sharp,
    m.IconData(0xf72e, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf72f, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.payments_rounded,
    m.Icons.payments_outlined,
    m.Icons.payments_sharp,
    m.IconData(0xf8ea, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8eb, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.person_rounded,
    m.Icons.person_outlined,
    m.Icons.person_sharp,
    m.IconData(0xf47d, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf47e, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.person_outline_rounded,
    m.Icons.person_outline_outlined,
    m.Icons.person_outline_sharp,
    m.IconData(0xf47d, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf47d, fontFamily: _ff, fontPackage: _fp), polos: m.Icons.person_outline,
  ),
  _Varian(
    m.Icons.pets_rounded,
    m.Icons.pets_outlined,
    m.Icons.pets_sharp,
    m.IconData(0xf479, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf47a, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.phone_android_rounded,
    m.Icons.phone_android_outlined,
    m.Icons.phone_android_sharp,
    m.IconData(0xf8cf, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8cf, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.photo_library_rounded,
    m.Icons.photo_library_outlined,
    m.Icons.photo_library_sharp,
    m.IconData(0xf76a, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf768, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.print_rounded,
    m.Icons.print_outlined,
    m.Icons.print_sharp,
    m.IconData(0xf786, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf787, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.qr_code_2_rounded,
    m.Icons.qr_code_2_outlined,
    m.Icons.qr_code_2_sharp,
    m.IconData(0xf78c, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf78c, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.receipt_long_rounded,
    m.Icons.receipt_long_outlined,
    m.Icons.receipt_long_sharp,
    m.IconData(0xf638, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf639, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.restart_alt_rounded,
    m.Icons.restart_alt_outlined,
    m.Icons.restart_alt_sharp,
    m.IconData(0xf21c, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf21c, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.restaurant_rounded,
    m.Icons.restaurant_outlined,
    m.Icons.restaurant_sharp,
    m.IconData(0xf3f7, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5c2, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.restore_rounded,
    m.Icons.restore_outlined,
    m.Icons.restore_sharp,
    m.IconData(0xf4be, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf403, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.savings_rounded,
    m.Icons.savings_outlined,
    m.Icons.savings_sharp,
    m.IconData(0xf4e1, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf4e2, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.school_rounded,
    m.Icons.school_outlined,
    m.Icons.school_sharp,
    m.IconData(0xf3e7, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf3e8, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.shopping_bag_rounded,
    m.Icons.shopping_bag_outlined,
    m.Icons.shopping_bag_sharp,
    m.IconData(0xf57e, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf581, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.shopping_cart_rounded,
    m.Icons.shopping_cart_outlined,
    m.Icons.shopping_cart_sharp,
    m.IconData(0xf3f7, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5c1, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.smartphone_rounded,
    m.Icons.smartphone_outlined,
    m.Icons.smartphone_sharp,
    m.IconData(0xf8cf, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8cf, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.south_west_rounded,
    m.Icons.south_west_outlined,
    m.Icons.south_west_sharp,
    m.IconData(0xf4ef, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf4ef, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.sports_esports_rounded,
    m.Icons.sports_esports_outlined,
    m.Icons.sports_esports_sharp,
    m.IconData(0xf43a, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf43b, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.storefront_rounded,
    m.Icons.storefront_outlined,
    m.Icons.storefront_sharp,
    m.IconData(0xf8b5, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf8b5, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.swap_horiz_rounded,
    m.Icons.swap_horiz_outlined,
    m.Icons.swap_horiz_sharp,
    m.IconData(0xf50b, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf50b, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.table_view_rounded,
    m.Icons.table_view_outlined,
    m.Icons.table_view_sharp,
    m.IconData(0xf844, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf847, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.touch_app_rounded,
    m.Icons.touch_app_outlined,
    m.Icons.touch_app_sharp,
    m.IconData(0xf6af, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf6b0, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.upload_file_rounded,
    m.Icons.upload_file_outlined,
    m.Icons.upload_file_sharp,
    m.IconData(0xf528, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf529, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.volunteer_activism_rounded,
    m.Icons.volunteer_activism_outlined,
    m.Icons.volunteer_activism_sharp,
    m.IconData(0xf6bc, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf6bd, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.wifi_rounded,
    m.Icons.wifi_outlined,
    m.Icons.wifi_sharp,
    m.IconData(0xf89b, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf89b, fontFamily: _ff, fontPackage: _fp),
  ),
  _Varian(
    m.Icons.work_rounded,
    m.Icons.work_outlined,
    m.Icons.work_sharp,
    m.IconData(0xf5a1, fontFamily: _ff, fontPackage: _fp),
    m.IconData(0xf5a2, fontFamily: _ff, fontPackage: _fp),
  ),
];
