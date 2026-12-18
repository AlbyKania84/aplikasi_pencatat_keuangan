import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../widgets/kartu_dompet.dart';
import 'potong_foto.dart';
import '../utils/ikon.dart';
import '../widgets/animasi.dart';

// Warna tambahan: merah dan hitam (ditaruh setelah palet bawaan).
const int _warnaMerah = 0xFFC62828;
const int _warnaHitam = 0xFF1C1C1E;
final List<int> _palet = [
  ...paletWarna,
  for (final w in const [_warnaMerah, _warnaHitam])
    if (!paletWarna.contains(w)) w,
];

/// Satu form untuk tambah dan ubah dompet.
/// idDompet == null  -> mode tambah
/// idDompet != null  -> mode ubah
class FormDompet extends StatefulWidget {
  const FormDompet({super.key, this.idDompet});

  final int? idDompet;

  @override
  State<FormDompet> createState() => _FormDompetState();
}

class _FormDompetState extends State<FormDompet> {
  final _nama = TextEditingController();
  final _keterangan = TextEditingController();
  final _saldoAwal = TextEditingController(text: '0');

  String _jenis = 'ewallet';
  int _warna = paletWarna[1];
  int _ikon = 2;
  bool _siap = false;

  // Foto latar kartu (hasil potongan). _fotoAsli = foto yang baru dipilih,
  // disimpan sementara supaya posisinya bisa diatur ulang selama form terbuka.
  Uint8List? _foto;
  Uint8List? _fotoAsli;
  bool _fotoBerubah = false;

  bool get _modeUbah => widget.idDompet != null;

  @override
  void initState() {
    super.initState();
    // Setiap ketikan memperbarui pratinjau kartu
    _nama.addListener(_segarkan);
    _keterangan.addListener(_segarkan);
    _saldoAwal.addListener(_segarkan);
    _muat();
  }

  void _segarkan() => setState(() {});

  Future<void> _muat() async {
    if (_modeUbah) {
      final d = await database.ambilSatuDompet(widget.idDompet!);
      final foto = await database.ambilFotoDompet(widget.idDompet!);
      if (!mounted) return;
      setState(() {
        _foto = foto;
        _nama.text = d.nama;
        _keterangan.text = d.keterangan;
        _saldoAwal.text = d.saldoAwal.toString();
        _jenis = d.jenis;
        _warna = d.warna;
        _ikon = d.ikon;
        _siap = true;
      });
    } else {
      setState(() => _siap = true);
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _keterangan.dispose();
    _saldoAwal.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    if (nama.isEmpty) {
      _pesan('Nama dompet wajib diisi');
      return;
    }
    final data = DompetCompanion(
      nama: Value(nama),
      jenis: Value(_jenis),
      keterangan: Value(_keterangan.text.trim()),
      warna: Value(_warna),
      ikon: Value(_ikon),
      saldoAwal: Value(int.tryParse(_saldoAwal.text) ?? 0),
    );
    final id = await database.simpanDompet(data, id: widget.idDompet);
    if (_fotoBerubah) {
      if (_foto == null) {
        await database.hapusFotoDompet(id);
      } else {
        await database.simpanFotoDompet(id, _foto!);
      }
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  /// Pilih foto dari galeri, lalu buka layar untuk memotong dan mengatur posisi.
  Future<void> _pilihFoto() async {
    try {
      final hasil = await FilePicker.pickFiles(type: FileType.image);
      if (hasil.isEmpty || hasil.first.path == null) return;
      final bytes = await File(hasil.first.path!).readAsBytes();
      await _potongFoto(bytes);
    } catch (e) {
      _pesan('Gagal membuka foto: $e');
    }
  }

  Future<void> _potongFoto(Uint8List bytes) async {
    if (!mounted) return;
    final hasil = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => PotongFoto(bytes: bytes)),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _fotoAsli = bytes;
      _foto = hasil;
      _fotoBerubah = true;
    });
  }

  void _hapusFoto() {
    setState(() {
      _foto = null;
      _fotoAsli = null;
      _fotoBerubah = true;
    });
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus dompet?'),
        content: Text('Dompet "${_nama.text}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    final galat = await database.hapusDompet(widget.idDompet!);
    if (!mounted) return;
    if (galat != null) {
      _pesan(galat);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Dompet' : 'Dompet Baru'),
        actions: [
          if (_modeUbah)
            IconButton(
              onPressed: _hapus,
              tooltip: 'Hapus dompet',
              icon: const Icon(Icons.delete_rounded),
            ),
        ],
      ),
      body: !_siap
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ---------- PRATINJAU ----------
                SizedBox(
                  height: 180,
                  child: KartuDompet(
                    nama: _nama.text.trim(),
                    jenis: _jenis,
                    keterangan: _keterangan.text.trim(),
                    saldo: int.tryParse(_saldoAwal.text) ?? 0,
                    warna: _warna,
                    ikon: _ikon,
                    foto: _foto,
                  ),
                ),
                const SizedBox(height: 24),

                // ---------- NAMA ----------
                TextField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama dompet',
                    hintText: 'Contoh: DANA, BCA, Kas Tunai',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------- JENIS ----------
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'tunai',
                      label: Text('Tunai'),
                      icon: Icon(Icons.payments_rounded),
                    ),
                    ButtonSegment(
                      value: 'bank',
                      label: Text('Bank'),
                      icon: Icon(Icons.account_balance_rounded),
                    ),
                    ButtonSegment(
                      value: 'ewallet',
                      label: Text('E-Wallet'),
                      icon: Icon(Icons.account_balance_wallet_rounded),
                    ),
                  ],
                  selected: {_jenis},
                  onSelectionChanged: (s) => setState(() => _jenis = s.first),
                ),
                const SizedBox(height: 16),

                // ---------- KETERANGAN ----------
                TextField(
                  controller: _keterangan,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan / nomor (opsional)',
                    hintText: 'Contoh: 0812 •••• 3456',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------- SALDO AWAL ----------
                TextField(
                  controller: _saldoAwal,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Saldo awal',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),

                // ---------- WARNA ----------
                Text('Warna kartu',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final w in _palet)
                      GestureDetector(
                        onTap: () => setState(() => _warna = w),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Color(w),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _warna == w
                                  ? cs.onSurface
                                  : (Color(w).computeLuminance() < 0.05
                                      ? cs.outlineVariant
                                      : Colors.transparent),
                              width: 3,
                            ),
                          ),
                          child: _warna == w
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 22)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // ---------- FOTO KARTU ----------
                Text('Foto kartu',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Opsional. Foto dari galeri dipakai sebagai latar kartu '
                  'menggantikan warna.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pilihFoto,
                      icon: const Icon(Icons.photo_library_rounded),
                      label: Text(
                        _foto == null ? 'Pilih foto dari galeri' : 'Ganti foto',
                      ),
                    ),
                    if (_foto != null)
                      OutlinedButton.icon(
                        onPressed: () => _potongFoto(_fotoAsli ?? _foto!),
                        icon: const Icon(Icons.crop_rounded),
                        label: const Text('Atur posisi'),
                      ),
                    if (_foto != null)
                      OutlinedButton.icon(
                        onPressed: _hapusFoto,
                        icon: const Icon(Icons.hide_image_rounded),
                        label: const Text('Hapus foto'),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // ---------- IKON ----------
                Text('Ikon', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < ikonDompet.length; i++)
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => _ikon = i),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: _ikon == i
                                ? cs.primaryContainer
                                : cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _ikon == i
                                  ? cs.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            ikonDompet[i],
                            color: _ikon == i
                                ? cs.onPrimaryContainer
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 32),

                Tekan(
                  child: FilledButton.icon(
                    onPressed: _simpan,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Simpan'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
