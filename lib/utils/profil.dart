import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Kunci penyimpanan di HP (shared_preferences)
const _kunciSudahLihat = 'sambutan_sudah_dilihat';
const _kunciNama = 'pengguna_nama';

/// Nama panggilan pengguna ('' kalau belum diisi).
/// Layar yang memakainya cukup membungkus dengan ValueListenableBuilder.
final ValueNotifier<String> namaPengguna = ValueNotifier<String>('');

/// Dipanggil sekali di main(): memuat nama panggilan dan mengembalikan
/// true kalau layar sambutan sudah pernah dilihat.
Future<bool> muatProfil() async {
  try {
    final p = await SharedPreferences.getInstance();
    namaPengguna.value = p.getString(_kunciNama) ?? '';
    return p.getBool(_kunciSudahLihat) ?? false;
  } catch (_) {
    return false;
  }
}

/// Menyimpan nama panggilan. Nama kosong = menghapus nama.
Future<void> simpanNama(String nama) async {
  final bersih = nama.trim();
  namaPengguna.value = bersih;
  try {
    final p = await SharedPreferences.getInstance();
    if (bersih.isEmpty) {
      await p.remove(_kunciNama);
    } else {
      await p.setString(_kunciNama, bersih);
    }
  } catch (_) {}
}

/// Menandai bahwa layar sambutan sudah dilihat (tidak muncul lagi).
Future<void> tandaiSambutanSelesai() async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kunciSudahLihat, true);
  } catch (_) {}
}
