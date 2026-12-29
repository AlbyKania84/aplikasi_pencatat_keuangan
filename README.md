# 💰 Aplikasi Pencatat Keuangan

Aplikasi mobile berbasis Flutter untuk mempermudah Anda mencatat pengeluaran dan pemasukan harian. Dilengkapi dengan fitur grafik, ekspor data ke spreadsheet, serta manajemen dompet dan kategori yang fleksibel.

## ✨ Fitur Utama

*   📊 **Grafik Bulanan**: Pantau arus kas dan pengeluaran Anda melalui visualisasi grafik yang interaktif.
*   💼 **Multi Dompet (Dompet)**: Kelola keuangan dari berbagai sumber (Tunai, Bank, E-Wallet) dalam satu aplikasi.
*   🏷️ **Kategori Kustom**: Buat dan atur kategori pengeluaran/pemasukan sesuai kebutuhan Anda.
*   🤝 **Hutang Piutang**: Catat uang yang dipinjam atau dipinjamkan, lengkap dengan cicilan dan jatuh tempo.
*   📑 **Ekspor Spreadsheet**: Unduh laporan keuangan Anda dalam format `.xlsx` (Google Sheets, Excel) untuk dianalisis lebih lanjut di PC/Laptop.
*   ☁️ **Backup & Restore**: Amankan data Anda dengan fitur pencadangan lokal dan pulihkan kapan saja.
*   📸 **Lampiran Foto**: Simpan bukti struk atau nota pada setiap transaksi (opsional).

## 🛠️ Teknologi yang Digunakan

*   **Framework**: [Flutter](https://flutter.dev/)
*   **Bahasa**: [Dart](https://dart.dev/)
*   **Database Lokal**: [Drift](https://drift.simonbinder.eu/) (SQLite untuk Flutter)
*   **Manajemen State**: *(Sesuaikan dengan yang Anda gunakan, misal: Provider / Riverpod / Bloc)*
*   **Library Tambahan**: `file_picker`, `path_provider`, `excel`, dll.

## 🚀 Cara Menjalankan Project (Untuk Developer)

Jika Anda ingin mencoba *run* kode ini di komputer Anda, ikuti langkah berikut:

1. Pastikan Anda sudah menginstall **Flutter SDK** di perangkat Anda.
2. Clone repositori ini:
   ```bash
   git clone https://github.com/AlbyKania84/aplikasi_pencatat_keuangan.git
