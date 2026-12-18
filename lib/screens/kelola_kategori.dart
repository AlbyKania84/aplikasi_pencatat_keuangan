import 'package:material_ui/material_ui.dart' hide Icon;

import '../data/database.dart';
import '../data/ikon_data.dart';
import '../utils/ikon.dart';
import '../widgets/animasi.dart';

/// Layar untuk menambah, mengubah (nama + ikon), dan menghapus kategori.
class KelolaKategori extends StatefulWidget {
  const KelolaKategori({super.key});

  @override
  State<KelolaKategori> createState() => _KelolaKategoriState();
}

class _KelolaKategoriState extends State<KelolaKategori> {
  List<KategoriItem> _daftar = [];
  Map<int, int> _jumlah = {}; // idKategori -> jumlah transaksi
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final daftar = await database.ambilKategori();
    final jumlah = await database.hitungPerKategori();
    if (!mounted) return;
    setState(() {
      _daftar = daftar;
      _jumlah = jumlah;
      _memuat = false;
    });
  }

  void _pesan(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teks)),
    );
  }

  // ------------------------------------------------------------
  // TAMBAH
  // ------------------------------------------------------------
  Future<void> _tambah() async {
    final hasil = await _dialogForm(
      judul: 'Kategori baru',
      nama: '',
      ikon: 5,
    );
    if (hasil == null) return;

    final nama = hasil.$1.trim();
    if (nama.isEmpty) {
      _pesan('Nama kategori tidak boleh kosong.');
      return;
    }
    if (_daftar.any((k) => k.nama.toLowerCase() == nama.toLowerCase())) {
      _pesan('Kategori "$nama" sudah ada.');
      return;
    }
    await database.tambahKategori(nama, hasil.$2);
    await _muat();
  }

  // ------------------------------------------------------------
  // UBAH
  // ------------------------------------------------------------
  Future<void> _ubah(KategoriItem k) async {
    final hasil = await _dialogForm(
      judul: 'Ubah kategori',
      nama: k.nama,
      ikon: k.ikon,
    );
    if (hasil == null) return;

    final galat = await database.ubahKategori(k.id, hasil.$1, hasil.$2);
    if (galat != null) _pesan(galat);
    await _muat();
  }

  // ------------------------------------------------------------
  // HAPUS
  // ------------------------------------------------------------
  Future<void> _hapus(KategoriItem k) async {
    if (_daftar.length <= 1) {
      _pesan('Minimal harus ada satu kategori.');
      return;
    }

    final jumlah = _jumlah[k.id] ?? 0;
    final lain = _daftar.where((x) => x.id != k.id).toList();
    int? tujuan;

    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          return AlertDialog(
            title: Text('Hapus "${k.nama}"?'),
            content: jumlah == 0
                ? const Text('Kategori ini belum dipakai transaksi apa pun.')
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$jumlah transaksi memakai kategori ini. '
                          'Pindahkan ke kategori:',
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final x in lain)
                              ChoiceChip(
                                avatar: Icon(ikonKategoriDari(x.ikon), size: 18),
                                label: Text(x.nama),
                                selected: tujuan == x.id,
                                onSelected: (_) =>
                                    setD(() => tujuan = x.id),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: (jumlah > 0 && tujuan == null)
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: Text(jumlah > 0 ? 'Pindahkan & hapus' : 'Hapus'),
              ),
            ],
          );
        },
      ),
    );
    if (ya != true) return;

    final galat = await database.hapusKategori(k.id, pindahKe: tujuan);
    _pesan(galat ?? 'Kategori "${k.nama}" dihapus.');
    await _muat();
  }

  // ------------------------------------------------------------
  // DIALOG FORM (dipakai untuk tambah dan ubah)
  // Mengembalikan (nama, nomorIkon) atau null kalau dibatalkan.
  // ------------------------------------------------------------
  Future<(String, int)?> _dialogForm({
    required String judul,
    required String nama,
    required int ikon,
  }) {
    final kontrol = TextEditingController(text: nama);
    var pilih = ikon;

    return showDialog<(String, int)>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return StatefulBuilder(
          builder: (ctx, setD) {
            return AlertDialog(
              title: Text(judul),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: kontrol,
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
                            onTap: () => setD(() => pilih = i),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: pilih == i
                                    ? cs.primaryContainer
                                    : cs.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: pilih == i
                                      ? cs.primary
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                ikonKategori[i],
                                color: pilih == i
                                    ? cs.onPrimaryContainer
                                    : cs.onSurfaceVariant,
                              ),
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
                  onPressed: () => Navigator.pop(ctx, (kontrol.text, pilih)),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------
  // TAMPILAN
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambah,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kategori baru'),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: _daftar.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Text(
                      'Ketuk kategori untuk mengubah nama dan ikonnya. '
                      'Kalau kategori yang dihapus sudah dipakai transaksi, '
                      'transaksinya dipindahkan dulu ke kategori lain.',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12.5,
                      ),
                    ),
                  );
                }

                final k = _daftar[i - 1];
                final n = _jumlah[k.id] ?? 0;

                return MunculBertahap(
                  key: ValueKey('kat-${k.id}'),
                  urutan: i,
                  child: Tekan(
                  child: Card(
                  clipBehavior: Clip.antiAlias,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: InkWell(
                    onTap: () => _ubah(k),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: cs.outline.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Icon(
                              ikonKategoriDari(k.ikon),
                              size: 20,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  k.nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  n == 0 ? 'Belum dipakai' : '$n transaksi',
                                  style: TextStyle(
                                    color: cs.onSurfaceVariant,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Ubah',
                            icon: const Icon(Icons.edit_rounded),
                            onPressed: () => _ubah(k),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            icon: Icon(Icons.delete_rounded, color: cs.error),
                            onPressed: () => _hapus(k),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ),
                  ),
                );
              },
            ),
    );
  }
}
