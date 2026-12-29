# Hutang piutang, menu atas, dan ekspor spreadsheet

**Tujuan:** mengelola uang yang dipinjam dari / dipinjamkan ke orang lain, dan
menyertakannya di laporan ekspor.

**Keputusan (disetujui 30 Des 2026)**
- Menu bawah: Beranda, Anggaran, +, Grafik, Hutang (bisa digeser).
- Satu tombol titik tiga di Beranda: "Ekspor spreadsheet" + semua menu lama.
- Catatan hutang: jenis, nama, nominal, tanggal, jatuh tempo (opsional),
  keterangan. Pembayaran bisa dicicil; sisa dan status dihitung, tidak disimpan.
- Tidak mengubah saldo dompet.
- Ekspor: tabel "CATATAN HUTANG PIUTANG" di bawah rincian per kategori, pada
  pilihan "Per kategori saja" dan "Semua". Mengikuti periode (tanggal catatan),
  tidak mengikuti pilihan dompet. Terbayar/sisa = keadaan saat ekspor.
- Database v7: tabel `hutang` dan `bayar_hutang`; data lama tidak disentuh.

**Pendekatan format**
1. File .xlsx yang dibagikan ke Google Sheets/Drive - dipilih: tanpa internet
   dan tanpa login.
2. Google Sheets API langsung - ditolak: butuh login dan project Google Cloud.
