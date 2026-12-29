import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:url_launcher/url_launcher.dart';
import '../utils/ikon.dart';

// ====== UBAH BAGIAN INI SESUAI DATA ANDA ======
const String namaAplikasi = 'Catatan Keuangan';
const String versiAplikasi = '1.0.0';
const String namaPembuat = 'Aktype Studio';
const String deskripsiAplikasi =
    'Aplikasi pencatat pemasukan dan pengeluaran kas yang gratis dan '
    'open source. Data tersimpan di perangkat Anda, bisa diekspor ke '
    'spreadsheet, dan bisa dicadangkan kapan saja.';
const String urlGithub = 'https://github.com/AlbyKania84/aplikasi_pencatat_keuangan';
const String emailKontak = 'doniiskha84@gmail.com';
const String lisensi = 'MIT';
// Isi dengan link Saweria / Trakteer / Ko-fi / dll. Kosongkan jika belum ada.
const String urlDonasi = 'https://saweria.co/Doniiskha';
// ===============================================

Future<void> _bukaLink(BuildContext context, String url) async {
  final ok = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tidak bisa membuka tautan')),
    );
  }
}

/// Layar "Tentang aplikasi"
class TentangAplikasi extends StatelessWidget {
  const TentangAplikasi({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gelap = tema.brightness == Brightness.dark;
    final logo = gelap ? 'assets/images/logo_gelap.png' : 'assets/images/logo.png';

    return Scaffold(
      appBar: AppBar(title: const Text('Tentang aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          Center(child: Image.asset(logo, width: 180)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              namaAplikasi,
              style: tema.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 4),
          Center(child: Text('Versi $versiAplikasi')),
          const SizedBox(height: 20),
          Text(deskripsiAplikasi, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Dibuat oleh'),
                  subtitle: const Text(namaPembuat),
                ),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('Kode sumber (GitHub)'),
                  subtitle: const Text(urlGithub),
                  onTap: () => _bukaLink(context, urlGithub),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: const Text('Kontak'),
                  subtitle: const Text(emailKontak),
                  onTap: () => _bukaLink(context, 'mailto:$emailKontak'),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Lisensi'),
                  subtitle: const Text(lisensi),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: namaAplikasi,
                    applicationVersion: versiAplikasi,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (urlDonasi.isNotEmpty)
            FilledButton.icon(
              onPressed: () => tampilkanDukungan(context),
              icon: const Icon(Icons.favorite_outline),
              label: const Text('Dukung pengembangan'),
            ),
        ],
      ),
    );
  }
}

/// Lembar bawah "Dukung / Donasi"
Future<void> tampilkanDukungan(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final tema = Theme.of(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dukung pengembangan',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Aplikasi ini gratis dan open source. Jika terasa bermanfaat, '
                'dukungan Anda membantu aplikasi terus diperbarui. '
                'Terima kasih!',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: urlDonasi.isEmpty
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          _bukaLink(context, urlDonasi);
                        },
                  icon: const Icon(Icons.favorite),
                  label: const Text('Buka halaman donasi'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: urlDonasi.isEmpty
                      ? null
                      : () async {
                          await Clipboard.setData(
                              const ClipboardData(text: urlDonasi));
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                  content: Text('Tautan disalin')),
                            );
                          }
                        },
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin tautan'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
