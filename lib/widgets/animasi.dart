import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Kumpulan efek animasi yang dipakai di seluruh aplikasi (gaya Opsi B).
///
///  - [TransisiHalus]   : perpindahan halaman (geser + pudar + sedikit zoom)
///  - [Tekan]           : efek "membal" saat sebuah elemen disentuh
///  - [MunculBertahap]  : elemen daftar muncul satu per satu dari bawah
///  - [AngkaBerjalan]   : angka rupiah berhitung naik/turun saat berubah
///
/// Semua efek otomatis dimatikan kalau pengguna menyalakan
/// "Hapus animasi" di pengaturan aksesibilitas HP.

bool _kurangiGerak(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

// ------------------------------------------------------------
// TRANSISI HALAMAN
// ------------------------------------------------------------

/// Dipasang di tema, jadi semua `MaterialPageRoute` di aplikasi ikut memakai
/// efek ini tanpa perlu mengubah kode di tiap layar.
class TransisiHalus extends PageTransitionsBuilder {
  const TransisiHalus();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (_kurangiGerak(context)) {
      return FadeTransition(opacity: animation, child: child);
    }

    final masuk = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final tertutup = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    // Halaman lama bergeser sedikit ke kiri, halaman baru datang dari kanan
    // sambil memudar masuk dan membesar halus.
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.08, 0),
      ).animate(tertutup),
      child: FadeTransition(
        opacity: masuk,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.10, 0),
            end: Offset.zero,
          ).animate(masuk),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1).animate(masuk),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// EFEK TEKAN
// ------------------------------------------------------------

/// Membungkus elemen apa saja supaya mengecil sedikit saat jari menyentuh,
/// lalu membal kembali saat dilepas. Hanya efek visual: aksi tap tetap
/// diurus oleh widget di dalamnya (InkWell, tombol, dll).
class Tekan extends StatefulWidget {
  const Tekan({super.key, required this.child, this.skala = 0.96});

  final Widget child;

  /// Ukuran saat ditekan (0.96 = mengecil 4%).
  final double skala;

  @override
  State<Tekan> createState() => _TekanState();
}

class _TekanState extends State<Tekan> {
  bool _ditekan = false;
  Offset? _awal;

  void _atur(bool nilai) {
    if (_ditekan != nilai) setState(() => _ditekan = nilai);
  }

  @override
  Widget build(BuildContext context) {
    final kurangi = _kurangiGerak(context);
    return Listener(
      onPointerDown: (e) {
        _awal = e.position;
        _atur(true);
      },
      // Kalau jari bergeser (menggulir/menggeser), batalkan efek tekan
      onPointerMove: (e) {
        final awal = _awal;
        if (awal != null && (e.position - awal).distance > 12) _atur(false);
      },
      onPointerUp: (_) => _atur(false),
      onPointerCancel: (_) => _atur(false),
      child: AnimatedScale(
        scale: _ditekan && !kurangi ? widget.skala : 1,
        duration: Duration(milliseconds: _ditekan ? 90 : 280),
        curve: _ditekan ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

// ------------------------------------------------------------
// MUNCUL BERTAHAP
// ------------------------------------------------------------

/// Elemen naik sedikit sambil memudar masuk saat pertama kali tampil.
/// [urutan] membuat jeda bertingkat (item ke-0 duluan, lalu ke-1, dst.).
class MunculBertahap extends StatefulWidget {
  const MunculBertahap({super.key, required this.child, this.urutan = 0});

  final Widget child;
  final int urutan;

  @override
  State<MunculBertahap> createState() => _MunculBertahapState();
}

class _MunculBertahapState extends State<MunculBertahap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final CurvedAnimation _kurva =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  Timer? _jeda;
  bool _mulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_mulai) return;
    _mulai = true;
    if (_kurangiGerak(context)) {
      _c.value = 1;
      return;
    }
    // Hanya 10 item pertama yang diberi jeda bertingkat; item yang muncul
    // belakangan (saat digulir) langsung beranimasi tanpa menunggu.
    final urutan = widget.urutan < 10 ? widget.urutan : 0;
    _jeda = Timer(Duration(milliseconds: urutan * 45), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _jeda?.cancel();
    _kurva.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _kurva,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(_kurva),
        child: widget.child,
      ),
    );
  }
}

// ------------------------------------------------------------
// ANGKA BERJALAN
// ------------------------------------------------------------

/// Teks angka yang "berhitung" dari nilai lama ke nilai baru.
/// Saat pertama tampil, angka berhitung naik dari 0.
class AngkaBerjalan extends StatelessWidget {
  const AngkaBerjalan({
    super.key,
    required this.nilai,
    required this.format,
    this.style,
  });

  final int nilai;
  final String Function(int) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final kurangi = _kurangiGerak(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: nilai.toDouble()),
      duration: kurangi ? Duration.zero : const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        format(v.round()),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}
