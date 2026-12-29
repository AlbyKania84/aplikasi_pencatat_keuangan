import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:share_plus/share_plus.dart';

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/export_excel.dart';
import '../utils/ikon.dart';

/// Membuka lembar bawah untuk memilih dompet dan periode, lalu export.
Future<void> tampilkanExportExcel(BuildContext context, {int? dompetAwal}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LembarExport(dompetAwal: dompetAwal),
  );
}

enum _Periode { semua, bulanIni, bulanLalu, pilih }

const Map<IsiExport, String> _labelIsi = {
  IsiExport.rincianSaja: 'Rincian saja',
  IsiExport.denganRangkuman: 'Rincian + rangkuman',
  IsiExport.perKategoriSaja: 'Per kategori saja',
  IsiExport.semua: 'Semua',
};

const Map<IsiExport, String> _ketIsi = {
  IsiExport.rincianSaja:
      'Hanya daftar transaksi lengkap dengan saldo awal, total, dan sisa saldo.',
  IsiExport.denganRangkuman:
      'Daftar transaksi, lalu rangkuman pembelian per barang di bawahnya.',
  IsiExport.perKategoriSaja:
      'Rincian pengeluaran per kategori per bulan, lalu catatan hutang piutang, tanpa daftar transaksi utama.',
  IsiExport.semua:
      'Daftar transaksi, rangkuman per barang, rincian pengeluaran per kategori per bulan, lalu catatan hutang piutang.',
};

class _LembarExport extends StatefulWidget {
  const _LembarExport({this.dompetAwal});
  final int? dompetAwal;

  @override
  State<_LembarExport> createState() => _LembarExportState();
}

class _LembarExportState extends State<_LembarExport> {
  List<DompetItem> _dompet = [];
  int? _dompetId; // null = semua dompet
  _Periode _periode = _Periode.semua;
  IsiExport _pilihanIsi = IsiExport.semua;
  DateTimeRange? _rentang;
  bool _proses = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final daftar = await database.ambilDompet();
    if (!mounted) return;
    setState(() {
      _dompet = daftar;
      if (daftar.any((d) => d.id == widget.dompetAwal)) {
        _dompetId = widget.dompetAwal;
      }
    });
  }

  (DateTime?, DateTime?) _hitungRentang() {
    final kini = DateTime.now();
    switch (_periode) {
      case _Periode.semua:
        return (null, null);
      case _Periode.bulanIni:
        return (
          DateTime(kini.year, kini.month, 1),
          DateTime(kini.year, kini.month + 1, 0),
        );
      case _Periode.bulanLalu:
        return (
          DateTime(kini.year, kini.month - 1, 1),
          DateTime(kini.year, kini.month, 0),
        );
      case _Periode.pilih:
        return (_rentang?.start, _rentang?.end);
    }
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _rentang,
    );
    if (hasil != null) {
      setState(() {
        _rentang = hasil;
        _periode = _Periode.pilih;
      });
    }
  }

  Future<void> _export() async {
    setState(() {
      _proses = true;
      _galat = null;
    });
    try {
      final semua = await database.pantauTransaksi().first;
      final hutang = await database.pantauHutang().first;
      final (dari, sampai) = _hitungRentang();

      final path = await buatFileExcel(
        daftarDompet: _dompet,
        semua: semua,
        hutang: hutang,
        dompetId: _dompetId,
        dari: dari,
        sampai: sampai,
        isi: _pilihanIsi,
      );

      if (path == null) {
        setState(() => _galat = 'Tidak ada data pada pilihan ini.');
        return;
      }

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              path,
              mimeType:
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ),
          ],
          subject: 'Catatan Keuangan',
          text: 'Catatan Keuangan',
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _galat = 'Gagal membuat file: $e');
    } finally {
      if (mounted) setState(() => _proses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final judul = Theme.of(context).textTheme.titleSmall;
    final fTgl = DateFormat('d MMM', 'id_ID');

    final labelPilih = (_rentang == null)
        ? 'Pilih tanggal'
        : '${fTgl.format(_rentang!.start)} - ${fTgl.format(_rentang!.end)}';

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ekspor spreadsheet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 20),

            // ---------- DOMPET ----------
            Text('Dompet', style: judul),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.apps_rounded, size: 18),
                  label: const Text('Semua dompet'),
                  selected: _dompetId == null,
                  onSelected: (_) => setState(() => _dompetId = null),
                ),
                for (final d in _dompet)
                  ChoiceChip(
                    avatar: Icon(
                      ikonDompetDari(d.ikon),
                      size: 18,
                      color: Color(d.warna),
                    ),
                    label: Text(d.nama),
                    selected: _dompetId == d.id,
                    onSelected: (_) => setState(() => _dompetId = d.id),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // ---------- PERIODE ----------
            Text('Periode', style: judul),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Semua tanggal'),
                  selected: _periode == _Periode.semua,
                  onSelected: (_) => setState(() => _periode = _Periode.semua),
                ),
                ChoiceChip(
                  label: const Text('Bulan ini'),
                  selected: _periode == _Periode.bulanIni,
                  onSelected: (_) =>
                      setState(() => _periode = _Periode.bulanIni),
                ),
                ChoiceChip(
                  label: const Text('Bulan lalu'),
                  selected: _periode == _Periode.bulanLalu,
                  onSelected: (_) =>
                      setState(() => _periode = _Periode.bulanLalu),
                ),
                ChoiceChip(
                  avatar: const Icon(Icons.date_range_rounded, size: 18),
                  label: Text(labelPilih),
                  selected: _periode == _Periode.pilih,
                  onSelected: (_) => _pilihTanggal(),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ---------- ISI LAPORAN ----------
            Text('Isi laporan', style: judul),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in IsiExport.values)
                  ChoiceChip(
                    label: Text(_labelIsi[o]!),
                    selected: _pilihanIsi == o,
                    onSelected: (_) => setState(() => _pilihanIsi = o),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _ketIsi[_pilihanIsi]!,
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
            ),
            const SizedBox(height: 24),

            if (_galat != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_galat!, style: TextStyle(color: cs.error)),
              ),

            FilledButton.icon(
              onPressed: _proses ? null : _export,
              icon: _proses
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.file_download_rounded),
              label: Text(_proses ? 'Membuat file...' : 'Ekspor & bagikan'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Setelah file dibuat, pilih tujuan: Google Sheets atau Drive, '
              'WhatsApp, atau Files (simpan di HP).',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }
}
