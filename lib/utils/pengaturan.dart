import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mode tema aplikasi.
///  - sistem : mengikuti pengaturan HP (terang / gelap biasa)
///  - terang : selalu terang
///  - gelap  : selalu gelap (abu gelap)
///  - amoled : selalu gelap dengan latar hitam pekat
enum ModeTema { sistem, terang, gelap, amoled }

/// Gaya ikon di seluruh aplikasi.
///  - bawaan    : ikon membulat (gaya awal aplikasi)
///  - minimalis : ikon garis tipis (outlined)
///  - tegas     : ikon bersudut (sharp)
enum GayaIkon { bawaan, minimalis, tegas }

/// Pengaturan tampilan yang disimpan di HP (SharedPreferences).
/// Dipakai lewat satu objek global [pengaturan]. Setiap perubahan langsung
/// menyegarkan seluruh aplikasi dan tersimpan otomatis.
class PengaturanTampilan extends ChangeNotifier {
  /// Hijau neon gaya Opsi B (AMOLED Neon)
  static const int aksenBawaan = 0xFFC6F432;
  static const ModeTema modeBawaan = ModeTema.amoled;

  /// Naikkan angka ini kalau tampilan bawaan diganti lagi di versi berikutnya
  static const int _versiTema = 2;

  ModeTema mode = modeBawaan;
  int aksen = aksenBawaan;
  GayaIkon gayaIkon = GayaIkon.bawaan;

  /// Kalau true, ikon otomatis minimalis saat tema gelap / AMOLED
  /// (hanya kalau gaya ikon di atas masih "bawaan").
  bool ikonMinimalisDiGelap = true;

  SharedPreferences? _prefs;

  /// Gaya ikon yang benar-benar dipakai saat ini.
  GayaIkon gayaIkonEfektif(bool temaGelap) {
    if (temaGelap && ikonMinimalisDiGelap && gayaIkon == GayaIkon.bawaan) {
      return GayaIkon.minimalis;
    }
    return gayaIkon;
  }

  Future<void> muat() async {
    try {
      final p = await SharedPreferences.getInstance();
      _prefs = p;
      mode = _ambilEnum(ModeTema.values, p.getString('tema_mode'), mode);
      aksen = p.getInt('tema_aksen') ?? aksen;
      gayaIkon =
          _ambilEnum(GayaIkon.values, p.getString('tema_gaya_ikon'), gayaIkon);
      ikonMinimalisDiGelap =
          p.getBool('tema_ikon_min_gelap') ?? ikonMinimalisDiGelap;

      // Sekali saja setelah pembaruan: pindah ke tampilan baru (Opsi B).
      // Setelah itu pilihan pengguna di layar Tampilan tetap dihormati.
      if ((p.getInt('tema_versi') ?? 0) < _versiTema) {
        mode = modeBawaan;
        aksen = aksenBawaan;
        await p.setInt('tema_versi', _versiTema);
        await p.setString('tema_mode', mode.name);
        await p.setInt('tema_aksen', aksen);
      }
    } catch (_) {
      // Kalau gagal membaca, pakai nilai bawaan
    }
  }

  T _ambilEnum<T extends Enum>(List<T> nilai, String? nama, T bawaan) {
    for (final n in nilai) {
      if (n.name == nama) return n;
    }
    return bawaan;
  }

  void aturMode(ModeTema baru) {
    mode = baru;
    _simpanDanSegarkan();
  }

  void aturAksen(int warnaArgb) {
    aksen = warnaArgb;
    _simpanDanSegarkan();
  }

  void aturGayaIkon(GayaIkon baru) {
    gayaIkon = baru;
    _simpanDanSegarkan();
  }

  void aturIkonMinimalisDiGelap(bool nilai) {
    ikonMinimalisDiGelap = nilai;
    _simpanDanSegarkan();
  }

  void aturUlang() {
    mode = modeBawaan;
    aksen = aksenBawaan;
    gayaIkon = GayaIkon.bawaan;
    ikonMinimalisDiGelap = true;
    _simpanDanSegarkan();
  }

  void _simpanDanSegarkan() {
    notifyListeners();
    final p = _prefs;
    if (p == null) return;
    p.setString('tema_mode', mode.name);
    p.setInt('tema_aksen', aksen);
    p.setString('tema_gaya_ikon', gayaIkon.name);
    p.setBool('tema_ikon_min_gelap', ikonMinimalisDiGelap);
  }
}

final PengaturanTampilan pengaturan = PengaturanTampilan();
