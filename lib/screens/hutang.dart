import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../utils/format.dart';
import '../utils/ikon.dart';
import '../utils/tema.dart';
import '../widgets/animasi.dart';
import 'form_hutang.dart';

String _tgl(DateTime t) => DateFormat('d MMM y', 'id_ID').format(t);

/// Hutang saya = harus dibayar (warna keluar); piutang = akan diterima.
Color _warnaJenis(BuildContext context, bool piutang) => piutang
    ? Theme.of(context).colorScheme.primary
    : warnaKeluarDari(context);

enum _Saring { semua, hutang, piutang, lunas }

/// Halaman hutang piutang:
///  - hutang  : saya meminjam ke orang lain
///  - piutang : orang lain meminjam ke saya
/// Tidak memengaruhi saldo dompet.
class HalamanHutang extends StatefulWidget {
  const HalamanHutang({super.key});

  @override
  State<HalamanHutang> createState() => _HalamanHutangState();
}

class _HalamanHutangState extends State<HalamanHutang> {
  final Stream<List<CatatanHutang>> _stream = database.pantauHutang();
  _Saring _saring = _Saring.semua;

  void _tambah() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormHutang(
          jenisAwal: _saring == _Saring.piutang ? 'piutang' : 'hutang',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hutang & Piutang')),
      body: StreamBuilder<List<CatatanHutang>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Gagal memuat catatan.'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _isi(snap.data!);
        },
      ),
    );
  }

  Widget _isi(List<CatatanHutang> semua) {
    final cs = Theme.of(context).colorScheme;

    var sisaHutang = 0;
    var sisaPiutang = 0;
    for (final c in semua) {
      if (c.piutang) {
        sisaPiutang += c.sisa;
      } else {
        sisaHutang += c.sisa;
      }
    }

    final cocok = semua.where(
      (c) => switch (_saring) {
        _Saring.semua => true,
        _Saring.hutang => !c.piutang,
        _Saring.piutang => c.piutang,
        _Saring.lunas => c.lunas,
      },
    );
    // Yang belum lunas selalu di atas
    final tampil = [
      ...cocok.where((c) => !c.lunas),
      ...cocok.where((c) => c.lunas),
    ];

    return ListView(
      // bawah: ruang untuk menu bawah yang mengambang
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: _KotakTotal(
                judul: 'Hutang saya',
                ikon: Icons.south_west_rounded,
                nilai: sisaHutang,
                piutang: false,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KotakTotal(
                judul: 'Piutang saya',
                ikon: Icons.north_east_rounded,
                nilai: sisaPiutang,
                piutang: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              'CATATAN',
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _tambah,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (s, label) in const [
              (_Saring.semua, 'Semua'),
              (_Saring.hutang, 'Hutang'),
              (_Saring.piutang, 'Piutang'),
              (_Saring.lunas, 'Lunas'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _saring == s,
                onSelected: (_) => setState(() => _saring = s),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (tampil.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Text(
              semua.isEmpty
                  ? 'Belum ada catatan hutang piutang.\nTekan Tambah untuk '
                        'mulai mencatat.'
                  : 'Tidak ada catatan pada pilihan ini.',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          )
        else
          for (var i = 0; i < tampil.length; i++)
            MunculBertahap(
              key: ValueKey('hutang-${tampil[i].hutang.id}'),
              urutan: i,
              child: _BarisHutang(
                catatan: tampil[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailHutang(id: tampil[i].hutang.id),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _KotakTotal extends StatelessWidget {
  const _KotakTotal({
    required this.judul,
    required this.ikon,
    required this.nilai,
    required this.piutang,
  });

  final String judul;
  final IconData ikon;
  final int nilai;
  final bool piutang;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 14, color: cs.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AngkaBerjalan(
            nilai: nilai,
            format: (v) => 'Rp${angkaRibuan(v)}',
            style: TextStyle(
              fontFamily: hurufAngka,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _warnaJenis(context, piutang),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            piutang ? 'belum diterima' : 'belum dibayar',
            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _BarisHutang extends StatelessWidget {
  const _BarisHutang({required this.catatan, required this.onTap});

  final CatatanHutang catatan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final h = catatan.hutang;
    final lewat = catatan.lewatTempo(DateTime.now());
    final warna = catatan.lunas
        ? cs.onSurfaceVariant
        : _warnaJenis(context, catatan.piutang);

    final String status;
    if (catatan.lunas) {
      status = 'Lunas';
    } else if (lewat) {
      status = 'Lewat jatuh tempo ${_tgl(h.jatuhTempo!)}';
    } else if (h.jatuhTempo != null) {
      status = 'Jatuh tempo ${_tgl(h.jatuhTempo!)}';
    } else {
      status = 'Sejak ${_tgl(h.tanggal)}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Tekan(
        child: Material(
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: cs.outlineVariant),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: cs.outline.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Icon(
                      catatan.lunas
                          ? Icons.check_rounded
                          : catatan.piutang
                          ? Icons.north_east_rounded
                          : Icons.south_west_rounded,
                      size: 20,
                      color: warna,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${catatan.piutang ? 'Piutang' : 'Hutang'} · $status',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: lewat
                                ? warnaWaspadaDari(context)
                                : cs.onSurfaceVariant,
                            fontWeight: lewat
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        angkaRibuan(catatan.lunas ? h.jumlah : catatan.sisa),
                        style: TextStyle(
                          fontFamily: hurufAngka,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: warna,
                        ),
                      ),
                      if (!catatan.lunas && catatan.terbayar > 0)
                        Text(
                          'dari ${angkaRibuan(h.jumlah)}',
                          style: TextStyle(
                            fontFamily: hurufAngka,
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// DETAIL SATU CATATAN + RIWAYAT PEMBAYARAN
// ------------------------------------------------------------

class DetailHutang extends StatefulWidget {
  const DetailHutang({super.key, required this.id});

  final int id;

  @override
  State<DetailHutang> createState() => _DetailHutangState();
}

class _DetailHutangState extends State<DetailHutang> {
  final Stream<List<CatatanHutang>> _stream = database.pantauHutang();

  Future<bool> _konfirmasi(String judul, String isi) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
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
    return ya == true;
  }

  Future<void> _hapus(CatatanHutang c) async {
    final ya = await _konfirmasi(
      'Hapus catatan?',
      'Catatan "${c.hutang.nama}" dan ${c.bayar.length} pembayarannya akan '
          'dihapus permanen.',
    );
    if (!ya || !mounted) return;
    Navigator.pop(context);
    await database.hapusHutang(c.hutang.id);
  }

  Future<void> _hapusBayar(BayarHutangItem b) async {
    final ya = await _konfirmasi(
      'Hapus pembayaran?',
      'Pembayaran ${rupiah(b.jumlah)} akan dihapus dan sisanya bertambah lagi.',
    );
    if (ya) await database.hapusBayarHutang(b.id);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CatatanHutang>>(
      stream: _stream,
      builder: (context, snap) {
        final c = snap.data
            ?.where((x) => x.hutang.id == widget.id)
            .firstOrNull;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              c == null
                  ? 'Catatan'
                  : c.piutang
                  ? 'Piutang saya'
                  : 'Hutang saya',
            ),
            actions: [
              if (c != null) ...[
                IconButton(
                  tooltip: 'Ubah catatan',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormHutang(catatan: c.hutang),
                    ),
                  ),
                  icon: const Icon(Icons.edit_rounded),
                ),
                IconButton(
                  tooltip: 'Hapus catatan',
                  onPressed: () => _hapus(c),
                  icon: const Icon(Icons.delete_rounded),
                ),
              ],
            ],
          ),
          body: c != null
              ? _isi(c)
              : snap.hasData
              ? const SizedBox.shrink() // baru saja dihapus
              : const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _isi(CatatanHutang c) {
    final cs = Theme.of(context).colorScheme;
    final h = c.hutang;
    final lewat = c.lewatTempo(DateTime.now());
    final warna = _warnaJenis(context, c.piutang);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: latarKartuDari(context),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                h.nama,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                c.lunas ? 'Lunas' : 'Sisa',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
              ),
              AngkaBerjalan(
                nilai: c.lunas ? h.jumlah : c.sisa,
                format: (v) => 'Rp${angkaRibuan(v)}',
                style: TextStyle(
                  fontFamily: hurufAngka,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: c.lunas ? cs.primary : warna,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (c.terbayar / h.jumlah).clamp(0.0, 1.0),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Terbayar ${rupiah(c.terbayar)} dari ${rupiah(h.jumlah)}',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
              ),
              const Divider(height: 28),
              Text('Tanggal pinjam: ${tanggalPanjang(h.tanggal)}'),
              if (h.jatuhTempo != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Jatuh tempo: ${tanggalPanjang(h.jatuhTempo!)}'
                    '${lewat ? ' (sudah lewat)' : ''}',
                    style: lewat
                        ? TextStyle(
                            color: warnaWaspadaDari(context),
                            fontWeight: FontWeight.w700,
                          )
                        : null,
                  ),
                ),
              if (h.keterangan.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(h.keterangan),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!c.lunas)
          FilledButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => _DialogBayar(catatan: c),
            ),
            icon: const Icon(Icons.payments_rounded),
            label: const Text('Catat pembayaran'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
            ),
          ),
        const SizedBox(height: 22),
        Text(
          'RIWAYAT PEMBAYARAN',
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (c.bayar.isEmpty)
          Text(
            'Belum ada pembayaran.',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        for (final b in c.bayar)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              rupiah(b.jumlah),
              style: const TextStyle(
                fontFamily: hurufAngka,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(tanggalPanjang(b.tanggal)),
            trailing: IconButton(
              tooltip: 'Hapus pembayaran',
              onPressed: () => _hapusBayar(b),
              icon: const Icon(Icons.delete_rounded),
            ),
          ),
      ],
    );
  }
}

/// Dialog pembayaran. Nominal awal = sisa, jadi melunasi cukup sekali ketuk.
class _DialogBayar extends StatefulWidget {
  const _DialogBayar({required this.catatan});

  final CatatanHutang catatan;

  @override
  State<_DialogBayar> createState() => _DialogBayarState();
}

class _DialogBayarState extends State<_DialogBayar> {
  late final TextEditingController _jumlah = TextEditingController(
    text: widget.catatan.sisa.toString(),
  );
  DateTime _tanggal = DateTime.now();
  String? _galat;
  bool _menyimpan = false;

  @override
  void dispose() {
    _jumlah.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    _menyimpan = true;
    try {
      final galat = await database.bayarkanHutang(
        widget.catatan.hutang.id,
        int.tryParse(_jumlah.text) ?? 0,
        _tanggal,
      );
      if (!mounted) return;
      if (galat != null) {
        setState(() => _galat = galat);
      } else {
        Navigator.pop(context);
      }
    } finally {
      _menyimpan = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catat pembayaran'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _jumlah,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(15),
            ],
            onSubmitted: (_) => _simpan(),
            decoration: InputDecoration(
              labelText: 'Nominal dibayar',
              prefixText: 'Rp ',
              helperText: 'Sisa ${rupiah(widget.catatan.sisa)}',
              errorText: _galat,
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () async {
              final hasil = await showDatePicker(
                context: context,
                initialDate: _tanggal,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (hasil != null && mounted) setState(() => _tanggal = hasil);
            },
            icon: const Icon(Icons.calendar_month_rounded),
            label: Text(_tgl(_tanggal)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
