# MiniStok — Manajemen Inventaris Minimarket Kecil

Aplikasi mobile untuk membantu pemilik dan penjaga minimarket kecil memantau stok barang, mendeteksi barang yang hampir habis atau mendekati kadaluarsa, serta mencatat mutasi stok masuk dan keluar harian.

## Deklarasi Proyek (P04)

1. **Domain dan Masalah (Local Business Solutions — Manajemen Inventaris)**  
   Aplikasi ini ditujukan untuk pemilik atau pengelola minimarket skala kecil/toko kelontong modern yang masih mencatat keluar-masuk barang secara manual di buku tulis atau spreadsheet terpisah. Masalah nyata yang sering terjadi adalah keterlambatan mengetahui stok barang laris yang sudah menipis/habis di rak, kesulitan melacak barang mendekati tanggal kadaluarsa, serta selisih pencatatan antara barang masuk dari supplier dan barang keluar harian.

2. **Layar Utama (4 Layar)**  
   - **Ringkasan (Dashboard)**: Kartu metrik stok (Total SKU, Stok Menipis, Stok Habis, Nilai Modal Stok) dan daftar barang yang perlu perhatian segera.
   - **Daftar Barang (Inventaris)**: Pencarian nama/SKU, filter kategori & status stok, serta tampilan split Master-Detail pada layar lebar.
   - **Detail Barang & Mutasi Stok**: Informasi harga modal/jual, margin, batas minimum, pemasok, tanggal kadaluarsa, aksi Stok Masuk/Keluar, serta riwayat mutasi barang terkait.
   - **Form Tambah / Edit Barang**: Input tervalidasi untuk menambah barang baru atau memperbarui data barang.
   *(Ditambah tab **Mutasi** untuk memantau seluruh riwayat stok masuk dan keluar sementara.)*

3. **Stack yang Dipilih dan Alasannya**  
   Menggunakan **Flutter (Dart)** dengan Material 3 karena satu basis kode dapat berjalan mulus di ponsel portrait, landscape, maupun tablet serta selaras dengan modul praktikum kuliah.

4. **Satu Hal yang Belum Dikuasai dan Rencana Mencarinya**  
   Belum menguasai integrasi sinkronisasi data offline-first antara REST API dan penyimpanan lokal persisten di Flutter (untuk Gate 2); rencananya akan dipelajari melalui dokumentasi resmi Flutter cookbook (`sqlite` / `http`), modul praktikum P08–P10, dan uji coba skenario mode pesawat di emulator.

## Status Gate Saat Ini

- **Gate 1 (Fondasi)**: UI utuh, navigasi antar layar, data lokal sementara (in-memory), dan responsif di 3 konfigurasi layar (Portrait, Landscape, Tablet/Layar Lebar).
- *Catatan: Belum menggunakan REST API maupun penyimpanan lokal persisten (bagian Gate 2).*

## Menjalankan Aplikasi

```bash
flutter pub get
flutter run
```
