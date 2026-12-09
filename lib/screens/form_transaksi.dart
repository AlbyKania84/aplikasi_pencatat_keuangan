import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';

/// Satu form untuk tambah dan ubah transaksi.
/// idTransaksi == null -> mode tambah
/// dompetAwal          -> dompet yang langsung terpilih (opsional)
class FormTransaksi extends StatefulWidget {
  const FormTransaksi({super.key, this.idTransaksi, this.dompetAwal});

  final int? idTransaksi;
  final int? dompetAwal;

  @override
  State<FormTransaksi> createState() => _FormTransaksiState();
}

class _FormTransaksiState extends State<FormTransaksi> {
  final _namaBarang = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _harga = TextEditingController();
  final _satuan = TextEditingController(text: 'pcs');

  // Pilihan cepat satuan; pengguna tetap bisa mengetik satuan lain
  static const List<String> _satuanUmum = [
    'pcs',
    'kg',
    'liter',
    'dus',
    'pak',
    'botol',
    'galon',
    'meter',
  ];
  final _keterangan = TextEditingController();
  final _penerima = TextEditingController();
  final _noBukti = TextEditingController();

  String _tipe = 'keluar';
  DateTime _tanggal = DateTime.now();
  int? _kategoriId;
  int? _dompetId;

  List<KategoriItem> _daftarKategori = [];
  List<DompetItem> _daftarDompet = [];
  bool _siap = false;

  bool get _modeUbah => widget.idTransaksi != null;

  int get _total =>
      (int.tryParse(_qty.text) ?? 0) * (int.tryParse(_harga.text) ?? 0);

  @override
  void initState() {
    super.initState();
    _qty.addListener(_segarkan);
    _harga.addListener(_segarkan);
    _satuan.addListener(_segarkan);
    _muat();
  }

  void _segarkan() => setState(() {});

  Future<void> _muat() async {
    final kategori = await database.ambilKategori();
    final dompet = await database.ambilDompet();
    TransaksiItem? t;
    if (_modeUbah) {
      t = await database.ambilTransaksi(widget.idTransaksi!);
    }
    if (!mounted) return;

    setState(() {
      _daftarKategori = kategori;
      _daftarDompet = dompet;

      if (t != null) {
        _tipe = t.tipe;
        _tanggal = t.tanggal;
        _namaBarang.text = t.namaBarang;
        _qty.text = t.qty.toString();
        _harga.text = t.hargaSatuan.toString();
        _satuan.text = t.satuan;
        _keterangan.text = t.keterangan;
        _penerima.text = t.penerima;
        _noBukti.text = t.noBukti;
        _kategoriId = t.kategoriId;
        _dompetId = t.dompetId;
      } else {
        _kategoriId = kategori.first.id;
        final awalAda = dompet.any((d) => d.id == widget.dompetAwal);
        _dompetId = awalAda ? widget.dompetAwal : dompet.first.id;
      }
      _siap = true;
    });
  }

  @override
  void dispose() {
    _namaBarang.dispose();
    _qty.dispose();
    _harga.dispose();
    _satuan.dispose();
    _keterangan.dispose();
    _penerima.dispose();
    _noBukti.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Future<void> _simpan() async {
    final nama = _namaBarang.text.trim();
    final qty = int.tryParse(_qty.text) ?? 0;
    final harga = int.tryParse(_harga.text) ?? 0;
    // Satuan hanya berlaku untuk pengeluaran; kosong = 'pcs'
    final satuan = (_tipe == 'masuk' || _satuan.text.trim().isEmpty)
        ? 'pcs'
        : _satuan.text.trim();

    if (nama.isEmpty) {
      _pesan('Nama barang wajib diisi');
      return;
    }
    if (qty < 1) {
      _pesan('Jumlah barang minimal 1');
      return;
    }
    if (harga < 1) {
      _pesan('Harga satuan harus lebih dari 0');
      return;
    }

    final data = TransaksiCompanion(
      tanggal: Value(_tanggal),
      namaBarang: Value(nama),
      qty: Value(qty),
      hargaSatuan: Value(harga),
      satuan: Value(satuan),
      jumlah: Value(qty * harga),
      tipe: Value(_tipe),
      kategoriId: Value(_kategoriId!),
      dompetId: Value(_dompetId!),
      keterangan: Value(_keterangan.text.trim()),
      penerima: Value(_penerima.text.trim()),
      noBukti: Value(_noBukti.text.trim()),
    );

    await database.simpanTransaksi(data, id: widget.idTransaksi);
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _tambahKategori() async {
    final cs = Theme.of(context).colorScheme;
    final nama = TextEditingController();
    var ikon = 5;

    final hasil = await showDialog<(String, int)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Kategori baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nama,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama kategori',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Ikon'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < ikonKategori.length; i++)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setDialog(() => ikon = i),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: ikon == i
                                ? cs.primaryContainer
                                : cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: ikon == i
                                  ? cs.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Icon(ikonKategori[i], size: 22),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final n = nama.text.trim();
                if (n.isEmpty) return;
                Navigator.pop(ctx, (n, ikon));
              },
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );

    if (hasil == null) return;
    final id = await database.tambahKategori(hasil.$1, hasil.$2);
    final daftar = await database.ambilKategori();
    if (!mounted) return;
    setState(() {
      _daftarKategori = daftar;
      _kategoriId = id;
    });
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('"${_namaBarang.text}" akan dihapus permanen.'),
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
    await database.hapusTransaksi(widget.idTransaksi!);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final keluar = _tipe == 'keluar';

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Transaksi' : 'Catat Transaksi'),
        actions: [
          if (_modeUbah)
            IconButton(
              onPressed: _hapus,
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_rounded),
            ),
        ],
      ),
      body: !_siap
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ---------- TIPE ----------
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'keluar',
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.north_east_rounded),
                    ),
                    ButtonSegment(
                      value: 'masuk',
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.south_west_rounded),
                    ),
                  ],
                  selected: {_tipe},
                  onSelectionChanged: (s) => setState(() => _tipe = s.first),
                ),
                const SizedBox(height: 20),

                // ---------- NAMA BARANG ----------
                TextField(
                  controller: _namaBarang,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: keluar
                        ? 'Nama barang / keperluan'
                        : 'Sumber pemasukan',
                    hintText: keluar
                        ? 'Contoh: Kertas HVS A4, Galon air'
                        : 'Contoh: Dana operasional bulan ini',
                    prefixIcon: const Icon(Icons.shopping_bag_rounded),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------- JUMLAH + SATUAN + HARGA ----------
                if (keluar) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: TextField(
                          controller: _qty,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Jumlah',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _satuan,
                          decoration: const InputDecoration(
                            labelText: 'Satuan',
                            hintText: 'pcs, kg, liter...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final u in _satuanUmum)
                        ChoiceChip(
                          label: Text(u),
                          selected:
                              _satuan.text.trim().toLowerCase() == u,
                          onSelected: (_) => _satuan.text = u,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _harga,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: _satuan.text.trim().isEmpty
                          ? 'Harga satuan'
                          : 'Harga per ${_satuan.text.trim()}',
                      prefixText: 'Rp ',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: TextField(
                          controller: _qty,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Jumlah',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _harga,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Nominal',
                            prefixText: 'Rp ',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),

                // ---------- TOTAL OTOMATIS ----------
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: keluar ? cs.errorContainer : cs.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(
                          color: keluar
                              ? cs.onErrorContainer
                              : cs.onPrimaryContainer,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        rupiah(_total),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: keluar
                              ? cs.onErrorContainer
                              : cs.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ---------- TANGGAL ----------
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _pilihTanggal,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal',
                      prefixIcon: Icon(Icons.calendar_month_rounded),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      DateFormat('EEEE, d MMMM y', 'id_ID').format(_tanggal),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ---------- DOMPET ----------
                Text('Dompet', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in _daftarDompet)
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

                // ---------- KATEGORI ----------
                Text('Kategori', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final k in _daftarKategori)
                      ChoiceChip(
                        avatar: Icon(ikonKategoriDari(k.ikon), size: 18),
                        label: Text(k.nama),
                        selected: _kategoriId == k.id,
                        onSelected: (_) => setState(() => _kategoriId = k.id),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Kategori baru'),
                      onPressed: _tambahKategori,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ---------- RINCIAN TAMBAHAN ----------
                TextField(
                  controller: _penerima,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Penerima / toko (opsional)',
                    prefixIcon: Icon(Icons.storefront_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noBukti,
                  decoration: const InputDecoration(
                    labelText: 'No. bukti / nota (opsional)',
                    prefixIcon: Icon(Icons.receipt_long_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _keterangan,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Catatan tambahan (opsional)',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 28),

                FilledButton.icon(
                  onPressed: _simpan,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Simpan'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
