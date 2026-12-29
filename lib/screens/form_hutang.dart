import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../widgets/animasi.dart';

/// Satu form untuk tambah dan ubah catatan hutang piutang.
/// catatan == null  -> mode tambah
class FormHutang extends StatefulWidget {
  const FormHutang({super.key, this.catatan, this.jenisAwal = 'hutang'});

  final HutangItem? catatan;
  final String jenisAwal;

  @override
  State<FormHutang> createState() => _FormHutangState();
}

class _FormHutangState extends State<FormHutang> {
  late final TextEditingController _nama;
  late final TextEditingController _jumlah;
  late final TextEditingController _keterangan;
  late String _jenis;
  late DateTime _tanggal;
  DateTime? _jatuhTempo;
  String? _galatNama;
  String? _galatJumlah;
  bool _menyimpan = false;

  bool get _modeUbah => widget.catatan != null;

  @override
  void initState() {
    super.initState();
    final c = widget.catatan;
    _nama = TextEditingController(text: c?.nama ?? '');
    _jumlah = TextEditingController(text: c?.jumlah.toString() ?? '');
    _keterangan = TextEditingController(text: c?.keterangan ?? '');
    _jenis = c?.jenis ?? widget.jenisAwal;
    _tanggal = c?.tanggal ?? DateTime.now();
    _jatuhTempo = c?.jatuhTempo;
  }

  @override
  void dispose() {
    _nama.dispose();
    _jumlah.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (hasil != null && mounted) setState(() => _tanggal = hasil);
  }

  Future<void> _pilihJatuhTempo() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _jatuhTempo ?? _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (hasil != null && mounted) setState(() => _jatuhTempo = hasil);
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    final jumlah = int.tryParse(_jumlah.text) ?? 0;
    setState(() {
      _galatNama = nama.isEmpty ? 'Nama wajib diisi' : null;
      _galatJumlah = jumlah < 1 ? 'Isi nominal lebih dari 0' : null;
    });
    if (_galatNama != null || _galatJumlah != null || _menyimpan) return;

    _menyimpan = true; // cegah catatan ganda karena tombol diketuk dua kali
    try {
      final galat = await database.simpanHutang(
        HutangCompanion(
          jenis: Value(_jenis),
          nama: Value(nama),
          jumlah: Value(jumlah),
          tanggal: Value(_tanggal),
          jatuhTempo: Value(_jatuhTempo),
          keterangan: Value(_keterangan.text.trim()),
        ),
        id: widget.catatan?.id,
      );
      if (!mounted) return;
      if (galat != null) {
        setState(() => _galatJumlah = galat);
      } else {
        Navigator.pop(context);
      }
    } finally {
      _menyimpan = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final piutang = _jenis == 'piutang';

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Catatan' : 'Catatan Baru'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'hutang',
                label: Text('Hutang saya'),
                icon: Icon(Icons.south_west_rounded),
              ),
              ButtonSegment(
                value: 'piutang',
                label: Text('Piutang saya'),
                icon: Icon(Icons.north_east_rounded),
              ),
            ],
            selected: {_jenis},
            onSelectionChanged: (s) => setState(() => _jenis = s.first),
          ),
          const SizedBox(height: 8),
          Text(
            piutang
                ? 'Orang lain meminjam uang ke saya.'
                : 'Saya meminjam uang ke orang lain.',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nama,
            onChanged: (_) {
              if (_galatNama != null) setState(() => _galatNama = null);
            },
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: piutang ? 'Nama peminjam' : 'Meminjam dari siapa',
              hintText: 'Contoh: Budi, Koperasi',
              errorText: _galatNama,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _jumlah,
            onChanged: (_) {
              if (_galatJumlah != null) setState(() => _galatJumlah = null);
            },
            keyboardType: TextInputType.number,
            // dibatasi supaya selalu muat sebagai bilangan bulat
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(15),
            ],
            decoration: InputDecoration(
              labelText: 'Nominal',
              prefixText: 'Rp ',
              errorText: _galatJumlah,
            ),
          ),
          const SizedBox(height: 16),
          _KolomTanggal(
            label: 'Tanggal pinjam',
            nilai: tanggalPanjang(_tanggal),
            onTap: _pilihTanggal,
          ),
          const SizedBox(height: 16),
          _KolomTanggal(
            label: 'Jatuh tempo (opsional)',
            nilai: _jatuhTempo == null ? null : tanggalPanjang(_jatuhTempo!),
            onTap: _pilihJatuhTempo,
            onHapus: _jatuhTempo == null
                ? null
                : () => setState(() => _jatuhTempo = null),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _keterangan,
            textCapitalization: TextCapitalization.sentences,
            maxLines: null,
            decoration: const InputDecoration(
              labelText: 'Keterangan (opsional)',
            ),
          ),
          const SizedBox(height: 28),
          Tekan(
            child: FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Simpan'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Catatan ini tidak mengubah saldo dompet. Kalau uangnya masuk atau '
            'keluar dari dompet, catat juga sebagai transaksi.',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

/// Kolom yang membuka pemilih tanggal saat diketuk.
class _KolomTanggal extends StatelessWidget {
  const _KolomTanggal({
    required this.label,
    required this.nilai,
    required this.onTap,
    this.onHapus,
  });

  final String label;
  final String? nilai;
  final VoidCallback onTap;
  final VoidCallback? onHapus;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: nilai == null,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: onHapus == null
              ? const Icon(Icons.calendar_month_rounded)
              : IconButton(
                  tooltip: 'Kosongkan',
                  onPressed: onHapus,
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
        child: nilai == null ? null : Text(nilai!),
      ),
    );
  }
}
