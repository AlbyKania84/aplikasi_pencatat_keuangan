import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database.dart';
import '../utils/ikon.dart';

/// Layar untuk mencadangkan seluruh data ke satu file, dan memulihkannya
/// di perangkat lain (atau di perangkat yang sama setelah pasang ulang).
class BackupRestore extends StatefulWidget {
  const BackupRestore({super.key});

  @override
  State<BackupRestore> createState() => _BackupRestoreState();
}

class _BackupRestoreState extends State<BackupRestore> {
  bool _sibuk = false;
  int? _jumlahTransaksi;
  int? _jumlahDompet;

  @override
  void initState() {
    super.initState();
    _muatJumlah();
  }

  // ---------------------------------------------------------------
  // Pembantu
  // ---------------------------------------------------------------

  Future<int?> _hitung(String tabel) async {
    try {
      final baris = await database
          .customSelect('SELECT COUNT(*) AS n FROM $tabel')
          .getSingle();
      return baris.read<int>('n');
    } catch (_) {
      return null;
    }
  }

  Future<void> _muatJumlah() async {
    final t = await _hitung('transaksi');
    final d = await _hitung('dompet');
    if (!mounted) return;
    setState(() {
      _jumlahTransaksi = t;
      _jumlahDompet = d;
    });
  }

  void _pesan(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  /// Lokasi file database yang sedang dipakai aplikasi (dibaca langsung
  /// dari SQLite, jadi tidak perlu menebak nama atau folder).
  Future<String> _jalurDatabase() async {
    final baris = await database.customSelect('PRAGMA database_list').get();
    for (final b in baris) {
      final nama = b.read<String>('name');
      final file = b.read<String>('file');
      if (nama == 'main' && file.isNotEmpty) return file;
    }
    throw Exception('Lokasi database tidak ditemukan');
  }

  /// Menyalin database yang sedang jalan ke file baru yang konsisten.
  Future<void> _salinKe(String tujuan) async {
    final f = File(tujuan);
    if (await f.exists()) await f.delete();
    final aman = tujuan.replaceAll("'", "''");
    try {
      await database.customStatement("VACUUM INTO '$aman'");
    } catch (_) {
      // Cadangan: gabungkan log WAL dulu, lalu salin file biasa.
      await database.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
      await File(await _jalurDatabase()).copy(tujuan);
    }
  }

  // ---------------------------------------------------------------
  // Buat cadangan
  // ---------------------------------------------------------------

  Future<void> _buatCadangan() async {
    setState(() => _sibuk = true);
    try {
      final folder = await getTemporaryDirectory();
      final stempel = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final jalur =
          '${folder.path}${Platform.pathSeparator}catatan_keuangan_$stempel.db';
      await _salinKe(jalur);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(jalur)],
          subject: 'Cadangan Catatan Keuangan',
          text: 'Cadangan Catatan Keuangan ($stempel)',
        ),
      );
    } catch (e) {
      _pesan('Gagal membuat cadangan: $e');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  // ---------------------------------------------------------------
  // Pulihkan dari file cadangan
  // ---------------------------------------------------------------

  /// Memeriksa kepala file SQLite. Mengembalikan pesan kesalahan,
  /// atau null kalau file tampak sah.
  Future<String?> _periksaFile(File sumber) async {
    final raf = await sumber.open();
    final Uint8List kepala;
    try {
      kepala = await raf.read(100);
    } finally {
      await raf.close();
    }
    if (kepala.length < 100) {
      return 'File terlalu kecil, bukan file cadangan yang sah.';
    }
    final tanda = String.fromCharCodes(kepala.sublist(0, 15));
    if (tanda != 'SQLite format 3') {
      return 'File ini bukan file cadangan Catatan Keuangan.';
    }
    // Versi skema disimpan di byte 60-63 (urutan big-endian).
    final versi = ByteData.sublistView(kepala, 60, 64).getUint32(0, Endian.big);
    if (versi == 0) {
      return 'File ini bukan file cadangan Catatan Keuangan.';
    }
    if (versi > database.schemaVersion) {
      return 'Cadangan ini dibuat oleh versi aplikasi yang lebih baru. '
          'Perbarui aplikasi di perangkat ini dulu.';
    }
    return null;
  }

  Future<void> _pulihkan() async {
    final hasil = await FilePicker.pickFiles(type: FileType.any);
    if (hasil.isEmpty || hasil.first.path == null) return;
    final sumber = File(hasil.first.path!);

    setState(() => _sibuk = true);
    try {
      final masalah = await _periksaFile(sumber);
      if (masalah != null) {
        _pesan(masalah);
        return;
      }

      if (!mounted) return;
      final lanjut = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pulihkan data?'),
          content: const Text(
            'Semua data di aplikasi ini (dompet, transaksi, kategori, hutang) akan '
            'DIGANTI dengan isi file cadangan. Salinan data saat ini disimpan '
            'otomatis di HP sebagai jaga-jaga.\n\n'
            'Setelah selesai, aplikasi akan ditutup dan perlu dibuka lagi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ya, pulihkan'),
            ),
          ],
        ),
      );
      if (lanjut != true) return;

      final jalurDb = await _jalurDatabase();

      // Simpan salinan data saat ini sebelum ditimpa.
      await _salinKe('$jalurDb.sebelum_pulih');

      // Tutup database, buang berkas pendamping, lalu timpa.
      await database.close();
      for (final akhiran in ['-wal', '-shm', '-journal']) {
        final f = File('$jalurDb$akhiran');
        if (await f.exists()) await f.delete();
      }
      await sumber.copy(jalurDb);

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Data berhasil dipulihkan'),
          content: const Text(
            'Aplikasi akan ditutup. Buka kembali aplikasi untuk melihat '
            'data hasil pemulihan.',
          ),
          actions: [
            FilledButton(
              onPressed: () => SystemNavigator.pop(),
              child: const Text('Tutup aplikasi'),
            ),
          ],
        ),
      );
    } catch (e) {
      _pesan('Gagal memulihkan data: $e');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  // ---------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final teks = Theme.of(context).textTheme;

    final ringkas = (_jumlahTransaksi == null || _jumlahDompet == null)
        ? 'Data di aplikasi ini akan ikut dicadangkan semuanya.'
        : 'Saat ini ada $_jumlahDompet dompet dan $_jumlahTransaksi transaksi.';

    return Scaffold(
      appBar: AppBar(title: const Text('Cadangkan & Pulihkan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pindah ke perangkat lain',
                    style:
                        teks.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aplikasi ini belum memakai akun, jadi data tersimpan di '
                    'HP ini saja. Untuk memindahkannya:\n\n'
                    '1. Di HP lama, tekan "Buat cadangan", lalu kirim file '
                    'ke diri sendiri (WhatsApp, Google Drive, atau email).\n'
                    '2. Di HP baru, pasang aplikasi, simpan file cadangan, '
                    'lalu tekan "Pulihkan dari file cadangan" dan pilih file '
                    'itu.',
                    style: teks.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ringkas,
                    style: teks.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _sibuk ? null : _buatCadangan,
            icon: const Icon(Icons.upload_file_rounded),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Buat cadangan & bagikan'),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _sibuk ? null : _pulihkan,
            icon: const Icon(Icons.restore_rounded),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Pulihkan dari file cadangan'),
            ),
          ),
          if (_sibuk) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
          const SizedBox(height: 24),
          Text(
            'Catatan: file cadangan berisi seluruh data keuangan Anda tanpa '
            'sandi. Simpan dan kirim hanya ke tempat yang aman. Memulihkan '
            'data akan mengganti semua data di aplikasi ini.',
            style: teks.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
