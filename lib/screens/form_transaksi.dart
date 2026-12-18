import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../utils/tema.dart';
import '../widgets/animasi.dart';

/// Satu form untuk tambah dan ubah transaksi.
/// idTransaksi == null -> mode tambah
/// dompetAwal          -> dompet yang langsung terpilih (opsional)
///
/// Tampilan dibuat ringkas supaya muat satu layar: satuan, dompet, dan
/// kategori dipilih lewat pop up, dan tombol Simpan selalu menempel di bawah.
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
  final _keterangan = TextEditingController();
  final _penerima = TextEditingController();
  final _noBukti = TextEditingController();
  // Biaya admin, hanya dipakai untuk tipe 'transfer'
  final _admin = TextEditingController();

  // 'keluar', 'masuk', atau 'transfer'
  String _tipe = 'keluar';
  DateTime _tanggal = DateTime.now();
  int? _kategoriId;
  // Untuk transfer, _dompetId = kartu ASAL dan _dompetTujuanId = kartu TUJUAN
  int? _dompetId;
  int? _dompetTujuanId;

  List<KategoriItem> _daftarKategori = [];
  List<DompetItem> _daftarDompet = [];
  bool _siap = false;
  bool _rincianTerbuka = false;

  bool get _modeUbah => widget.idTransaksi != null;

  int get _nominal => int.tryParse(_harga.text) ?? 0;
  int get _biayaAdmin => int.tryParse(_admin.text) ?? 0;
  double get _jumlahBarang => parseQty(_qty.text) ?? 0;

  // Transfer tidak punya jumlah barang: total = nominal yang dipindahkan
  int get _total =>
      _tipe == 'transfer' ? _nominal : hitungTotal(_jumlahBarang, _nominal);

  @override
  void initState() {
    super.initState();
    _qty.addListener(_segarkan);
    _harga.addListener(_segarkan);
    _satuan.addListener(_segarkan);
    _admin.addListener(_segarkan);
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
        _qty.text = formatQty(t.qty);
        _harga.text = t.hargaSatuan.toString();
        _satuan.text = t.satuan;
        _keterangan.text = t.keterangan;
        _penerima.text = t.penerima;
        _noBukti.text = t.noBukti;
        // Transfer tidak punya kategori; isi dengan kategori pertama supaya
        // aman kalau tipenya diganti lagi menjadi pengeluaran/pemasukan.
        _kategoriId = t.kategoriId ?? kategori.first.id;
        _dompetId = t.dompetId;
        final idTujuan = t.dompetTujuanId;
        _dompetTujuanId =
            dompet.any((d) => d.id == idTujuan) ? idTujuan : null;
        _admin.text = t.biayaAdmin > 0 ? t.biayaAdmin.toString() : '';
        if (t.tipe == 'transfer') {
          _qty.text = '1';
          _harga.text = t.jumlah.toString();
        }
        // Buka "Rincian tambahan" kalau sudah ada isinya
        _rincianTerbuka = t.keterangan.isNotEmpty ||
            t.penerima.isNotEmpty ||
            t.noBukti.isNotEmpty;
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
    _admin.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  // ------------------------------------------------------------
  // Pencarian kecil
  // ------------------------------------------------------------

  DompetItem? _cariDompet(int? id) {
    for (final d in _daftarDompet) {
      if (d.id == id) return d;
    }
    return null;
  }

  KategoriItem? _cariKategori(int? id) {
    for (final k in _daftarKategori) {
      if (k.id == id) return k;
    }
    return null;
  }

  // ------------------------------------------------------------
  // Pop up pilihan
  // ------------------------------------------------------------

  Future<T?> _lembar<T>(Widget Function(BuildContext ctx) isi) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: isi(ctx),
        ),
      ),
    );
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

  Future<void> _pilihSatuan() async {
    final hasil = await _lembar<String>(
      (ctx) => _LembarSatuan(terpilih: _satuan.text.trim()),
    );
    if (hasil != null) _satuan.text = hasil;
  }

  /// Pop up daftar dompet. Mengembalikan id dompet yang dipilih.
  Future<int?> _lembarDompet({
    required String judul,
    required int? terpilih,
    int? kecuali,
  }) {
    final daftar = _daftarDompet.where((d) => d.id != kecuali).toList();
    return _lembar<int>(
      (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                judul,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final d in daftar)
                    ListTile(
                      leading:
                          Icon(ikonDompetDari(d.ikon), color: Color(d.warna)),
                      title: Text(d.nama),
                      trailing: d.id == terpilih
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => Navigator.pop(ctx, d.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pilihDompet() async {
    final id = await _lembarDompet(judul: 'Pilih dompet', terpilih: _dompetId);
    if (id != null) setState(() => _dompetId = id);
  }

  Future<void> _pilihAsal() async {
    final id = await _lembarDompet(judul: 'Dari kartu', terpilih: _dompetId);
    if (id == null) return;
    setState(() {
      _dompetId = id;
      if (_dompetTujuanId == id) _pastikanTujuan();
    });
  }

  Future<void> _pilihTujuan() async {
    final id = await _lembarDompet(
      judul: 'Ke kartu',
      terpilih: _dompetTujuanId,
      kecuali: _dompetId, // kartu asal tidak ditawarkan sebagai tujuan
    );
    if (id != null) setState(() => _dompetTujuanId = id);
  }

  Future<void> _pilihKategori() async {
    // Hasil: id kategori, atau -1 kalau memilih "Kategori baru"
    final hasil = await _lembar<int>(
      (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.65,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih kategori',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in _daftarKategori)
                    ChoiceChip(
                      avatar: Icon(ikonKategoriDari(k.ikon), size: 18),
                      label: Text(k.nama),
                      selected: _kategoriId == k.id,
                      onSelected: (_) => Navigator.pop(ctx, k.id),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Kategori baru'),
                    onPressed: () => Navigator.pop(ctx, -1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (hasil == null) return;
    if (hasil == -1) {
      await _tambahKategori();
    } else {
      setState(() => _kategoriId = hasil);
    }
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
                              color:
                                  ikon == i ? cs.primary : Colors.transparent,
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

  // ------------------------------------------------------------
  // Tipe, simpan, hapus
  // ------------------------------------------------------------

  /// Pindah tipe transaksi. Saat masuk ke 'transfer', nominal dibawa dari
  /// total sebelumnya dan kartu tujuan dipilihkan otomatis.
  void _gantiTipe(String baru) {
    if (baru == _tipe) return;
    if (baru == 'transfer') {
      final total = _total; // dihitung sebelum _tipe berubah
      _qty.text = '1';
      _harga.text = total > 0 ? total.toString() : '';
    }
    setState(() {
      _tipe = baru;
      if (baru == 'transfer') _pastikanTujuan();
    });
  }

  /// Menjaga kartu tujuan valid: tidak boleh kosong dan tidak boleh sama
  /// dengan kartu asal (kalau ada kartu lain).
  void _pastikanTujuan() {
    if (_dompetTujuanId != null && _dompetTujuanId != _dompetId) return;
    _dompetTujuanId = null;
    for (final d in _daftarDompet) {
      if (d.id != _dompetId) {
        _dompetTujuanId = d.id;
        break;
      }
    }
  }

  Future<void> _simpan() async {
    if (_tipe == 'transfer') {
      await _simpanTransfer();
      return;
    }

    final nama = _namaBarang.text.trim();
    final qty = _jumlahBarang;
    final harga = _nominal;
    // Satuan hanya berlaku untuk pengeluaran; kosong = 'pcs'
    final satuan = (_tipe == 'masuk' || _satuan.text.trim().isEmpty)
        ? 'pcs'
        : _satuan.text.trim();

    if (nama.isEmpty) {
      _pesan('Nama barang wajib diisi');
      return;
    }
    if (qty <= 0) {
      _pesan('Jumlah harus lebih dari 0');
      return;
    }
    if (harga < 1) {
      _pesan('Harga satuan harus lebih dari 0');
      return;
    }
    final total = hitungTotal(qty, harga);
    if (total < 1) {
      _pesan('Total terlalu kecil, naikkan jumlah atau harga');
      return;
    }

    final data = TransaksiCompanion(
      tanggal: Value(_tanggal),
      namaBarang: Value(nama),
      qty: Value(qty),
      hargaSatuan: Value(harga),
      satuan: Value(satuan),
      jumlah: Value(total),
      tipe: Value(_tipe),
      kategoriId: Value<int?>(_kategoriId),
      dompetId: Value(_dompetId!),
      // Bersihkan sisa data transfer kalau transaksi ini tadinya transfer
      dompetTujuanId: const Value<int?>(null),
      biayaAdmin: const Value(0),
      keterangan: Value(_keterangan.text.trim()),
      penerima: Value(_penerima.text.trim()),
      noBukti: Value(_noBukti.text.trim()),
    );

    await database.simpanTransaksi(data, id: widget.idTransaksi);
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _simpanTransfer() async {
    final nominal = _nominal;
    final admin = _biayaAdmin;

    if (_daftarDompet.length < 2) {
      _pesan('Transfer butuh minimal dua kartu. Tambahkan dompet dulu.');
      return;
    }
    if (_dompetId == null) {
      _pesan('Pilih kartu asal');
      return;
    }
    if (_dompetTujuanId == null) {
      _pesan('Pilih kartu tujuan');
      return;
    }
    if (_dompetId == _dompetTujuanId) {
      _pesan('Kartu asal dan kartu tujuan tidak boleh sama');
      return;
    }
    if (nominal < 1) {
      _pesan('Nominal transfer harus lebih dari 0');
      return;
    }

    // Keperluan boleh kosong; judul bawaan "Transfer"
    final nama =
        _namaBarang.text.trim().isEmpty ? 'Transfer' : _namaBarang.text.trim();

    final data = TransaksiCompanion(
      tanggal: Value(_tanggal),
      namaBarang: Value(nama),
      qty: const Value(1.0),
      hargaSatuan: Value(nominal),
      satuan: const Value('pcs'),
      jumlah: Value(nominal),
      tipe: const Value('transfer'),
      kategoriId: const Value<int?>(null),
      dompetId: Value(_dompetId!),
      dompetTujuanId: Value<int?>(_dompetTujuanId),
      biayaAdmin: Value(admin),
      keterangan: Value(_keterangan.text.trim()),
      penerima: const Value(''),
      noBukti: Value(_noBukti.text.trim()),
    );

    await database.simpanTransaksi(data, id: widget.idTransaksi);
    if (!mounted) return;
    Navigator.pop(context);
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

  // ------------------------------------------------------------
  // Tampilan
  // ------------------------------------------------------------

  static const SizedBox _jarak = SizedBox(height: 12);

  Widget _kolomJumlah() {
    return TextField(
      controller: _qty,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [FormatDesimal(maxDesimal: 3)],
      decoration: const InputDecoration(
        labelText: 'Jumlah',
        hintText: '0,5',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _kolomUang(String label) {
    return TextField(
      controller: _harga,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        labelText: label,
        prefixText: 'Rp ',
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _kotakTotal({
    required bool transfer,
    required Color latar,
    required Color teks,
  }) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: teks.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                transfer ? 'NOMINAL TRANSFER' : 'TOTAL',
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 12,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Flexible(
                child: AngkaBerjalan(
                  nilai: _total,
                  format: (v) => 'Rp${angkaRibuan(v)}',
                  style: TextStyle(
                    fontFamily: hurufAngka,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: teks,
                  ),
                ),
              ),
            ],
          ),
          if (transfer && _biayaAdmin > 0) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  'Keluar dari kartu asal (+ admin)',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
                ),
                const Spacer(),
                Text(
                  'Rp${angkaRibuan(_total + _biayaAdmin)}',
                  style: TextStyle(
                    fontFamily: hurufAngka,
                    color: teks,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final keluar = _tipe == 'keluar';
    final transfer = _tipe == 'transfer';

    // Warna kotak total sesuai tipe
    final Color teksTotal = transfer
        ? cs.tertiary
        : (keluar ? warnaKeluarDari(context) : cs.primary);
    final Color latarTotal = teksTotal.withValues(alpha: 0.10);

    final dompet = _cariDompet(_dompetId);
    final tujuan = _cariDompet(_dompetTujuanId);
    final kategori = _cariKategori(_kategoriId);
    final satuanTampil =
        _satuan.text.trim().isEmpty ? 'pcs' : _satuan.text.trim();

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
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  // ------ ISI FORM (bisa digulir kalau layar pendek) ------
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ---------- TIPE ----------
                          SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: 'keluar',
                                label: Text('Keluar'),
                              ),
                              ButtonSegment(
                                value: 'masuk',
                                label: Text('Masuk'),
                              ),
                              ButtonSegment(
                                value: 'transfer',
                                label: Text('Transfer'),
                              ),
                            ],
                            selected: {_tipe},
                            onSelectionChanged: (s) => _gantiTipe(s.first),
                          ),
                          const SizedBox(height: 16),

                          // ---------- NAMA BARANG ----------
                          TextField(
                            controller: _namaBarang,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              labelText: transfer
                                  ? 'Keperluan (opsional)'
                                  : (keluar
                                      ? 'Nama barang / keperluan'
                                      : 'Sumber pemasukan'),
                              hintText: transfer
                                  ? 'Contoh: Tarik tunai'
                                  : (keluar
                                      ? 'Contoh: Kertas HVS A4, Galon air'
                                      : 'Contoh: Dana operasional bulan ini'),
                              prefixIcon:
                                  const Icon(Icons.shopping_bag_rounded),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          _jarak,

                          // ---------- JUMLAH / SATUAN / HARGA ----------
                          if (keluar) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 2, child: _kolomJumlah()),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 3,
                                  child: _KolomPilihan(
                                    label: 'Satuan',
                                    nilai: satuanTampil,
                                    onTap: _pilihSatuan,
                                  ),
                                ),
                              ],
                            ),
                            _jarak,
                            _kolomUang('Harga per $satuanTampil'),
                          ] else if (transfer) ...[
                            _kolomUang('Nominal transfer'),
                            _jarak,
                            TextField(
                              controller: _admin,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Biaya admin (opsional)',
                                prefixText: 'Rp ',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ] else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 2, child: _kolomJumlah()),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 3,
                                  child: _kolomUang('Nominal'),
                                ),
                              ],
                            ),
                          _jarak,

                          // ---------- TOTAL OTOMATIS ----------
                          _kotakTotal(
                            transfer: transfer,
                            latar: latarTotal,
                            teks: teksTotal,
                          ),
                          _jarak,

                          // ---------- TANGGAL + DOMPET / KARTU ----------
                          if (transfer) ...[
                            if (_daftarDompet.length < 2)
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: cs.outlineVariant),
                                ),
                                child: const Text(
                                  'Transfer butuh minimal dua kartu. '
                                  'Tambahkan dompet baru dulu di layar utama.',
                                ),
                              )
                            else
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _KolomPilihan(
                                      label: 'Dari kartu',
                                      nilai: dompet?.nama ?? '-',
                                      ikon: dompet == null
                                          ? null
                                          : ikonDompetDari(dompet.ikon),
                                      warnaIkon: dompet == null
                                          ? null
                                          : Color(dompet.warna),
                                      onTap: _pilihAsal,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _KolomPilihan(
                                      label: 'Ke kartu',
                                      nilai: tujuan?.nama ?? '-',
                                      ikon: tujuan == null
                                          ? null
                                          : ikonDompetDari(tujuan.ikon),
                                      warnaIkon: tujuan == null
                                          ? null
                                          : Color(tujuan.warna),
                                      onTap: _pilihTujuan,
                                    ),
                                  ),
                                ],
                              ),
                            _jarak,
                            _KolomPilihan(
                              label: 'Tanggal',
                              nilai: DateFormat('EEEE, d MMMM y', 'id_ID')
                                  .format(_tanggal),
                              ikon: Icons.calendar_month_rounded,
                              tanpaPanah: true,
                              onTap: _pilihTanggal,
                            ),
                          ] else ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _KolomPilihan(
                                    label: 'Tanggal',
                                    nilai: DateFormat('d MMM y', 'id_ID')
                                        .format(_tanggal),
                                    ikon: Icons.calendar_month_rounded,
                                    tanpaPanah: true,
                                    onTap: _pilihTanggal,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 6,
                                  child: _KolomPilihan(
                                    label: 'Dompet',
                                    nilai: dompet?.nama ?? '-',
                                    ikon: dompet == null
                                        ? null
                                        : ikonDompetDari(dompet.ikon),
                                    warnaIkon: dompet == null
                                        ? null
                                        : Color(dompet.warna),
                                    onTap: _pilihDompet,
                                  ),
                                ),
                              ],
                            ),
                            _jarak,
                            // ---------- KATEGORI ----------
                            _KolomPilihan(
                              label: 'Kategori',
                              nilai: kategori?.nama ?? '-',
                              ikon: kategori == null
                                  ? null
                                  : ikonKategoriDari(kategori.ikon),
                              onTap: _pilihKategori,
                            ),
                          ],

                          // ---------- RINCIAN TAMBAHAN (dilipat) ----------
                          Theme(
                            data: Theme.of(context).copyWith(
                              dividerColor: Colors.transparent,
                            ),
                            child: ExpansionTile(
                              initiallyExpanded: _rincianTerbuka,
                              tilePadding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              childrenPadding:
                                  const EdgeInsets.only(bottom: 8),
                              title: const Text('Rincian tambahan (opsional)'),
                              children: [
                                if (!transfer) ...[
                                  TextField(
                                    controller: _penerima,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'Penerima / toko',
                                      prefixIcon:
                                          Icon(Icons.storefront_rounded),
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                  _jarak,
                                ],
                                TextField(
                                  controller: _noBukti,
                                  decoration: const InputDecoration(
                                    labelText: 'No. bukti / nota',
                                    prefixIcon:
                                        Icon(Icons.receipt_long_rounded),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                _jarak,
                                TextField(
                                  controller: _keterangan,
                                  maxLines: 2,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: const InputDecoration(
                                    labelText: 'Catatan tambahan',
                                    alignLabelWithHint: true,
                                    prefixIcon: Icon(Icons.notes_rounded),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ------ TOMBOL SIMPAN (selalu terlihat di bawah) ------
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Tekan(
                      child: FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          _simpan();
                        },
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
                  ),
                ],
              ),
            ),
    );
  }
}

// ------------------------------------------------------------
// Kolom yang membuka pop up saat diketuk
// ------------------------------------------------------------

class _KolomPilihan extends StatelessWidget {
  const _KolomPilihan({
    required this.label,
    required this.nilai,
    required this.onTap,
    this.ikon,
    this.warnaIkon,
    this.tanpaPanah = false,
  });

  final String label;
  final String nilai;
  final VoidCallback onTap;
  final IconData? ikon;
  final Color? warnaIkon;
  final bool tanpaPanah;

  @override
  Widget build(BuildContext context) {
    return Tekan(
      skala: 0.97,
      child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: ikon == null ? null : Icon(ikon, color: warnaIkon),
          suffixIcon:
              tanpaPanah ? null : const Icon(Icons.arrow_drop_down_rounded),
        ),
        child: Text(
          nilai,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Pop up pilihan satuan
// ------------------------------------------------------------

class _LembarSatuan extends StatefulWidget {
  const _LembarSatuan({required this.terpilih});

  final String terpilih;

  @override
  State<_LembarSatuan> createState() => _LembarSatuanState();
}

class _LembarSatuanState extends State<_LembarSatuan> {
  // Pilihan cepat satuan; pengguna tetap bisa mengetik satuan lain
  static const List<String> _satuanUmum = [
    'pcs',
    'kg',
    'gram',
    'liter',
    'dus',
    'pak',
    'botol',
    'galon',
    'meter',
    'lembar',
    'sak',
    'roll',
  ];

  final _lain = TextEditingController();

  @override
  void dispose() {
    _lain.dispose();
    super.dispose();
  }

  void _pakaiLain() {
    final v = _lain.text.trim();
    if (v.isNotEmpty) Navigator.pop(context, v);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih satuan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final u in _satuanUmum)
                ChoiceChip(
                  label: Text(u),
                  selected: widget.terpilih.toLowerCase() == u,
                  onSelected: (_) => Navigator.pop(context, u),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _lain,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _pakaiLain(),
                  decoration: const InputDecoration(
                    labelText: 'Satuan lain',
                    hintText: 'Contoh: ikat, set, rim',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _pakaiLain,
                child: const Text('Pakai'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
